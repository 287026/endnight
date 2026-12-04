import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.ResultSet;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

/**
 * 在独立的临时库中执行建表脚本 + 测试数据脚本，验证 SQL 可执行性与关键查询。
 * 用法：java -cp mysql-connector-j.jar SeedVerify.java <schema.sql> <seed.sql>
 */
public class SeedVerify {

    static String db = "exam_seed_verify_" + System.currentTimeMillis();

    public static void main(String[] args) throws Exception {
        String schemaFile = args[0];
        String seedFile = args[1];
        String base = "jdbc:mysql://127.0.0.1:3306/?useUnicode=true&characterEncoding=utf8"
                + "&allowPublicKeyRetrieval=true&useSSL=false&serverTimezone=Asia/Shanghai";
        String user = "root";
        String pass = "root";

        try (Connection conn = DriverManager.getConnection(base, user, pass)) {
            System.out.println("connected: " + conn.getMetaData().getDatabaseProductVersion());
            try (Statement st = conn.createStatement()) {
                st.execute("CREATE DATABASE `" + db + "` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci");
            }
        } catch (Exception e) {
            System.out.println("SKIP: cannot connect with root/root -> " + e.getMessage());
            return;
        }

        String url = "jdbc:mysql://127.0.0.1:3306/" + db
                + "?useUnicode=true&characterEncoding=utf8&allowPublicKeyRetrieval=true&useSSL=false&serverTimezone=Asia/Shanghai";
        int executed = 0;
        try (Connection conn = DriverManager.getConnection(url, user, pass)) {
            conn.setAutoCommit(true);
            executed += runFile(conn, Path.of(schemaFile), true);
            executed += runFile(conn, Path.of(seedFile), false);

            System.out.println("executed statements: " + executed);
            System.out.println("---- table counts ----");
            String[] tables = {"users", "categories", "questions", "question_choices", "question_answers",
                    "paper", "paper_question", "exams", "exam_questions", "exam_records", "answer_record",
                    "banners", "notices", "video_categories", "videos", "video_likes", "video_views",
                    "question_categories"};
            long total = 0;
            for (String t : tables) {
                long n = count(conn, "SELECT COUNT(*) FROM `" + t + "`");
                total += n;
                System.out.printf("  %-20s %d%n", t, n);
            }
            System.out.println("  total rows: " + total);

            System.out.println("---- invariant checks ----");
            check(conn, "paper total/count mismatch", "SELECT p.id FROM paper p JOIN paper_question pq ON pq.paper_id=p.id "
                    + "GROUP BY p.id HAVING SUM(pq.score)<>MAX(p.total_score) OR COUNT(*)<>MAX(p.question_count)");
            check(conn, "graded record score mismatch", "SELECT er.id FROM exam_records er JOIN ("
                    + "SELECT exam_record_id, SUM(score) s FROM answer_record GROUP BY exam_record_id) a "
                    + "ON a.exam_record_id=er.id WHERE er.status='已批阅' AND a.s<>er.score");
            check(conn, "graded record missing answers", "SELECT er.id FROM exam_records er LEFT JOIN answer_record ar "
                    + "ON ar.exam_record_id=er.id WHERE er.status='已批阅' GROUP BY er.id HAVING COUNT(ar.id)=0");
            check(conn, "record out of score range", "SELECT id FROM exam_records WHERE score<0 OR score>100");
            check(conn, "orphan question category", "SELECT q.id FROM questions q LEFT JOIN categories c ON q.category_id=c.id WHERE c.id IS NULL");
            check(conn, "paper question refs", "SELECT pq.id FROM paper_question pq LEFT JOIN questions q ON q.id=pq.question_id WHERE q.id IS NULL");
            check(conn, "video category refs", "SELECT v.id FROM videos v LEFT JOIN video_categories c ON v.category_id=c.id WHERE c.id IS NULL");

            System.out.println("---- page-level queries ----");
            print(conn, "login admin", "SELECT id,username,real_name,role FROM users "
                    + "WHERE username='admin' AND password='admin123' AND status='active'");
            print(conn, "published papers", "SELECT id,name,total_score,question_count,duration FROM paper "
                    + "WHERE status='PUBLISHED' ORDER BY create_time DESC");
            print(conn, "paper1 ranking", "SELECT er.student_name, er.score, p.name paper, p.total_score, "
                    + "TIMESTAMPDIFF(MINUTE, er.start_time, er.end_time) mins FROM exam_records er "
                    + "LEFT JOIN paper p ON er.exam_id=p.id WHERE er.status='已批阅' AND er.exam_id=1 "
                    + "ORDER BY er.score DESC, mins ASC");
            print(conn, "today exam count", "SELECT COUNT(*) c FROM exam_records WHERE DATE(create_time)=CURDATE()");
            print(conn, "status distribution", "SELECT status, COUNT(*) c FROM exam_records GROUP BY status");
            print(conn, "published videos", "SELECT COUNT(*) c FROM videos WHERE status=1");
            print(conn, "video status distribution", "SELECT status, COUNT(*) c FROM videos GROUP BY status ORDER BY status");
            print(conn, "active banners", "SELECT id,title,sort_order FROM banners WHERE is_active=1 ORDER BY sort_order");
            print(conn, "latest notices", "SELECT id,title,type,priority FROM notices WHERE is_active=1 ORDER BY priority DESC, create_time DESC LIMIT 3");
            print(conn, "question type distribution", "SELECT type, difficulty, COUNT(*) c FROM questions GROUP BY type,difficulty ORDER BY type,difficulty");
        } catch (Exception e) {
            System.out.println("FAILED: " + e.getMessage());
            e.printStackTrace();
            drop();
            System.exit(1);
        }
        drop();
        System.out.println("OK");
    }

