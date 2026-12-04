# -*- coding: utf-8 -*-
"""校验生成的 SQL 与建表脚本/前端约定是否一致。"""
import io
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
SCHEMA = r"C:\Users\endnight\Downloads\代码\代码\后端\实现所有功能后端代码\exam-system-server\src\main\resources\sql\init_database_full.sql"
SEED = os.path.join(HERE, "exam_system_test_data.sql")

errors = []
warnings = []


def err(msg):
    errors.append(msg)


def warn(msg):
    warnings.append(msg)


def read(path):
    with io.open(path, "r", encoding="utf-8") as f:
        return f.read()


# ---------------------------------------------------------------- schema
schema_sql = read(SCHEMA)
tables = {}
for m in re.finditer(r"CREATE TABLE `(\w+)` \((.*?)\n\) ENGINE", schema_sql, re.S):
    name, body = m.group(1), m.group(2)
    cols = {}
    for line in body.split("\n"):
        line = line.strip()
        cm = re.match(r"`(\w+)`\s+([a-zA-Z]+)(.*)", line)
        if not cm:
            continue
        col, typ, rest = cm.group(1), cm.group(2).lower(), cm.group(3)
        cols[col] = dict(
            type=typ,
            notnull="NOT NULL" in rest.upper(),
            default="DEFAULT" in rest.upper(),
            auto="AUTO_INCREMENT" in rest.upper(),
        )
    tables[name] = cols

if len(tables) != 18:
    err("建表脚本应解析出 18 张表，实际 %d" % len(tables))

# ---------------------------------------------------------------- seed imports
sys.path.insert(0, HERE)
import build_seed as B  # noqa: E402

# ---------------------------------------------------------------- SQL parse
seed_sql = read(SEED)
if "\ufeff" in seed_sql:
    err("SQL 含 BOM")
if seed_sql.count("'") % 2 != 0:
    err("SQL 单引号数量为奇数，可能存在未闭合字符串")

insert_re = re.compile(r"INSERT INTO `(\w+)` \(([^)]*)\) VALUES\n(.*?);\n", re.S)
seen = {}
totals = {}
for m in insert_re.finditer(seed_sql):
    table, collist, body = m.group(1), m.group(2), m.group(3)
    cols = [c.strip().strip("`") for c in collist.split(",")]
    seen[table] = seen.get(table, 0) + 1
    if table not in tables:
        err("INSERT 到未知表 %s" % table)
        continue
    for c in cols:
        if c not in tables[table]:
            err("%s 列 %s 不存在" % (table, c))
    for c, meta in tables[table].items():
        if c not in cols and meta["notnull"] and not meta["default"] and not meta["auto"]:
            err("%s 缺少 NOT NULL 列 %s" % (table, c))
    # 统计元组数量
    depth = 0
    inq = False
    esc = False
    count = 0
    for ch in body:
        if inq:
            if esc:
                esc = False
            elif ch == "\\":
                esc = True
            elif ch == "'":
                inq = False
            continue
        if ch == "'":
            inq = True
        elif ch == "(":
            depth += 1
            if depth == 1:
                count += 1
        elif ch == ")":
            depth -= 1
    if depth != 0 or inq:
        err("%s 的 INSERT 括号/引号未闭合" % table)
    totals[table] = totals.get(table, 0) + count

expected_rows = {
    "users": len(B.USERS), "categories": len(B.CATEGORIES),
    "questions": len(B.QUESTIONS), "paper": len(B.PAPERS),
    "paper_question": sum(len(p["items"]) for p in B.PAPERS),
    "exam_records": len(B.EXAM_RECORDS), "answer_record": len(B.ANSWER_RECORDS),
    "banners": len(B.BANNERS), "notices": len(B.NOTICES),
    "video_categories": len(B.VIDEO_CATEGORIES), "videos": len(B.VIDEOS),
    "question_categories": len(B.QUESTION_CATEGORIES),
    "exams": len(B.PAPERS),
    "exam_questions": sum(len(p["items"]) for p in B.PAPERS),
}
for table, expected in expected_rows.items():
    if totals.get(table) != expected:
        err("%s 行数 %s != 期望 %s" % (table, totals.get(table), expected))