    static int runFile(Connection conn, Path file, boolean schema) throws Exception {
        String sql = Files.readString(file, StandardCharsets.UTF_8);
        List<String> statements = split(sql);
        int n = 0;
        try (Statement st = conn.createStatement()) {
            for (String s : statements) {
                String head = s.trim().toUpperCase();
                if (head.isEmpty()) continue;
                if (head.startsWith("CREATE DATABASE") || head.startsWith("USE ")) continue;
                if (schema && head.startsWith("DROP DATABASE")) continue;
                try {
                    st.execute(s);
                    n++;
                } catch (Exception e) {
                    System.out.println("FAILED SQL [" + (n + 1) + "]: " + s.substring(0, Math.min(300, s.length())));
                    throw e;
                }
            }
        }
        return n;
    }

    static List<String> split(String sql) {
        List<String> out = new ArrayList<>();
        StringBuilder buf = new StringBuilder();
        boolean inq = false, line = false, block = false;
        for (int i = 0; i < sql.length(); i++) {
            char c = sql.charAt(i);
            char n = i + 1 < sql.length() ? sql.charAt(i + 1) : '\0';
            if (line) {
                buf.append(c);
                if (c == '\n') line = false;
                continue;
            }
            if (block) {
                buf.append(c);
                if (c == '*' && n == '/') { buf.append(n); i++; block = false; }
                continue;
            }
            if (inq) {
                buf.append(c);
                if (c == '\\') { if (n != '\0') { buf.append(n); i++; } }
                else if (c == '\'') {
                    if (n == '\'') { buf.append(n); i++; } else inq = false;
                }
                continue;
            }
            if (c == '-' && n == '-') { line = true; buf.append(c); continue; }
            if (c == '/' && n == '*') { block = true; buf.append(c); continue; }
            if (c == '\'') { inq = true; buf.append(c); continue; }
            if (c == ';') { out.add(buf.toString()); buf.setLength(0); continue; }
            buf.append(c);
        }
        if (!buf.toString().trim().isEmpty()) out.add(buf.toString());
        return out;
    }

    static long count(Connection c, String sql) throws Exception {
        try (Statement st = c.createStatement(); ResultSet rs = st.executeQuery(sql)) {
            rs.next();
            return rs.getLong(1);
        }
    }

    static void check(Connection c, String name, String sql) throws Exception {
        long n = count(c, "SELECT COUNT(*) FROM (" + sql + ") t");
        if (n != 0) throw new IllegalStateException(name + " -> " + n + " rows");
    }

    static void print(Connection c, String label, String sql) throws Exception {
        try (Statement st = c.createStatement(); ResultSet rs = st.executeQuery(sql)) {
            int cols = rs.getMetaData().getColumnCount();
            StringBuilder sb = new StringBuilder();
            sb.append("  [").append(label).append("] ");
            while (rs.next()) {
                sb.append("{");
                for (int i = 1; i <= cols; i++) {
                    if (i > 1) sb.append(", ");
                    sb.append(rs.getMetaData().getColumnLabel(i)).append("=").append(rs.getString(i));
                }
                sb.append("} ");
            }
            System.out.println(sb);
        }
    }

    static void drop() {
        try (Connection conn = DriverManager.getConnection(
                "jdbc:mysql://127.0.0.1:3306/?allowPublicKeyRetrieval=true&useSSL=false&serverTimezone=Asia/Shanghai",
                "root", "root"); Statement st = conn.createStatement()) {
            st.execute("DROP DATABASE IF EXISTS `" + db + "`");
        } catch (Exception e) {
            System.out.println("WARN: drop temp db failed: " + e.getMessage());
        }
    }
}