for t in ["users", "categories", "questions", "question_choices", "question_answers",
          "exams", "exam_questions", "exam_records", "answer_record", "paper",
          "paper_question", "question_categories", "banners", "notices", "videos",
          "video_categories", "video_likes", "video_views"]:
    if t not in seen:
        err("缺少表 %s 的 INSERT" % t)

# ---------------------------------------------------------------- data checks
# 用户
uids = [u[0] for u in B.USERS]
if len(uids) != len(set(uids)):
    err("users id 重复")
unames = [u[1] for u in B.USERS]
if len(unames) != len(set(unames)):
    err("users username 重复")

# 分类
cids = {c[0] for c in B.CATEGORIES}
for c in B.CATEGORIES:
    if c[2] != 0 and c[2] not in cids:
        err("分类 %s 的 parent_id %s 不存在" % (c[0], c[2]))
if [c[1] for c in B.CATEGORIES if c[2] == 0] != ["选择题", "判断题", "简答题"]:
    err("一级分类名称/顺序不符合前端硬编码（选择题/判断题/简答题）")

# 题目
qids = set()
for q in B.QUESTIONS:
    if q["id"] in qids:
        err("题目 id 重复 %s" % q["id"])
    qids.add(q["id"])
    if q["cat"] not in cids:
        err("题目 %s 分类不存在" % q["id"])
    if q["diff"] not in ("EASY", "MEDIUM", "HARD"):
        err("题目 %s 难度非法" % q["id"])
    if q["type"] == "CHOICE":
        if len(q["options"]) != 4:
            err("题目 %s 选项数不是 4" % q["id"])
        expect = ",".join("ABCD"[i] for i in sorted(q["correct"]))
        if q["answer"] != expect:
            err("题目 %s 答案字母不一致" % q["id"])
        if q["multi"] and len(q["correct"]) < 2:
            err("多选 %s 正确答案少于 2 个" % q["id"])
        if not q["multi"] and len(q["correct"]) != 1:
            err("单选 %s 正确答案不是 1 个" % q["id"])
    else:
        if not q["answer"]:
            err("题目 %s 缺少答案" % q["id"])
    if q["type"] == "TEXT" and not q["keywords"]:
        err("简答题 %s 缺少关键词" % q["id"])
if len(qids) != 54:
    warn("题目总数 %d（预期 54）" % len(qids))

# 试卷
for p in B.PAPERS:
    if sum(s for _, s in p["items"]) != p["total"]:
        err("试卷 %s 总分不一致" % p["id"])
    if len(p["items"]) != p["count"]:
        err("试卷 %s 题目数不一致" % p["id"])
    for qid, sc in p["items"]:
        if qid not in qids:
            err("试卷 %s 引用不存在题目 %s" % (p["id"], qid))
        if sc <= 0:
            err("试卷 %s 题目分值非法" % p["id"])
    if p["status"] not in ("DRAFT", "PUBLISHED", "STOPPED"):
        err("试卷 %s 状态非法" % p["id"])

paper_by_id = {p["id"]: p for p in B.PAPERS}

# 考试记录 / 答题明细
ans_by_record = {}
for a in B.ANSWER_RECORDS:
    ans_by_record.setdefault(a[0], []).append(a)
published = [p for p in B.PAPERS if p["status"] == "PUBLISHED"]
for r in B.EXAM_RECORDS:
    if r["paper"] not in paper_by_id:
        err("考试记录 %s 试卷不存在" % r["id"])
        continue
    p = paper_by_id[r["paper"]]
    if r["status"] not in ("进行中", "已完成", "已批阅"):
        err("考试记录 %s 状态非法" % r["id"])
    if r["score"] > p["total"]:
        err("考试记录 %s 分数超过总分" % r["id"])
    rows = ans_by_record.get(r["id"], [])
    if r["status"] == "进行中":
        if rows:
            err("进行中记录 %s 不应有答题明细" % r["id"])
    else:
        if len(rows) != len(p["items"]):
            err("记录 %s 答题明细 %d 条，应为 %d" % (r["id"], len(rows), len(p["items"])))
        qset = {qid for qid, _ in p["items"]}
        for a in rows:
            if a[1] not in qset:
                err("记录 %s 出现非本卷题目 %s" % (r["id"], a[1]))
        if r["status"] == "已批阅":
            total = sum(a[3] for a in rows if a[3] is not None)
            if total != r["score"]:
                err("记录 %s 明细合计 %s != 分数 %s" % (r["id"], total, r["score"]))
            full = dict(p["items"])
            for a in rows:
                if a[4] == 1 and a[3] != full[a[1]]:
                    err("记录 %s 题 %s 标记正确但分数不等于满分" % (r["id"], a[1]))
                if a[4] == 0 and a[3] != 0:
                    err("记录 %s 题 %s 标记错误但分数不为 0" % (r["id"], a[1]))
                if a[4] == 2 and not (0 < a[3] < full[a[1]]):
                    err("记录 %s 题 %s 部分正确分数非法" % (r["id"], a[1]))
        else:
            for a in rows:
                if a[3] is not None or a[4] is not None:
                    err("已完成记录 %s 不应有评分" % r["id"])

# 排行榜：每份已发布试卷至少 3 条已批阅
for p in B.PAPERS:
    if p["status"] != "PUBLISHED":
        continue
    n = len([r for r in B.EXAM_RECORDS if r["paper"] == p["id"] and r["status"] == "已批阅"])
    if n < 3:
        err("已发布试卷 %s 已批阅记录仅 %d 条，排行榜数据不足" % (p["id"], n))

if len([r for r in B.EXAM_RECORDS if r.get("today")]) < 3:
    err("今日考试记录少于 3 条")

# 轮播 / 公告 / 视频
if len([b for b in B.BANNERS if b[6] == 1]) < 3:
    err("启用轮播图少于 3 条")
if len([n for n in B.NOTICES if n[5] == 1]) < 4:
    err("启用公告少于 4 条")
vcat = {c[0] for c in B.VIDEO_CATEGORIES}
for v in B.VIDEOS:
    if v[2] not in vcat:
        err("视频 %s 分类不存在" % v[0])
    if v[8] not in (0, 1, 2, 3):
        err("视频 %s 状态非法" % v[0])
    if v[4] == 1:
        if v[6] is None or v[7] is not None:
            err("用户投稿视频 %s 的 user_id/admin_id 不合法" % v[0])
    if v[4] == 2:
        if v[7] != 1 or v[6] is not None:
            err("管理员视频 %s 的 user_id/admin_id 不合法" % v[0])
statuses = {v[8] for v in B.VIDEOS}
if statuses != {0, 1, 2, 3}:
    err("视频状态未覆盖 0/1/2/3：%s" % statuses)
if len([v for v in B.VIDEOS if v[8] == 1]) < 10:
    err("已发布视频少于 10 条")

# 视频分类树
for c in B.VIDEO_CATEGORIES:
    if c[3] != 0 and c[3] not in vcat:
        err("视频分类 %s 父级不存在" % c[0])

# ---------------------------------------------------------------- report
print("表数量:", len(tables))
print("题目:", len(B.QUESTIONS), " 试卷:", len(B.PAPERS),
      " 考试记录:", len(B.EXAM_RECORDS), " 答题明细:", len(B.ANSWER_RECORDS))
print("错误:", len(errors))
for e in errors:
    print("  [ERR]", e)
print("警告:", len(warnings))
for w in warnings:
    print("  [WARN]", w)
sys.exit(1 if errors else 0)
