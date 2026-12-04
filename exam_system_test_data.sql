-- ============================================================================
-- 智能学习平台 / 在线考试系统 —— 各模块测试数据
-- 适用数据库：MySQL 8.x（也兼容 5.7），默认库名 exam_system（不同请改下方 USE 行）
-- 依赖结构：后端 src/main/resources/sql/init_database_full.sql（18 张表）
--
-- !!! 警告 !!!
-- 本脚本会先清空下列 18 张表再写入测试数据，仅可在测试库执行！
-- 需要 TRUNCATE 权限（root 默认具备）；执行前请备份，切勿在生产库运行。
--
-- 执行方式（任选其一）：
--   mysql -uroot -proot exam_system < exam_system_test_data.sql
--   mysql> source /path/to/exam_system_test_data.sql;
--   Navicat / DataGrip 中打开本文件，选中全部语句执行
--
-- 测试账号：
--   管理员  admin   / admin123
--   学生    student / 123456
--   其余学生 lina、wangqiang、liuyang ... / 123456
--   禁用账号 disabled / 123456（用于验证登录失败）
--
-- 模块覆盖（前端路由 -> 数据来源）：
--   首页 /home                 banners、notices、questions/popular、stats
--   刷题 /practice             categories、questions(+choices/answers)
--   选择考试 /exam/list        paper(status=PUBLISHED)
--   开始考试 /exam/start/:id   paper、paper_question、questions
--   在线考试 /exam/:id         exam_records(status=进行中)、paper
--   考试结果 /exam-result/:id  exam_records(status=已批阅)、answer_record、paper
--   排行榜 /exam-ranking       exam_records(status=已批阅) + paper
--   视频列表 /videos           videos(status=1)、video_categories
--   视频详情 /videos/:id       videos、video_likes、video_views
--   管理端 题目/分类/试卷/成绩/轮播/公告/视频/视频分类  全部有数据
--
-- 说明：
--   1. 企业真题、模拟面试、邀请码、企业管理、用户上传审核这几个前端页面，
--      当前后端没有对应的表与 Controller（企业真题列表等页面还内置了假数据），
--      所以本脚本无法为它们提供可查询的数据；需要时可另做前端 mock 数据。
--   2. 图片/视频 URL 使用公网占位资源，离线环境会显示裂图，
--      替换成你自己的 MinIO 地址即可（videos.file_url / banners.image_url）。
--   3. 时间字段使用 NOW()/CURDATE() 计算，保证“今日考试”“最新视频”等
--      统计与排序在导入当天就能看到效果。
--   4. 数据规模：21 个用户、19 个分类、54 道题、6 份试卷（5 发布 + 1 草稿）、
--      24 场考试（1 进行中 + 4 待批阅 + 19 已批阅）、230 条答题明细、
--      5 张轮播图、6 条公告、13 个视频分类、15 个视频。
--   5. 本脚本已在 MySQL 8.0.28 上按 init_database_full.sql 建库后实测导入通过。
-- ============================================================================

SET NAMES utf8mb4;
USE `exam_system`;
SET FOREIGN_KEY_CHECKS = 0;

-- 清空旧数据（测试库专用）
TRUNCATE TABLE `users`;
TRUNCATE TABLE `categories`;
TRUNCATE TABLE `questions`;
TRUNCATE TABLE `question_choices`;
TRUNCATE TABLE `question_answers`;
TRUNCATE TABLE `exams`;
TRUNCATE TABLE `exam_questions`;
TRUNCATE TABLE `exam_records`;
TRUNCATE TABLE `answer_record`;
TRUNCATE TABLE `paper`;
TRUNCATE TABLE `paper_question`;
TRUNCATE TABLE `question_categories`;
TRUNCATE TABLE `banners`;
TRUNCATE TABLE `notices`;
TRUNCATE TABLE `videos`;
TRUNCATE TABLE `video_categories`;
TRUNCATE TABLE `video_likes`;
TRUNCATE TABLE `video_views`;

-- ============================================================================
-- 01 用户模块（登录 / 权限）
-- ============================================================================
-- admin/admin123 为管理员；其余账号密码均为 123456
INSERT INTO `users` (`id`, `username`, `password`, `real_name`, `role`, `status`) VALUES
  (1, 'admin', 'admin123', '管理员', 'admin', 'ACTIVE'),
  (2, 'student', '123456', '张伟', 'user', 'ACTIVE'),
  (3, 'lina', '123456', '李娜', 'user', 'ACTIVE'),
  (4, 'wangqiang', '123456', '王强', 'user', 'ACTIVE'),
  (5, 'liuyang', '123456', '刘洋', 'user', 'ACTIVE'),
  (6, 'chenjing', '123456', '陈静', 'user', 'ACTIVE'),
  (7, 'zhaomin', '123456', '赵敏', 'user', 'ACTIVE'),
  (8, 'sunlei', '123456', '孙磊', 'user', 'ACTIVE'),
  (9, 'zhoujie', '123456', '周杰', 'user', 'ACTIVE'),
  (10, 'wuqian', '123456', '吴倩', 'user', 'ACTIVE'),
  (11, 'zhengshuang', '123456', '郑爽', 'user', 'ACTIVE'),
  (12, 'yangfan', '123456', '杨帆', 'user', 'ACTIVE'),
  (13, 'huangli', '123456', '黄丽', 'user', 'ACTIVE'),
  (14, 'xutao', '123456', '徐涛', 'user', 'ACTIVE'),
  (15, 'liming', '123456', '李明', 'user', 'ACTIVE'),
  (16, 'wangfang', '123456', '王芳', 'user', 'ACTIVE'),
  (17, 'chenchen', '123456', '陈晨', 'user', 'ACTIVE'),
  (18, 'zhoumin', '123456', '周敏', 'user', 'ACTIVE'),
  (19, 'wuhao', '123456', '吴昊', 'user', 'ACTIVE'),
  (20, 'hexue', '123456', '何雪', 'user', 'ACTIVE'),
  (21, 'disabled', '123456', '禁用账号', 'user', 'DISABLED');

-- ============================================================================
-- 02 题目分类模块（一级分类名称固定，前端据此映射题型）
-- ============================================================================
INSERT INTO `categories` (`id`, `name`, `parent_id`, `sort`) VALUES
  (1, '选择题', 0, 1),
  (2, '判断题', 0, 2),
  (3, '简答题', 0, 3),
  (4, 'Java基础', 1, 1),
  (5, 'Java Web', 1, 2),
  (6, 'Spring全家桶', 1, 3),
  (7, '数据库', 1, 4),
  (8, '前端开发', 1, 5),
  (9, '计算机网络', 1, 6),
  (10, '操作系统', 1, 7),
  (11, '设计模式', 1, 8),
  (12, '编程规范', 2, 1),
  (13, '最佳实践', 2, 2),
  (14, '架构设计', 2, 3),
  (15, '性能优化', 2, 4),
  (16, '项目架构', 3, 1),
  (17, '技术方案', 3, 2),
  (18, '故障排查', 3, 3),
  (19, '系统设计', 3, 4);

-- ============================================================================
-- 03 题目模块（35 道选择题 + 11 道判断题 + 8 道简答题）
-- ============================================================================
INSERT INTO `questions` (`id`, `title`, `type`, `multi`, `category_id`, `difficulty`, `score`, `analysis`, `create_time`, `update_time`) VALUES
  (1, '以下哪个不是 Java 的基本数据类型？', 'CHOICE', 0, 4, 'EASY', 5, 'Java 有 8 种基本数据类型：byte、short、int、long、float、double、char、boolean。String 是引用类型。', DATE_SUB(NOW(), INTERVAL 40 DAY), DATE_SUB(NOW(), INTERVAL 40 DAY)),
  (2, '下列关于 String 的说法，正确的是？', 'CHOICE', 0, 4, 'MEDIUM', 5, 'String 是不可变类，任何修改都会产生新对象；字面量方式创建时对象存放在字符串常量池。', DATE_SUB(NOW(), INTERVAL 40 DAY), DATE_SUB(NOW(), INTERVAL 40 DAY)),
  (3, 'Java 中用于实现接口的关键字是？', 'CHOICE', 0, 4, 'EASY', 5, '类实现接口使用 implements，接口继承接口才使用 extends。', DATE_SUB(NOW(), INTERVAL 39 DAY), DATE_SUB(NOW(), INTERVAL 39 DAY)),
  (4, '以下哪些属于 Java 集合框架中的接口或实现类？（多选）', 'CHOICE', 1, 4, 'MEDIUM', 10, 'ArrayList、HashMap、HashSet 都属于集合框架；StringBuilder 是字符串构建工具，不属于集合。', DATE_SUB(NOW(), INTERVAL 39 DAY), DATE_SUB(NOW(), INTERVAL 39 DAY)),
  (5, 'Servlet 生命周期中，负责处理客户端请求的方法是？', 'CHOICE', 0, 5, 'EASY', 5, 'Servlet 生命周期为 init → service（内部按请求方法分发到 doGet/doPost）→ destroy。', DATE_SUB(NOW(), INTERVAL 39 DAY), DATE_SUB(NOW(), INTERVAL 39 DAY)),
  (6, '以下哪些属于常见的会话跟踪技术？（多选）', 'CHOICE', 1, 5, 'MEDIUM', 10, 'Cookie、Session、URL 重写都可以在多次请求间保持会话状态；TCP 三次握手属于传输层建连机制。', DATE_SUB(NOW(), INTERVAL 38 DAY), DATE_SUB(NOW(), INTERVAL 38 DAY)),
  (7, 'HTTP 状态码 404 表示？', 'CHOICE', 0, 5, 'MEDIUM', 5, '404 Not Found 表示服务器找不到请求的资源；500 才是服务器内部错误。', DATE_SUB(NOW(), INTERVAL 38 DAY), DATE_SUB(NOW(), INTERVAL 38 DAY)),
  (8, 'Spring Boot 的核心注解是？', 'CHOICE', 0, 6, 'EASY', 5, '@SpringBootApplication 是组合注解，包含 @SpringBootConfiguration、@EnableAutoConfiguration 和 @ComponentScan。', DATE_SUB(NOW(), INTERVAL 38 DAY), DATE_SUB(NOW(), INTERVAL 38 DAY)),
  (9, 'Spring IoC 容器的主要作用是？', 'CHOICE', 0, 6, 'MEDIUM', 5, 'IoC 容器负责 Bean 的实例化、依赖注入和生命周期管理，从而降低组件之间的耦合。', DATE_SUB(NOW(), INTERVAL 37 DAY), DATE_SUB(NOW(), INTERVAL 37 DAY)),
  (10, '@Autowired 注解默认按照什么方式注入依赖？', 'CHOICE', 0, 6, 'MEDIUM', 5, '@Autowired 默认按类型注入；当同类型存在多个 Bean 时，可配合 @Qualifier 按名称指定。', DATE_SUB(NOW(), INTERVAL 37 DAY), DATE_SUB(NOW(), INTERVAL 37 DAY)),
  (11, '以下哪些属于 Spring AOP 的核心概念？（多选）', 'CHOICE', 1, 6, 'HARD', 10, 'AOP 的核心概念包括切面、连接点、切入点、通知、目标对象等；事务隔离级别属于数据库事务范畴。', DATE_SUB(NOW(), INTERVAL 37 DAY), DATE_SUB(NOW(), INTERVAL 37 DAY)),
  (44, '以下哪些属于 Spring Boot 官方提供的 Starter？（多选）', 'CHOICE', 1, 6, 'MEDIUM', 10, 'Web、Data JPA、Test 都是官方 Starter；不存在 spring-boot-starter-html。', DATE_SUB(NOW(), INTERVAL 26 DAY), DATE_SUB(NOW(), INTERVAL 26 DAY)),
  (45, '以下哪些属于 Spring 的事务传播行为？（多选）', 'CHOICE', 1, 6, 'HARD', 10, 'REQUIRED、REQUIRES_NEW、NESTED 都是传播行为；SERIALIZABLE 是隔离级别。', DATE_SUB(NOW(), INTERVAL 25 DAY), DATE_SUB(NOW(), INTERVAL 25 DAY)),
  (12, 'SQL 中用于查询数据的关键字是？', 'CHOICE', 0, 7, 'EASY', 5, 'SELECT 用于查询，UPDATE 修改，DELETE 删除，INSERT 插入。', DATE_SUB(NOW(), INTERVAL 36 DAY), DATE_SUB(NOW(), INTERVAL 36 DAY)),
  (13, '数据库事务的 ACID 特性包括哪些？（多选）', 'CHOICE', 1, 7, 'MEDIUM', 10, 'ACID 分别指 Atomicity、Consistency、Isolation、Durability，四者缺一不可。', DATE_SUB(NOW(), INTERVAL 36 DAY), DATE_SUB(NOW(), INTERVAL 36 DAY)),
  (14, '下列哪种索引通常由数据库自动创建？', 'CHOICE', 0, 7, 'MEDIUM', 5, '定义主键时数据库会自动创建主键索引，保证唯一性并加速查询。', DATE_SUB(NOW(), INTERVAL 36 DAY), DATE_SUB(NOW(), INTERVAL 36 DAY)),
  (46, '为已有表添加普通索引，正确的 SQL 是？', 'CHOICE', 0, 7, 'MEDIUM', 5, 'CREATE INDEX 用于创建索引；也可以使用 ALTER TABLE t ADD INDEX idx_name(col)。', DATE_SUB(NOW(), INTERVAL 25 DAY), DATE_SUB(NOW(), INTERVAL 25 DAY)),
  (47, '事务隔离级别中，隔离性最高的是？', 'CHOICE', 0, 7, 'HARD', 5, 'SERIALIZABLE 串行化隔离级别最高，可避免脏读、不可重复读和幻读，但并发性能最低。', DATE_SUB(NOW(), INTERVAL 25 DAY), DATE_SUB(NOW(), INTERVAL 25 DAY)),
  (48, '以下哪些属于 SQL 聚合函数？（多选）', 'CHOICE', 1, 7, 'MEDIUM', 10, 'COUNT、SUM、AVG 都是聚合函数；WHERE 是过滤子句，不是函数。', DATE_SUB(NOW(), INTERVAL 24 DAY), DATE_SUB(NOW(), INTERVAL 24 DAY)),
  (15, 'CSS 盒模型由哪几部分组成？', 'CHOICE', 0, 8, 'EASY', 5, '标准盒模型由 content、padding、border、margin 四层组成。', DATE_SUB(NOW(), INTERVAL 35 DAY), DATE_SUB(NOW(), INTERVAL 35 DAY)),
  (16, 'Vue 3 中用于创建响应式对象引用的 API 是？', 'CHOICE', 0, 8, 'MEDIUM', 5, 'ref 用于创建基本类型或对象的响应式引用，通过 .value 访问；reactive 用于创建响应式对象。', DATE_SUB(NOW(), INTERVAL 35 DAY), DATE_SUB(NOW(), INTERVAL 35 DAY)),
  (17, '以下哪些是 JavaScript 的基本数据类型？（多选）', 'CHOICE', 1, 8, 'EASY', 10, 'number、string、boolean 属于基本类型；array 属于引用类型（对象）。', DATE_SUB(NOW(), INTERVAL 35 DAY), DATE_SUB(NOW(), INTERVAL 35 DAY)),
  (49, '以下哪个不是合法的 CSS 选择器？', 'CHOICE', 0, 8, 'EASY', 5, '@media 是媒体查询规则，不是选择器；#id、.class、* 都是合法选择器。', DATE_SUB(NOW(), INTERVAL 24 DAY), DATE_SUB(NOW(), INTERVAL 24 DAY)),
  (50, 'Vue 中用于监听数据变化并执行副作用的是？', 'CHOICE', 0, 8, 'MEDIUM', 5, 'watch 用于监听响应式数据的变化并执行回调；ref 创建响应式引用，v-if 控制渲染，slot 用于内容分发。', DATE_SUB(NOW(), INTERVAL 24 DAY), DATE_SUB(NOW(), INTERVAL 24 DAY)),
  (51, 'HTTP 请求中，GET 与 POST 的主要区别是？', 'CHOICE', 0, 8, 'MEDIUM', 5, 'GET 参数拼接在 URL 上，长度受限且会被日志记录；POST 参数放在请求体中，更适合传输大量或敏感数据。', DATE_SUB(NOW(), INTERVAL 23 DAY), DATE_SUB(NOW(), INTERVAL 23 DAY)),
  (18, 'HTTPS 默认使用的端口号是？', 'CHOICE', 0, 9, 'EASY', 5, 'HTTP 默认 80，HTTPS 默认 443，FTP 默认 21，MySQL 默认 3306。', DATE_SUB(NOW(), INTERVAL 34 DAY), DATE_SUB(NOW(), INTERVAL 34 DAY)),
  (19, 'TCP 三次握手涉及以下哪些标志位？（多选）', 'CHOICE', 1, 9, 'MEDIUM', 10, '三次握手使用 SYN 和 ACK：SYN → SYN+ACK → ACK；FIN 用于四次挥手。', DATE_SUB(NOW(), INTERVAL 34 DAY), DATE_SUB(NOW(), INTERVAL 34 DAY)),
  (20, 'OSI 参考模型中，负责端到端可靠传输的是？', 'CHOICE', 0, 9, 'HARD', 5, '传输层（TCP/UDP）负责端到端的数据传输，TCP 提供可靠传输。', DATE_SUB(NOW(), INTERVAL 34 DAY), DATE_SUB(NOW(), INTERVAL 34 DAY)),
  (53, 'DNS 的主要作用是？', 'CHOICE', 0, 9, 'EASY', 5, 'DNS 负责域名到 IP 地址的解析，是访问网站的第一跳。', DATE_SUB(NOW(), INTERVAL 23 DAY), DATE_SUB(NOW(), INTERVAL 23 DAY)),
  (21, '进程和线程的主要区别是？', 'CHOICE', 0, 10, 'MEDIUM', 5, '进程拥有独立地址空间，是资源分配单位；线程共享进程资源，是 CPU 调度的基本单位。', DATE_SUB(NOW(), INTERVAL 33 DAY), DATE_SUB(NOW(), INTERVAL 33 DAY)),
  (22, '产生死锁的必要条件包括？（多选）', 'CHOICE', 1, 10, 'HARD', 10, '死锁的四个必要条件：互斥、请求并保持、不可剥夺、循环等待，破坏任一条件即可预防死锁。', DATE_SUB(NOW(), INTERVAL 33 DAY), DATE_SUB(NOW(), INTERVAL 33 DAY)),
  (54, '操作系统中，虚拟内存的主要作用是？', 'CHOICE', 0, 10, 'MEDIUM', 5, '虚拟内存把不常用的页换出到磁盘，使进程可以使用超过物理内存的地址空间。', DATE_SUB(NOW(), INTERVAL 22 DAY), DATE_SUB(NOW(), INTERVAL 22 DAY)),
  (55, '以下哪种调度算法可能导致饥饿？', 'CHOICE', 0, 10, 'HARD', 5, '优先级调度中低优先级进程可能长期得不到 CPU；老化技术可以缓解饥饿。', DATE_SUB(NOW(), INTERVAL 22 DAY), DATE_SUB(NOW(), INTERVAL 22 DAY)),
  (23, '单例模式的主要目的是？', 'CHOICE', 0, 11, 'MEDIUM', 5, '单例模式保证全局唯一实例并提供统一访问点，常用于配置、连接池等场景。', DATE_SUB(NOW(), INTERVAL 33 DAY), DATE_SUB(NOW(), INTERVAL 33 DAY)),
  (24, '观察者模式中，主题对象状态变化时会？', 'CHOICE', 0, 11, 'MEDIUM', 5, '观察者模式建立一对多依赖，主题状态变化时自动通知所有观察者更新。', DATE_SUB(NOW(), INTERVAL 32 DAY), DATE_SUB(NOW(), INTERVAL 32 DAY)),
  (25, 'Java 接口中未声明访问修饰符的方法默认是 public abstract 的。', 'JUDGE', 0, 12, 'MEDIUM', 5, '接口方法默认 public abstract；Java 8 之后还允许 default 和 static 方法。', DATE_SUB(NOW(), INTERVAL 32 DAY), DATE_SUB(NOW(), INTERVAL 32 DAY)),
  (26, 'Java 类名应遵循首字母小写的命名规范。', 'JUDGE', 0, 12, 'EASY', 5, '类名应使用大驼峰命名，首字母大写；变量和方法名才使用小驼峰。', DATE_SUB(NOW(), INTERVAL 32 DAY), DATE_SUB(NOW(), INTERVAL 32 DAY)),
  (27, '代码中重复出现的固定值应提取为常量。', 'JUDGE', 0, 12, 'EASY', 5, '魔法值可读性差且难以维护，应提取为有意义的常量。', DATE_SUB(NOW(), INTERVAL 31 DAY), DATE_SUB(NOW(), INTERVAL 31 DAY)),
  (28, '捕获异常后应当至少记录日志，避免异常被静默吞掉。', 'JUDGE', 0, 13, 'MEDIUM', 5, '静默捕获异常会掩盖问题，至少应记录日志或向上抛出。', DATE_SUB(NOW(), INTERVAL 31 DAY), DATE_SUB(NOW(), INTERVAL 31 DAY)),
  (29, '在 Java 中可以使用 == 判断两个字符串的内容是否相同。', 'JUDGE', 0, 13, 'EASY', 5, '== 比较的是引用地址，比较字符串内容应使用 equals 方法。', DATE_SUB(NOW(), INTERVAL 31 DAY), DATE_SUB(NOW(), INTERVAL 31 DAY)),
  (30, '使用 for-each 遍历集合时，可以在循环体中安全地删除元素。', 'JUDGE', 0, 13, 'MEDIUM', 5, 'for-each 底层使用迭代器，直接删除会触发 ConcurrentModificationException，应使用 Iterator.remove。', DATE_SUB(NOW(), INTERVAL 30 DAY), DATE_SUB(NOW(), INTERVAL 30 DAY)),
  (31, '微服务架构一定优于单体架构。', 'JUDGE', 0, 14, 'MEDIUM', 5, '架构选型取决于团队规模、业务复杂度和运维能力，微服务会带来分布式事务、链路追踪等额外成本。', DATE_SUB(NOW(), INTERVAL 30 DAY), DATE_SUB(NOW(), INTERVAL 30 DAY)),
  (32, '高内聚、低耦合是软件架构设计的重要目标。', 'JUDGE', 0, 14, 'EASY', 5, '高内聚指模块内部职责集中，低耦合指模块之间依赖尽量少，二者是架构设计的基本目标。', DATE_SUB(NOW(), INTERVAL 30 DAY), DATE_SUB(NOW(), INTERVAL 30 DAY)),
  (33, '数据库索引越多，查询性能一定越好。', 'JUDGE', 0, 15, 'MEDIUM', 5, '索引会占用空间并降低写入性能，应根据查询模式合理创建。', DATE_SUB(NOW(), INTERVAL 29 DAY), DATE_SUB(NOW(), INTERVAL 29 DAY)),
  (34, '分页查询可以减少单次返回的数据量，降低传输和渲染压力。', 'JUDGE', 0, 15, 'EASY', 5, '分页只返回当前页数据，可显著降低网络传输和前端渲染开销。', DATE_SUB(NOW(), INTERVAL 29 DAY), DATE_SUB(NOW(), INTERVAL 29 DAY)),
  (35, '引入缓存后就可以完全解决数据库的性能问题。', 'JUDGE', 0, 15, 'MEDIUM', 5, '缓存只能缓解读压力，还须处理一致性、穿透、雪崩等问题，写性能和复杂查询仍需优化。', DATE_SUB(NOW(), INTERVAL 29 DAY), DATE_SUB(NOW(), INTERVAL 29 DAY)),
  (36, '简述 Spring IoC 的概念和作用。', 'TEXT', 0, 16, 'MEDIUM', 10, '答出控制反转、容器管理、依赖注入、解耦即可。', DATE_SUB(NOW(), INTERVAL 28 DAY), DATE_SUB(NOW(), INTERVAL 28 DAY)),
  (37, '简述前后端分离架构的优缺点。', 'TEXT', 0, 16, 'MEDIUM', 10, '需分别答出优点与缺点。', DATE_SUB(NOW(), INTERVAL 28 DAY), DATE_SUB(NOW(), INTERVAL 28 DAY)),
  (38, '如何设计一个高并发秒杀系统？请从限流、库存、异步等角度说明。', 'TEXT', 0, 17, 'HARD', 10, '覆盖限流、缓存预扣库存、异步下单、幂等与降级即可。', DATE_SUB(NOW(), INTERVAL 28 DAY), DATE_SUB(NOW(), INTERVAL 28 DAY)),
  (39, '简述 JWT 的认证流程。', 'TEXT', 0, 17, 'MEDIUM', 10, '需说明签发、携带、验签三个核心步骤。', DATE_SUB(NOW(), INTERVAL 27 DAY), DATE_SUB(NOW(), INTERVAL 27 DAY)),
  (40, '线上接口响应突然变慢，你会如何排查？', 'TEXT', 0, 18, 'HARD', 10, '体现从监控到链路、数据库、资源、下游的排查顺序。', DATE_SUB(NOW(), INTERVAL 27 DAY), DATE_SUB(NOW(), INTERVAL 27 DAY)),
  (41, '数据库连接池耗尽时，如何定位和解决？', 'TEXT', 0, 18, 'MEDIUM', 10, '需同时给出定位手段和解决办法。', DATE_SUB(NOW(), INTERVAL 27 DAY), DATE_SUB(NOW(), INTERVAL 27 DAY)),
  (42, '设计一个短链接系统，说明核心表结构与关键流程。', 'TEXT', 0, 19, 'HARD', 10, '需给出表结构、短码生成、跳转与缓存流程。', DATE_SUB(NOW(), INTERVAL 26 DAY), DATE_SUB(NOW(), INTERVAL 26 DAY)),
  (43, '如何保证缓存与数据库的数据一致性？', 'TEXT', 0, 19, 'HARD', 10, '答出 Cache Aside、删除缓存时机和最终一致方案。', DATE_SUB(NOW(), INTERVAL 26 DAY), DATE_SUB(NOW(), INTERVAL 26 DAY));

-- ============================================================================
-- 04 选择题选项
-- ============================================================================
INSERT INTO `question_choices` (`question_id`, `content`, `is_correct`, `sort`) VALUES
  (1, 'int', 0, 1),
  (1, 'boolean', 0, 2),
  (1, 'String', 1, 3),
  (1, 'double', 0, 4),
  (2, 'String 是可变对象', 0, 1),
  (2, 'String 对象创建后内容不可变', 1, 2),
  (2, 'String 必须使用 new 关键字创建', 0, 3),
  (2, 'String 是 Java 的基本数据类型', 0, 4),
  (3, 'extends', 0, 1),
  (3, 'implements', 1, 2),
  (3, 'abstract', 0, 3),
  (3, 'interface', 0, 4),
  (4, 'ArrayList', 1, 1),
  (4, 'HashMap', 1, 2),
  (4, 'HashSet', 1, 3),
  (4, 'StringBuilder', 0, 4),
  (5, 'init()', 0, 1),
  (5, 'service()', 1, 2),
  (5, 'destroy()', 0, 3),
  (5, 'finalize()', 0, 4),
  (6, 'Cookie', 1, 1),
  (6, 'Session', 1, 2),
  (6, 'URL 重写', 1, 3),
  (6, 'TCP 三次握手', 0, 4),
  (7, '服务器内部错误', 0, 1),
  (7, '请求的资源不存在', 1, 2),
  (7, '请求成功', 0, 3),
  (7, '永久重定向', 0, 4),
  (8, '@SpringBootApplication', 1, 1),
  (8, '@Configuration', 0, 2),
  (8, '@EnableAutoConfiguration', 0, 3),
  (8, '@ComponentScan', 0, 4),
  (9, '管理对象的创建与依赖注入', 1, 1),
  (9, '负责生成数据库表', 0, 2),
  (9, '编译 Java 源码', 0, 3),
  (9, '实现 HTTP 协议', 0, 4),
  (10, '按名称', 0, 1),
  (10, '按类型', 1, 2),
  (10, '按顺序', 0, 3),
  (10, '按注解值', 0, 4),
  (11, '切面（Aspect）', 1, 1),
  (11, '连接点（JoinPoint）', 1, 2),
  (11, '切入点（Pointcut）', 1, 3),
  (11, '事务隔离级别', 0, 4),
  (44, 'spring-boot-starter-web', 1, 1),
  (44, 'spring-boot-starter-data-jpa', 1, 2),
  (44, 'spring-boot-starter-test', 1, 3),
  (44, 'spring-boot-starter-html', 0, 4),
  (45, 'REQUIRED', 1, 1),
  (45, 'REQUIRES_NEW', 1, 2),
  (45, 'NESTED', 1, 3),
  (45, 'SERIALIZABLE', 0, 4),
  (12, 'SELECT', 1, 1),
  (12, 'UPDATE', 0, 2),
  (12, 'DELETE', 0, 3),
  (12, 'INSERT', 0, 4),
  (13, '原子性', 1, 1),
  (13, '一致性', 1, 2),
  (13, '隔离性', 1, 3),
  (13, '持久性', 1, 4),
  (14, '主键索引', 1, 1),
  (14, '全文索引', 0, 2),
  (14, '空间索引', 0, 3),
  (14, '哈希索引', 0, 4),
  (46, 'CREATE INDEX idx_name ON t(col)', 1, 1),
  (46, 'ADD INDEX idx_name ON t(col)', 0, 2),
  (46, 'ALTER TABLE t ADD COLUMN INDEX idx_name', 0, 3),
  (46, 'UPDATE INDEX idx_name ON t(col)', 0, 4),
  (47, 'READ UNCOMMITTED', 0, 1),
  (47, 'READ COMMITTED', 0, 2),
  (47, 'REPEATABLE READ', 0, 3),
  (47, 'SERIALIZABLE', 1, 4),
  (48, 'COUNT', 1, 1),
  (48, 'SUM', 1, 2),
  (48, 'AVG', 1, 3),
  (48, 'WHERE', 0, 4),
  (15, '内容、内边距、边框、外边距', 1, 1),
  (15, '标签、属性、样式、脚本', 0, 2),
  (15, '头部、主体、底部、侧边栏', 0, 3),
  (15, '行、列、单元格、表头', 0, 4),
  (16, 'ref', 1, 1),
  (16, 'computed', 0, 2),
  (16, 'watch', 0, 3),
  (16, 'nextTick', 0, 4),
  (17, 'number', 1, 1),
  (17, 'string', 1, 2),
  (17, 'boolean', 1, 3),
  (17, 'array', 0, 4),
  (49, '#id', 0, 1),
  (49, '.class', 0, 2),
  (49, '*', 0, 3),
  (49, '@media', 1, 4),
  (50, 'watch', 1, 1),
  (50, 'ref', 0, 2),
  (50, 'v-if', 0, 3),
  (50, 'slot', 0, 4),
  (51, 'GET 参数在 URL 中，POST 参数通常在请求体中', 1, 1),
  (51, 'GET 不能携带参数', 0, 2),
  (51, 'POST 只能传输文件', 0, 3),
  (51, 'GET 请求不需要服务器响应', 0, 4);
INSERT INTO `question_choices` (`question_id`, `content`, `is_correct`, `sort`) VALUES
  (18, '21', 0, 1),
  (18, '80', 0, 2),
  (18, '443', 1, 3),
  (18, '3306', 0, 4),
  (19, 'SYN', 1, 1),
  (19, 'ACK', 1, 2),
  (19, 'FIN', 0, 3),
  (19, 'RST', 0, 4),
  (20, '物理层', 0, 1),
  (20, '数据链路层', 0, 2),
  (20, '传输层', 1, 3),
  (20, '应用层', 0, 4),
  (53, '将域名解析为 IP 地址', 1, 1),
  (53, '分配动态 IP 地址', 0, 2),
  (53, '加密网络流量', 0, 3),
  (53, '压缩传输数据', 0, 4),
  (21, '进程是资源分配的基本单位，线程是调度的基本单位', 1, 1),
  (21, '线程一定比进程安全', 0, 2),
  (21, '进程不能并发执行', 0, 3),
  (21, '线程之间不共享内存', 0, 4),
  (22, '互斥', 1, 1),
  (22, '请求并保持', 1, 2),
  (22, '不可剥夺', 1, 3),
  (22, '循环等待', 1, 4),
  (54, '扩大可用的地址空间', 1, 1),
  (54, '提高 CPU 主频', 0, 2),
  (54, '增加磁盘容量', 0, 3),
  (54, '替代物理内存', 0, 4),
  (55, '先来先服务', 0, 1),
  (55, '优先级调度', 1, 2),
  (55, '时间片轮转', 0, 3),
  (55, '多级反馈队列', 0, 4),
  (23, '保证一个类只有一个实例', 1, 1),
  (23, '提高程序运行速度', 0, 2),
  (23, '减少代码行数', 0, 3),
  (23, '实现多态', 0, 4),
  (24, '通知所有观察者', 1, 1),
  (24, '销毁所有观察者', 0, 2),
  (24, '阻塞等待观察者', 0, 3),
  (24, '修改观察者接口', 0, 4);

-- ============================================================================
-- 05 题目标准答案（选择题为选项字母，判断题为 TRUE/FALSE，简答题含关键词）
-- ============================================================================
INSERT INTO `question_answers` (`question_id`, `answer`, `keywords`) VALUES
  (1, 'C', NULL),
  (2, 'B', NULL),
  (3, 'B', NULL),
  (4, 'A,B,C', NULL),
  (5, 'B', NULL),
  (6, 'A,B,C', NULL),
  (7, 'B', NULL),
  (8, 'A', NULL),
  (9, 'A', NULL),
  (10, 'B', NULL),
  (11, 'A,B,C', NULL),
  (44, 'A,B,C', NULL),
  (45, 'A,B,C', NULL),
  (12, 'A', NULL),
  (13, 'A,B,C,D', NULL),
  (14, 'A', NULL),
  (46, 'A', NULL),
  (47, 'D', NULL),
  (48, 'A,B,C', NULL),
  (15, 'A', NULL),
  (16, 'A', NULL),
  (17, 'A,B,C', NULL),
  (49, 'D', NULL),
  (50, 'A', NULL),
  (51, 'A', NULL),
  (18, 'C', NULL),
  (19, 'A,B', NULL),
  (20, 'C', NULL),
  (53, 'A', NULL),
  (21, 'A', NULL),
  (22, 'A,B,C,D', NULL),
  (54, 'A', NULL),
  (55, 'B', NULL),
  (23, 'A', NULL),
  (24, 'A', NULL),
  (25, 'TRUE', NULL),
  (26, 'FALSE', NULL),
  (27, 'TRUE', NULL),
  (28, 'TRUE', NULL),
  (29, 'FALSE', NULL),
  (30, 'FALSE', NULL),
  (31, 'FALSE', NULL),
  (32, 'TRUE', NULL),
  (33, 'FALSE', NULL),
  (34, 'TRUE', NULL),
  (35, 'FALSE', NULL),
  (36, 'IoC（控制反转）把对象的创建和依赖关系的维护交给 Spring 容器，开发者通过配置或注解声明依赖，由容器完成注入。作用是降低组件之间的耦合度，提高可测试性和可维护性，并统一管理对象生命周期。', 'IoC,控制反转,容器,依赖注入,解耦'),
  (37, '优点：前后端可以并行开发，职责边界清晰；前端可独立部署、独立扩展；接口可被多端复用。缺点：首屏渲染和 SEO 需要额外处理；联调依赖接口契约；鉴权、跨域、部署链路更复杂。', '并行开发,职责清晰,独立部署,多端复用,接口契约,SEO'),
  (38, '入口层做限流和防刷（验证码、令牌桶）；活动前把库存预热到 Redis，用 Lua 脚本原子扣减，防止超卖；扣减成功后写入消息队列异步创建订单，数据库做最终扣减；通过幂等号防重复下单；对非核心链路降级，并做好熔断和监控。', '限流,防刷,Redis,原子扣减,消息队列,异步,幂等,防超卖'),
  (39, '用户登录成功后，服务端用密钥签发 JWT（Header.Payload.Signature）并返回客户端；客户端保存后在后续请求的 Authorization 头中携带；服务端验签并校验过期时间，通过后放行；令牌过期可使用刷新令牌重新获取。', '登录,签发,签名,Authorization,验签,过期,刷新令牌'),
  (40, '先看监控和日志确认影响范围与时间点，再沿链路追踪定位耗时环节；检查慢 SQL、索引缺失和锁等待；查看 CPU、内存、GC 与线程池；排查下游依赖、连接池和网络；确认是否有流量突增或发布变更，必要时回滚、限流或扩容。', '监控,日志,链路追踪,慢SQL,索引,GC,线程池,连接池,回滚'),
  (41, '查看连接池 active/idle/wait 指标和等待队列；排查慢查询、长事务和未关闭的连接（连接泄漏）；确认最大连接数是否小于业务并发，以及数据库端连接上限；解决方式包括修复泄漏、缩短事务、优化慢 SQL、合理调大池容量和超时时间，并增加监控告警。', '连接池,active,idle,等待,慢查询,长事务,连接泄漏,最大连接数'),
  (42, '核心表 short_link(id, short_code, original_url, user_id, create_time, expire_time, status)；发号器或哈希生成短码并保证唯一；写入时先查缓存再落库；访问时按短码查 Redis，未命中回源数据库并回填；返回 302 跳转并异步记录访问统计；对恶意刷量做限流。', '短码,发号器,哈希,唯一,Redis,302,统计,限流'),
  (43, '常用 Cache Aside：读时先查缓存，未命中查库并回填；写时先更新数据库再删除缓存。为降低并发脏数据，可使用延迟双删、订阅 binlog 异步刷新、设置合理过期时间，并通过重试和补偿达到最终一致；强一致场景应避免缓存或加分布式锁。', 'CacheAside,更新数据库,删除缓存,延迟双删,binlog,过期时间,最终一致');

-- ============================================================================
-- 06 试卷模块（5 份已发布 + 1 份草稿，总分均为 100）
-- ============================================================================
INSERT INTO `paper` (`id`, `name`, `description`, `status`, `total_score`, `question_count`, `duration`, `create_time`, `update_time`) VALUES
  (1, 'Java 基础知识测试', '覆盖 Java 基础语法、集合、Web 基础与 Spring 入门，适合作为入门测评。', 'PUBLISHED', 100, 10, 60, DATE_SUB(NOW(), INTERVAL 30 DAY), DATE_SUB(NOW(), INTERVAL 30 DAY)),
  (2, 'Spring Boot 框架开发测试', '考察 Spring IoC/AOP、Spring Boot 自动配置、事务与 Web 开发能力。', 'PUBLISHED', 100, 10, 90, DATE_SUB(NOW(), INTERVAL 24 DAY), DATE_SUB(NOW(), INTERVAL 24 DAY)),
  (3, '数据库与 SQL 专项测试', '覆盖 SQL 语法、索引、事务 ACID、隔离级别与连接池排查。', 'PUBLISHED', 100, 10, 45, DATE_SUB(NOW(), INTERVAL 18 DAY), DATE_SUB(NOW(), INTERVAL 18 DAY)),
  (4, '前端开发基础测试', 'Vue 3、CSS 盒模型、JavaScript 基础与前后端协作，草稿状态用于演示编辑。', 'DRAFT', 100, 10, 60, DATE_SUB(NOW(), INTERVAL 12 DAY), DATE_SUB(NOW(), INTERVAL 12 DAY)),
  (5, '计算机网络与操作系统综合测试', 'TCP/IP、DNS、进程线程、虚拟内存与线上故障排查。', 'PUBLISHED', 100, 10, 75, DATE_SUB(NOW(), INTERVAL 9 DAY), DATE_SUB(NOW(), INTERVAL 9 DAY)),
  (6, '架构设计与性能优化（AI 组卷）', '由 AI 智能组卷生成，覆盖设计模式、架构原则、缓存与系统设计。', 'PUBLISHED', 100, 10, 90, DATE_SUB(NOW(), INTERVAL 5 DAY), DATE_SUB(NOW(), INTERVAL 5 DAY));

-- ============================================================================
-- 07 试卷题目关联（每份试卷 10 题，分值合计 100）
-- ============================================================================
INSERT INTO `paper_question` (`paper_id`, `question_id`, `score`) VALUES
  (1, 1, 5),
  (1, 2, 5),
  (1, 3, 5),
  (1, 8, 5),
  (1, 4, 10),
  (1, 13, 10),
  (1, 25, 5),
  (1, 26, 5),
  (1, 36, 25),
  (1, 37, 25),
  (2, 5, 5),
  (2, 7, 5),
  (2, 8, 5),
  (2, 9, 5),
  (2, 10, 5),
  (2, 11, 10),
  (2, 44, 10),
  (2, 28, 5),
  (2, 36, 25),
  (2, 39, 25),
  (3, 12, 5),
  (3, 14, 5),
  (3, 46, 5),
  (3, 47, 5),
  (3, 13, 10),
  (3, 48, 10),
  (3, 33, 5),
  (3, 34, 5),
  (3, 41, 25),
  (3, 43, 25),
  (4, 15, 5),
  (4, 16, 5),
  (4, 49, 5),
  (4, 50, 5),
  (4, 51, 5),
  (4, 29, 5),
  (4, 30, 5),
  (4, 34, 5),
  (4, 37, 30),
  (4, 43, 30),
  (5, 18, 5),
  (5, 20, 5),
  (5, 21, 5),
  (5, 53, 5),
  (5, 54, 5),
  (5, 55, 5),
  (5, 33, 5),
  (5, 35, 5),
  (5, 40, 30),
  (5, 42, 30),
  (6, 9, 5),
  (6, 10, 5),
  (6, 14, 5),
  (6, 23, 5),
  (6, 24, 5),
  (6, 31, 5),
  (6, 32, 5),
  (6, 33, 5),
  (6, 42, 30),
  (6, 43, 30);

-- ============================================================================
-- 08 兼容表 exams / exam_questions
-- exam_records.exam_id 在 init_database_full.sql 中仍外键指向 exams(id)，
-- 因此这里写入与 paper 同 id 的镜像记录，避免外键失败；实际业务读取 paper。
-- ============================================================================
INSERT INTO `exams` (`id`, `name`, `description`, `duration`, `pass_score`, `total_score`, `question_count`, `status`, `create_time`, `update_time`) VALUES
  (1, 'Java 基础知识测试', '覆盖 Java 基础语法、集合、Web 基础与 Spring 入门，适合作为入门测评。', 60, 60, 100, 10, 'PUBLISHED', DATE_SUB(NOW(), INTERVAL 30 DAY), DATE_SUB(NOW(), INTERVAL 30 DAY)),
  (2, 'Spring Boot 框架开发测试', '考察 Spring IoC/AOP、Spring Boot 自动配置、事务与 Web 开发能力。', 90, 60, 100, 10, 'PUBLISHED', DATE_SUB(NOW(), INTERVAL 24 DAY), DATE_SUB(NOW(), INTERVAL 24 DAY)),
  (3, '数据库与 SQL 专项测试', '覆盖 SQL 语法、索引、事务 ACID、隔离级别与连接池排查。', 45, 60, 100, 10, 'PUBLISHED', DATE_SUB(NOW(), INTERVAL 18 DAY), DATE_SUB(NOW(), INTERVAL 18 DAY)),
  (4, '前端开发基础测试', 'Vue 3、CSS 盒模型、JavaScript 基础与前后端协作，草稿状态用于演示编辑。', 60, 60, 100, 10, 'DRAFT', DATE_SUB(NOW(), INTERVAL 12 DAY), DATE_SUB(NOW(), INTERVAL 12 DAY)),
  (5, '计算机网络与操作系统综合测试', 'TCP/IP、DNS、进程线程、虚拟内存与线上故障排查。', 75, 60, 100, 10, 'PUBLISHED', DATE_SUB(NOW(), INTERVAL 9 DAY), DATE_SUB(NOW(), INTERVAL 9 DAY)),
  (6, '架构设计与性能优化（AI 组卷）', '由 AI 智能组卷生成，覆盖设计模式、架构原则、缓存与系统设计。', 90, 60, 100, 10, 'PUBLISHED', DATE_SUB(NOW(), INTERVAL 5 DAY), DATE_SUB(NOW(), INTERVAL 5 DAY));

INSERT INTO `exam_questions` (`exam_id`, `question_id`, `question_score`, `question_order`) VALUES
  (1, 1, 5, 1),
  (1, 2, 5, 2),
  (1, 3, 5, 3),
  (1, 8, 5, 4),
  (1, 4, 10, 5),
  (1, 13, 10, 6),
  (1, 25, 5, 7),
  (1, 26, 5, 8),
  (1, 36, 25, 9),
  (1, 37, 25, 10),
  (2, 5, 5, 1),
  (2, 7, 5, 2),
  (2, 8, 5, 3),
  (2, 9, 5, 4),
  (2, 10, 5, 5),
  (2, 11, 10, 6),
  (2, 44, 10, 7),
  (2, 28, 5, 8),
  (2, 36, 25, 9),
  (2, 39, 25, 10),
  (3, 12, 5, 1),
  (3, 14, 5, 2),
  (3, 46, 5, 3),
  (3, 47, 5, 4),
  (3, 13, 10, 5),
  (3, 48, 10, 6),
  (3, 33, 5, 7),
  (3, 34, 5, 8),
  (3, 41, 25, 9),
  (3, 43, 25, 10),
  (4, 15, 5, 1),
  (4, 16, 5, 2),
  (4, 49, 5, 3),
  (4, 50, 5, 4),
  (4, 51, 5, 5),
  (4, 29, 5, 6),
  (4, 30, 5, 7),
  (4, 34, 5, 8),
  (4, 37, 30, 9),
  (4, 43, 30, 10),
  (5, 18, 5, 1),
  (5, 20, 5, 2),
  (5, 21, 5, 3),
  (5, 53, 5, 4),
  (5, 54, 5, 5),
  (5, 55, 5, 6),
  (5, 33, 5, 7),
  (5, 35, 5, 8),
  (5, 40, 30, 9),
  (5, 42, 30, 10),
  (6, 9, 5, 1),
  (6, 10, 5, 2),
  (6, 14, 5, 3),
  (6, 23, 5, 4),
  (6, 24, 5, 5),
  (6, 31, 5, 6),
  (6, 32, 5, 7),
  (6, 33, 5, 8),
  (6, 42, 30, 9),
  (6, 43, 30, 10);

-- ============================================================================
-- 09 考试记录模块（进行中 / 已完成待批阅 / 已批阅，含今日考试）
-- 状态必须使用中文：进行中、已完成、已批阅（排行榜 SQL 只取“已批阅”）
-- ============================================================================
INSERT INTO `exam_records` (`id`, `exam_id`, `student_name`, `score`, `answers`, `start_time`, `end_time`, `status`, `window_switches`, `create_time`, `update_time`) VALUES
  (1, 1, '张伟', 85, '本次考试共 10 题，答对 7 题，得分 85/100。基础较好，建议针对错题查漏补缺。', DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 6 DAY), INTERVAL 550 MINUTE), DATE_ADD(DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 6 DAY), INTERVAL 550 MINUTE), INTERVAL 48 MINUTE), '已批阅', 1, DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 6 DAY), INTERVAL 550 MINUTE), DATE_ADD(DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 6 DAY), INTERVAL 550 MINUTE), INTERVAL 48 MINUTE)),
  (2, 1, '李娜', 90, '本次考试共 10 题，答对 9 题，得分 90/100。整体掌握扎实，可以进入下一阶段学习。', DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 5 DAY), INTERVAL 840 MINUTE), DATE_ADD(DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 5 DAY), INTERVAL 840 MINUTE), INTERVAL 55 MINUTE), '已批阅', 0, DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 5 DAY), INTERVAL 840 MINUTE), DATE_ADD(DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 5 DAY), INTERVAL 840 MINUTE), INTERVAL 55 MINUTE)),
  (3, 1, '王强', 70, '本次考试共 10 题，答对 8 题，得分 70/100。部分知识点掌握不牢，建议复习错题并重新练习。', DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 4 DAY), INTERVAL 630 MINUTE), DATE_ADD(DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 4 DAY), INTERVAL 630 MINUTE), INTERVAL 41 MINUTE), '已批阅', 2, DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 4 DAY), INTERVAL 630 MINUTE), DATE_ADD(DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 4 DAY), INTERVAL 630 MINUTE), INTERVAL 41 MINUTE)),
  (4, 1, '刘洋', 0, NULL, DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 0 DAY), INTERVAL 520 MINUTE), DATE_ADD(DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 0 DAY), INTERVAL 520 MINUTE), INTERVAL 52 MINUTE), '已完成', 3, DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 0 DAY), INTERVAL 520 MINUTE), DATE_ADD(DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 0 DAY), INTERVAL 520 MINUTE), INTERVAL 52 MINUTE)),
  (5, 1, '陈静', 0, NULL, DATE_SUB(NOW(), INTERVAL 25 MINUTE), NULL, '进行中', 0, DATE_SUB(NOW(), INTERVAL 25 MINUTE), DATE_SUB(NOW(), INTERVAL 25 MINUTE)),
  (6, 2, '张伟', 85, '本次考试共 10 题，答对 7 题，得分 85/100。基础较好，建议针对错题查漏补缺。', DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 6 DAY), INTERVAL 900 MINUTE), DATE_ADD(DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 6 DAY), INTERVAL 900 MINUTE), INTERVAL 70 MINUTE), '已批阅', 0, DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 6 DAY), INTERVAL 900 MINUTE), DATE_ADD(DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 6 DAY), INTERVAL 900 MINUTE), INTERVAL 70 MINUTE)),
  (7, 2, '赵敏', 95, '本次考试共 10 题，答对 9 题，得分 95/100。整体掌握扎实，可以进入下一阶段学习。', DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 5 DAY), INTERVAL 560 MINUTE), DATE_ADD(DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 5 DAY), INTERVAL 560 MINUTE), INTERVAL 65 MINUTE), '已批阅', 1, DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 5 DAY), INTERVAL 560 MINUTE), DATE_ADD(DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 5 DAY), INTERVAL 560 MINUTE), INTERVAL 65 MINUTE)),
  (8, 2, '孙磊', 60, '本次考试共 10 题，答对 7 题，得分 60/100。部分知识点掌握不牢，建议复习错题并重新练习。', DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 3 DAY), INTERVAL 790 MINUTE), DATE_ADD(DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 3 DAY), INTERVAL 790 MINUTE), INTERVAL 80 MINUTE), '已批阅', 4, DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 3 DAY), INTERVAL 790 MINUTE), DATE_ADD(DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 3 DAY), INTERVAL 790 MINUTE), INTERVAL 80 MINUTE)),
  (9, 3, '李娜', 80, '本次考试共 10 题，答对 8 题，得分 80/100。基础较好，建议针对错题查漏补缺。', DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 5 DAY), INTERVAL 660 MINUTE), DATE_ADD(DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 5 DAY), INTERVAL 660 MINUTE), INTERVAL 38 MINUTE), '已批阅', 0, DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 5 DAY), INTERVAL 660 MINUTE), DATE_ADD(DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 5 DAY), INTERVAL 660 MINUTE), INTERVAL 38 MINUTE)),
  (10, 3, '周杰', 45, '本次考试共 10 题，答对 7 题，得分 45/100。基础较薄弱，建议系统学习后再参加补考。', DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 4 DAY), INTERVAL 980 MINUTE), DATE_ADD(DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 4 DAY), INTERVAL 980 MINUTE), INTERVAL 44 MINUTE), '已批阅', 2, DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 4 DAY), INTERVAL 980 MINUTE), DATE_ADD(DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 4 DAY), INTERVAL 980 MINUTE), INTERVAL 44 MINUTE)),
  (11, 3, '吴倩', 0, NULL, DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 0 DAY), INTERVAL 555 MINUTE), DATE_ADD(DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 0 DAY), INTERVAL 555 MINUTE), INTERVAL 40 MINUTE), '已完成', 1, DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 0 DAY), INTERVAL 555 MINUTE), DATE_ADD(DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 0 DAY), INTERVAL 555 MINUTE), INTERVAL 40 MINUTE)),
  (12, 5, '张伟', 70, '本次考试共 10 题，答对 9 题，得分 70/100。部分知识点掌握不牢，建议复习错题并重新练习。', DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 6 DAY), INTERVAL 1140 MINUTE), DATE_ADD(DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 6 DAY), INTERVAL 1140 MINUTE), INTERVAL 62 MINUTE), '已批阅', 0, DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 6 DAY), INTERVAL 1140 MINUTE), DATE_ADD(DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 6 DAY), INTERVAL 1140 MINUTE), INTERVAL 62 MINUTE)),
  (13, 5, '郑爽', 90, '本次考试共 10 题，答对 8 题，得分 90/100。整体掌握扎实，可以进入下一阶段学习。', DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 3 DAY), INTERVAL 645 MINUTE), DATE_ADD(DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 3 DAY), INTERVAL 645 MINUTE), INTERVAL 58 MINUTE), '已批阅', 1, DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 3 DAY), INTERVAL 645 MINUTE), DATE_ADD(DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 3 DAY), INTERVAL 645 MINUTE), INTERVAL 58 MINUTE)),
  (14, 1, '杨帆', 65, '本次考试共 10 题，答对 8 题，得分 65/100。部分知识点掌握不牢，建议复习错题并重新练习。', DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 2 DAY), INTERVAL 870 MINUTE), DATE_ADD(DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 2 DAY), INTERVAL 870 MINUTE), INTERVAL 50 MINUTE), '已批阅', 0, DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 2 DAY), INTERVAL 870 MINUTE), DATE_ADD(DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 2 DAY), INTERVAL 870 MINUTE), INTERVAL 50 MINUTE)),
  (15, 2, '黄丽', 80, '本次考试共 10 题，答对 8 题，得分 80/100。基础较好，建议针对错题查漏补缺。', DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 2 DAY), INTERVAL 590 MINUTE), DATE_ADD(DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 2 DAY), INTERVAL 590 MINUTE), INTERVAL 72 MINUTE), '已批阅', 0, DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 2 DAY), INTERVAL 590 MINUTE), DATE_ADD(DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 2 DAY), INTERVAL 590 MINUTE), INTERVAL 72 MINUTE)),
  (16, 3, '徐涛', 55, '本次考试共 10 题，答对 7 题，得分 55/100。基础较薄弱，建议系统学习后再参加补考。', DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 1 DAY), INTERVAL 910 MINUTE), DATE_ADD(DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 1 DAY), INTERVAL 910 MINUTE), INTERVAL 45 MINUTE), '已批阅', 3, DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 1 DAY), INTERVAL 910 MINUTE), DATE_ADD(DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 1 DAY), INTERVAL 910 MINUTE), INTERVAL 45 MINUTE)),
  (17, 1, '徐涛', 75, '本次考试共 10 题，答对 9 题，得分 75/100。基础较好，建议针对错题查漏补缺。', DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 7 DAY), INTERVAL 600 MINUTE), DATE_ADD(DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 7 DAY), INTERVAL 600 MINUTE), INTERVAL 47 MINUTE), '已批阅', 0, DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 7 DAY), INTERVAL 600 MINUTE), DATE_ADD(DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 7 DAY), INTERVAL 600 MINUTE), INTERVAL 47 MINUTE)),
  (18, 6, '王芳', 0, NULL, DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 0 DAY), INTERVAL 680 MINUTE), DATE_ADD(DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 0 DAY), INTERVAL 680 MINUTE), INTERVAL 66 MINUTE), '已完成', 0, DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 0 DAY), INTERVAL 680 MINUTE), DATE_ADD(DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 0 DAY), INTERVAL 680 MINUTE), INTERVAL 66 MINUTE)),
  (19, 6, '陈晨', 85, '本次考试共 10 题，答对 7 题，得分 85/100。基础较好，建议针对错题查漏补缺。', DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 2 DAY), INTERVAL 960 MINUTE), DATE_ADD(DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 2 DAY), INTERVAL 960 MINUTE), INTERVAL 75 MINUTE), '已批阅', 1, DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 2 DAY), INTERVAL 960 MINUTE), DATE_ADD(DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 2 DAY), INTERVAL 960 MINUTE), INTERVAL 75 MINUTE)),
  (20, 6, '周敏', 95, '本次考试共 10 题，答对 9 题，得分 95/100。整体掌握扎实，可以进入下一阶段学习。', DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 1 DAY), INTERVAL 540 MINUTE), DATE_ADD(DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 1 DAY), INTERVAL 540 MINUTE), INTERVAL 70 MINUTE), '已批阅', 0, DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 1 DAY), INTERVAL 540 MINUTE), DATE_ADD(DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 1 DAY), INTERVAL 540 MINUTE), INTERVAL 70 MINUTE)),
  (21, 6, '吴昊', 70, '本次考试共 10 题，答对 9 题，得分 70/100。部分知识点掌握不牢，建议复习错题并重新练习。', DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 1 DAY), INTERVAL 880 MINUTE), DATE_ADD(DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 1 DAY), INTERVAL 880 MINUTE), INTERVAL 68 MINUTE), '已批阅', 2, DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 1 DAY), INTERVAL 880 MINUTE), DATE_ADD(DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 1 DAY), INTERVAL 880 MINUTE), INTERVAL 68 MINUTE)),
  (22, 5, '何雪', 0, NULL, DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 0 DAY), INTERVAL 750 MINUTE), DATE_ADD(DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 0 DAY), INTERVAL 750 MINUTE), INTERVAL 55 MINUTE), '已完成', 1, DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 0 DAY), INTERVAL 750 MINUTE), DATE_ADD(DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 0 DAY), INTERVAL 750 MINUTE), INTERVAL 55 MINUTE)),
  (23, 5, '李明', 85, '本次考试共 10 题，答对 7 题，得分 85/100。基础较好，建议针对错题查漏补缺。', DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 7 DAY), INTERVAL 690 MINUTE), DATE_ADD(DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 7 DAY), INTERVAL 690 MINUTE), INTERVAL 60 MINUTE), '已批阅', 0, DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 7 DAY), INTERVAL 690 MINUTE), DATE_ADD(DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 7 DAY), INTERVAL 690 MINUTE), INTERVAL 60 MINUTE)),
  (24, 3, '王芳', 90, '本次考试共 10 题，答对 9 题，得分 90/100。整体掌握扎实，可以进入下一阶段学习。', DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 8 DAY), INTERVAL 920 MINUTE), DATE_ADD(DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 8 DAY), INTERVAL 920 MINUTE), INTERVAL 41 MINUTE), '已批阅', 0, DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 8 DAY), INTERVAL 920 MINUTE), DATE_ADD(DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 8 DAY), INTERVAL 920 MINUTE), INTERVAL 41 MINUTE));

-- ============================================================================
-- 10 答题明细模块（考试结果页逐题得分 / AI 评语）
-- is_correct: 1=正确 0=错误 2=部分正确
-- ============================================================================
INSERT INTO `answer_record` (`exam_record_id`, `question_id`, `user_answer`, `score`, `is_correct`, `ai_correction`) VALUES
  (1, 1, 'D', 0, 0, NULL),
  (1, 2, 'C', 0, 0, NULL),
  (1, 3, 'C', 0, 0, NULL),
  (1, 8, 'A', 5, 1, NULL),
  (1, 4, 'A,B,C', 10, 1, NULL),
  (1, 13, 'A,B,C,D', 10, 1, NULL),
  (1, 25, 'T', 5, 1, NULL),
  (1, 26, 'F', 5, 1, NULL),
  (1, 36, 'IoC（控制反转）把对象的创建和依赖关系的维护交给 Spring 容器，开发者通过配置或注解声明依赖，由容器完成注入。作用是降低组件之间的耦合度，提高可测试性和可维护性，并统一管理对象生命周期。', 25, 1, NULL),
  (1, 37, '优点：前后端可以并行开发，职责边界清晰；前端可独立部署、独立扩展；接口可被多端复用。缺点：首屏渲染和 SEO 需要额外处理；联调依赖接口契约；鉴权、跨域、部署链路更复杂。', 25, 1, NULL),
  (2, 1, 'C', 5, 1, NULL),
  (2, 2, 'B', 5, 1, NULL),
  (2, 3, 'B', 5, 1, NULL),
  (2, 8, 'A', 5, 1, NULL),
  (2, 4, 'A', 0, 0, NULL),
  (2, 13, 'A,B,C,D', 10, 1, NULL),
  (2, 25, 'T', 5, 1, NULL),
  (2, 26, 'F', 5, 1, NULL),
  (2, 36, 'IoC（控制反转）把对象的创建和依赖关系的维护交给 Spring 容器，开发者通过配置或注解声明依赖，由容器完成注入。作用是降低组件之间的耦合度，提高可测试性和可维护性，并统一管理对象生命周期。', 25, 1, NULL),
  (2, 37, '优点：前后端可以并行开发，职责边界清晰；前端可独立部署、独立扩展；接口可被多端复用。缺点：首屏渲染和 SEO 需要额外处理；联调依赖接口契约；鉴权、跨域、部署链路更复杂。', 25, 1, NULL),
  (3, 1, 'D', 0, 0, NULL),
  (3, 2, 'B', 5, 1, NULL),
  (3, 3, 'B', 5, 1, NULL),
  (3, 8, 'A', 5, 1, NULL),
  (3, 4, 'A,B,C', 10, 1, NULL),
  (3, 13, 'A,B,C,D', 10, 1, NULL),
  (3, 25, 'T', 5, 1, NULL),
  (3, 26, 'F', 5, 1, NULL),
  (3, 36, '没复习到这道题，只能凭印象写了一点，思路不太完整。', 0, 0, '答案未覆盖关键知识点，建议结合课程重新梳理。'),
  (3, 37, '优点：前后端可以并行开发，职责边界清晰；前端可独立部署、独立扩展；接口可被多端复用。缺点：首屏渲染和 SEO 需要额外处理；联调依赖接口契约；鉴权、跨域、部署链路更复杂。', 25, 1, NULL),
  (4, 1, 'C', NULL, NULL, NULL),
  (4, 2, 'B', NULL, NULL, NULL),
  (4, 3, 'B', NULL, NULL, NULL),
  (4, 8, 'A', NULL, NULL, NULL),
  (4, 4, 'A,B,C', NULL, NULL, NULL),
  (4, 13, 'A,B,C,D', NULL, NULL, NULL),
  (4, 25, 'T', NULL, NULL, NULL),
  (4, 26, 'F', NULL, NULL, NULL),
  (4, 36, 'IoC（控制反转）把对象的创建和依赖关系的维护交给 Spring 容器，开发者通过配置或注解声明依赖，由容器完成注入。作用是降低组件之间的耦合度，提高可测试性和可维护性，并统一管理对象生命周期。', NULL, NULL, NULL),
  (4, 37, '优点：前后端可以并行开发，职责边界清晰；前端可独立部署、独立扩展；接口可被多端复用。缺点：首屏渲染和 SEO 需要额外处理；联调依赖接口契约；鉴权、跨域、部署链路更复杂。', NULL, NULL, NULL),
  (6, 5, 'C', 0, 0, NULL),
  (6, 7, 'C', 0, 0, NULL),
  (6, 8, 'B', 0, 0, NULL),
  (6, 9, 'A', 5, 1, NULL),
  (6, 10, 'B', 5, 1, NULL),
  (6, 11, 'A,B,C', 10, 1, NULL),
  (6, 44, 'A,B,C', 10, 1, NULL),
  (6, 28, 'T', 5, 1, NULL),
  (6, 36, 'IoC（控制反转）把对象的创建和依赖关系的维护交给 Spring 容器，开发者通过配置或注解声明依赖，由容器完成注入。作用是降低组件之间的耦合度，提高可测试性和可维护性，并统一管理对象生命周期。', 25, 1, NULL),
  (6, 39, '用户登录成功后，服务端用密钥签发 JWT（Header.Payload.Signature）并返回客户端；客户端保存后在后续请求的 Authorization 头中携带；服务端验签并校验过期时间，通过后放行；令牌过期可使用刷新令牌重新获取。', 25, 1, NULL),
  (7, 5, 'B', 5, 1, NULL),
  (7, 7, 'B', 5, 1, NULL),
  (7, 8, 'A', 5, 1, NULL),
  (7, 9, 'B', 0, 0, NULL),
  (7, 10, 'B', 5, 1, NULL),
  (7, 11, 'A,B,C', 10, 1, NULL),
  (7, 44, 'A,B,C', 10, 1, NULL),
  (7, 28, 'T', 5, 1, NULL),
  (7, 36, 'IoC（控制反转）把对象的创建和依赖关系的维护交给 Spring 容器，开发者通过配置或注解声明依赖，由容器完成注入。作用是降低组件之间的耦合度，提高可测试性和可维护性，并统一管理对象生命周期。', 25, 1, NULL),
  (7, 39, '用户登录成功后，服务端用密钥签发 JWT（Header.Payload.Signature）并返回客户端；客户端保存后在后续请求的 Authorization 头中携带；服务端验签并校验过期时间，通过后放行；令牌过期可使用刷新令牌重新获取。', 25, 1, NULL),
  (8, 5, 'C', 0, 0, NULL),
  (8, 7, 'B', 5, 1, NULL),
  (8, 8, 'A', 5, 1, NULL),
  (8, 9, 'A', 5, 1, NULL),
  (8, 10, 'B', 5, 1, NULL),
  (8, 11, 'A', 0, 0, NULL),
  (8, 44, 'A,B,C', 10, 1, NULL),
  (8, 28, 'T', 5, 1, NULL),
  (8, 36, '没复习到这道题，只能凭印象写了一点，思路不太完整。', 0, 0, '答案未覆盖关键知识点，建议结合课程重新梳理。'),
  (8, 39, '用户登录成功后，服务端用密钥签发 JWT（Header.Payload.Signature）并返回客户端；客户端保存后在后续请求的 Authorization 头中携带；服务端验签并校验过期时间，通过后放行；令牌过期可使用刷新令牌重新获取。', 25, 1, NULL),
  (9, 12, 'A', 5, 1, NULL),
  (9, 14, 'A', 5, 1, NULL),
  (9, 46, 'A', 5, 1, NULL),
  (9, 47, 'D', 5, 1, NULL),
  (9, 13, 'A', 0, 0, NULL),
  (9, 48, 'A', 0, 0, NULL),
  (9, 33, 'F', 5, 1, NULL),
  (9, 34, 'T', 5, 1, NULL),
  (9, 41, '查看连接池 active/idle/wait 指标和等待队列；排查慢查询、长事务和未关闭的连接（连接泄漏）；确认最大连接数是否小于业务并发，以及数据库端连接上限；解决方式包括修复泄漏、缩短事务、优化慢 SQL、合理调大池容量和超时时间，并增加监控告警。', 25, 1, NULL),
  (9, 43, '常用 Cache Aside：读时先查缓存，未命中查库并回填；写时先更新数据库再删除缓存。为降低并发脏数据，可使用延迟双删、订阅 binlog 异步刷新、设置合理过期时间，并通过重试和补偿达到最终一致；强一致场景应避免缓存或加分布式锁。', 25, 1, NULL),
  (10, 12, 'B', 0, 0, NULL),
  (10, 14, 'A', 5, 1, NULL),
  (10, 46, 'A', 5, 1, NULL),
  (10, 47, 'D', 5, 1, NULL),
  (10, 13, 'A,B,C,D', 10, 1, NULL),
  (10, 48, 'A,B,C', 10, 1, NULL),
  (10, 33, 'F', 5, 1, NULL),
  (10, 34, 'T', 5, 1, NULL),
  (10, 41, '没复习到这道题，只能凭印象写了一点，思路不太完整。', 0, 0, '答案未覆盖关键知识点，建议结合课程重新梳理。'),
  (10, 43, '没复习到这道题，只能凭印象写了一点，思路不太完整。', 0, 0, '答案未覆盖关键知识点，建议结合课程重新梳理。'),
  (11, 12, 'A', NULL, NULL, NULL),
  (11, 14, 'A', NULL, NULL, NULL),
  (11, 46, 'A', NULL, NULL, NULL),
  (11, 47, 'D', NULL, NULL, NULL),
  (11, 13, 'A,B,C,D', NULL, NULL, NULL),
  (11, 48, 'A,B,C', NULL, NULL, NULL),
  (11, 33, 'F', NULL, NULL, NULL),
  (11, 34, 'T', NULL, NULL, NULL),
  (11, 41, '查看连接池 active/idle/wait 指标和等待队列；排查慢查询、长事务和未关闭的连接（连接泄漏）；确认最大连接数是否小于业务并发，以及数据库端连接上限；解决方式包括修复泄漏、缩短事务、优化慢 SQL、合理调大池容量和超时时间，并增加监控告警。', NULL, NULL, NULL),
  (11, 43, '常用 Cache Aside：读时先查缓存，未命中查库并回填；写时先更新数据库再删除缓存。为降低并发脏数据，可使用延迟双删、订阅 binlog 异步刷新、设置合理过期时间，并通过重试和补偿达到最终一致；强一致场景应避免缓存或加分布式锁。', NULL, NULL, NULL);
INSERT INTO `answer_record` (`exam_record_id`, `question_id`, `user_answer`, `score`, `is_correct`, `ai_correction`) VALUES
  (12, 18, 'C', 5, 1, NULL),
  (12, 20, 'C', 5, 1, NULL),
  (12, 21, 'A', 5, 1, NULL),
  (12, 53, 'A', 5, 1, NULL),
  (12, 54, 'A', 5, 1, NULL),
  (12, 55, 'B', 5, 1, NULL),
  (12, 33, 'F', 5, 1, NULL),
  (12, 35, 'F', 5, 1, NULL),
  (12, 40, '没复习到这道题，只能凭印象写了一点，思路不太完整。', 0, 0, '答案未覆盖关键知识点，建议结合课程重新梳理。'),
  (12, 42, '核心表 short_link(id, short_code, original_url, user_id, create_time, expire_time, status)；发号器或哈希生成短码并保证唯一；写入时先查缓存再落库；访问时按短码查 Redis，未命中回源数据库并回填；返回 302 跳转并异步记录访问统计；对恶意刷量做限流。', 30, 1, NULL),
  (13, 18, 'D', 0, 0, NULL),
  (13, 20, 'D', 0, 0, NULL),
  (13, 21, 'A', 5, 1, NULL),
  (13, 53, 'A', 5, 1, NULL),
  (13, 54, 'A', 5, 1, NULL),
  (13, 55, 'B', 5, 1, NULL),
  (13, 33, 'F', 5, 1, NULL),
  (13, 35, 'F', 5, 1, NULL),
  (13, 40, '先看监控和日志确认影响范围与时间点，再沿链路追踪定位耗时环节；检查慢 SQL、索引缺失和锁等待；查看 CPU、内存、GC 与线程池；排查下游依赖、连接池和网络；确认是否有流量突增或发布变更，必要时回滚、限流或扩容。', 30, 1, NULL),
  (13, 42, '核心表 short_link(id, short_code, original_url, user_id, create_time, expire_time, status)；发号器或哈希生成短码并保证唯一；写入时先查缓存再落库；访问时按短码查 Redis，未命中回源数据库并回填；返回 302 跳转并异步记录访问统计；对恶意刷量做限流。', 30, 1, NULL),
  (14, 1, 'C', 5, 1, NULL),
  (14, 2, 'B', 5, 1, NULL),
  (14, 3, 'B', 5, 1, NULL),
  (14, 8, 'A', 5, 1, NULL),
  (14, 4, 'A,B,C', 10, 1, NULL),
  (14, 13, 'A,B,C,D', 10, 1, NULL),
  (14, 25, 'T', 5, 1, NULL),
  (14, 26, 'F', 5, 1, NULL),
  (14, 36, 'IoC 就是控制反转，把对象交给容器管理，可以降低耦合。', 15, 2, '要点覆盖不完整：提到了控制反转和容器，但未说明依赖注入与解耦作用，建议补充。'),
  (14, 37, '没复习到这道题，只能凭印象写了一点，思路不太完整。', 0, 0, '答案未覆盖关键知识点，建议结合课程重新梳理。'),
  (15, 5, 'B', 5, 1, NULL),
  (15, 7, 'B', 5, 1, NULL),
  (15, 8, 'A', 5, 1, NULL),
  (15, 9, 'A', 5, 1, NULL),
  (15, 10, 'B', 5, 1, NULL),
  (15, 11, 'A', 0, 0, NULL),
  (15, 44, 'A', 0, 0, NULL),
  (15, 28, 'T', 5, 1, NULL),
  (15, 36, 'IoC（控制反转）把对象的创建和依赖关系的维护交给 Spring 容器，开发者通过配置或注解声明依赖，由容器完成注入。作用是降低组件之间的耦合度，提高可测试性和可维护性，并统一管理对象生命周期。', 25, 1, NULL),
  (15, 39, '用户登录成功后，服务端用密钥签发 JWT（Header.Payload.Signature）并返回客户端；客户端保存后在后续请求的 Authorization 头中携带；服务端验签并校验过期时间，通过后放行；令牌过期可使用刷新令牌重新获取。', 25, 1, NULL),
  (16, 12, 'A', 5, 1, NULL),
  (16, 14, 'A', 5, 1, NULL),
  (16, 46, 'A', 5, 1, NULL),
  (16, 47, 'D', 5, 1, NULL),
  (16, 13, 'A', 0, 0, NULL),
  (16, 48, 'A', 0, 0, NULL),
  (16, 33, 'F', 5, 1, NULL),
  (16, 34, 'T', 5, 1, NULL),
  (16, 41, '没复习到这道题，只能凭印象写了一点，思路不太完整。', 0, 0, '答案未覆盖关键知识点，建议结合课程重新梳理。'),
  (16, 43, '常用 Cache Aside：读时先查缓存，未命中查库并回填；写时先更新数据库再删除缓存。为降低并发脏数据，可使用延迟双删、订阅 binlog 异步刷新、设置合理过期时间，并通过重试和补偿达到最终一致；强一致场景应避免缓存或加分布式锁。', 25, 1, NULL),
  (17, 1, 'C', 5, 1, NULL),
  (17, 2, 'B', 5, 1, NULL),
  (17, 3, 'B', 5, 1, NULL),
  (17, 8, 'A', 5, 1, NULL),
  (17, 4, 'A,B,C', 10, 1, NULL),
  (17, 13, 'A,B,C,D', 10, 1, NULL),
  (17, 25, 'T', 5, 1, NULL),
  (17, 26, 'F', 5, 1, NULL),
  (17, 36, 'IoC（控制反转）把对象的创建和依赖关系的维护交给 Spring 容器，开发者通过配置或注解声明依赖，由容器完成注入。作用是降低组件之间的耦合度，提高可测试性和可维护性，并统一管理对象生命周期。', 25, 1, NULL),
  (17, 37, '没复习到这道题，只能凭印象写了一点，思路不太完整。', 0, 0, '答案未覆盖关键知识点，建议结合课程重新梳理。'),
  (18, 9, 'A', NULL, NULL, NULL),
  (18, 10, 'B', NULL, NULL, NULL),
  (18, 14, 'A', NULL, NULL, NULL),
  (18, 23, 'A', NULL, NULL, NULL),
  (18, 24, 'A', NULL, NULL, NULL),
  (18, 31, 'F', NULL, NULL, NULL),
  (18, 32, 'T', NULL, NULL, NULL),
  (18, 33, 'F', NULL, NULL, NULL),
  (18, 42, '核心表 short_link(id, short_code, original_url, user_id, create_time, expire_time, status)；发号器或哈希生成短码并保证唯一；写入时先查缓存再落库；访问时按短码查 Redis，未命中回源数据库并回填；返回 302 跳转并异步记录访问统计；对恶意刷量做限流。', NULL, NULL, NULL),
  (18, 43, '常用 Cache Aside：读时先查缓存，未命中查库并回填；写时先更新数据库再删除缓存。为降低并发脏数据，可使用延迟双删、订阅 binlog 异步刷新、设置合理过期时间，并通过重试和补偿达到最终一致；强一致场景应避免缓存或加分布式锁。', NULL, NULL, NULL),
  (19, 9, 'B', 0, 0, NULL),
  (19, 10, 'C', 0, 0, NULL),
  (19, 14, 'B', 0, 0, NULL),
  (19, 23, 'A', 5, 1, NULL),
  (19, 24, 'A', 5, 1, NULL),
  (19, 31, 'F', 5, 1, NULL),
  (19, 32, 'T', 5, 1, NULL),
  (19, 33, 'F', 5, 1, NULL),
  (19, 42, '核心表 short_link(id, short_code, original_url, user_id, create_time, expire_time, status)；发号器或哈希生成短码并保证唯一；写入时先查缓存再落库；访问时按短码查 Redis，未命中回源数据库并回填；返回 302 跳转并异步记录访问统计；对恶意刷量做限流。', 30, 1, NULL),
  (19, 43, '常用 Cache Aside：读时先查缓存，未命中查库并回填；写时先更新数据库再删除缓存。为降低并发脏数据，可使用延迟双删、订阅 binlog 异步刷新、设置合理过期时间，并通过重试和补偿达到最终一致；强一致场景应避免缓存或加分布式锁。', 30, 1, NULL),
  (20, 9, 'A', 5, 1, NULL),
  (20, 10, 'B', 5, 1, NULL),
  (20, 14, 'A', 5, 1, NULL),
  (20, 23, 'B', 0, 0, NULL),
  (20, 24, 'A', 5, 1, NULL),
  (20, 31, 'F', 5, 1, NULL),
  (20, 32, 'T', 5, 1, NULL),
  (20, 33, 'F', 5, 1, NULL),
  (20, 42, '核心表 short_link(id, short_code, original_url, user_id, create_time, expire_time, status)；发号器或哈希生成短码并保证唯一；写入时先查缓存再落库；访问时按短码查 Redis，未命中回源数据库并回填；返回 302 跳转并异步记录访问统计；对恶意刷量做限流。', 30, 1, NULL),
  (20, 43, '常用 Cache Aside：读时先查缓存，未命中查库并回填；写时先更新数据库再删除缓存。为降低并发脏数据，可使用延迟双删、订阅 binlog 异步刷新、设置合理过期时间，并通过重试和补偿达到最终一致；强一致场景应避免缓存或加分布式锁。', 30, 1, NULL),
  (21, 9, 'A', 5, 1, NULL),
  (21, 10, 'B', 5, 1, NULL),
  (21, 14, 'A', 5, 1, NULL),
  (21, 23, 'A', 5, 1, NULL),
  (21, 24, 'A', 5, 1, NULL),
  (21, 31, 'F', 5, 1, NULL),
  (21, 32, 'T', 5, 1, NULL),
  (21, 33, 'F', 5, 1, NULL),
  (21, 42, '没复习到这道题，只能凭印象写了一点，思路不太完整。', 0, 0, '答案未覆盖关键知识点，建议结合课程重新梳理。'),
  (21, 43, '常用 Cache Aside：读时先查缓存，未命中查库并回填；写时先更新数据库再删除缓存。为降低并发脏数据，可使用延迟双删、订阅 binlog 异步刷新、设置合理过期时间，并通过重试和补偿达到最终一致；强一致场景应避免缓存或加分布式锁。', 30, 1, NULL);
INSERT INTO `answer_record` (`exam_record_id`, `question_id`, `user_answer`, `score`, `is_correct`, `ai_correction`) VALUES
  (22, 18, 'C', NULL, NULL, NULL),
  (22, 20, 'C', NULL, NULL, NULL),
  (22, 21, 'A', NULL, NULL, NULL),
  (22, 53, 'A', NULL, NULL, NULL),
  (22, 54, 'A', NULL, NULL, NULL),
  (22, 55, 'B', NULL, NULL, NULL),
  (22, 33, 'F', NULL, NULL, NULL),
  (22, 35, 'F', NULL, NULL, NULL),
  (22, 40, '先看监控和日志确认影响范围与时间点，再沿链路追踪定位耗时环节；检查慢 SQL、索引缺失和锁等待；查看 CPU、内存、GC 与线程池；排查下游依赖、连接池和网络；确认是否有流量突增或发布变更，必要时回滚、限流或扩容。', NULL, NULL, NULL),
  (22, 42, '核心表 short_link(id, short_code, original_url, user_id, create_time, expire_time, status)；发号器或哈希生成短码并保证唯一；写入时先查缓存再落库；访问时按短码查 Redis，未命中回源数据库并回填；返回 302 跳转并异步记录访问统计；对恶意刷量做限流。', NULL, NULL, NULL),
  (23, 18, 'D', 0, 0, NULL),
  (23, 20, 'D', 0, 0, NULL),
  (23, 21, 'B', 0, 0, NULL),
  (23, 53, 'A', 5, 1, NULL),
  (23, 54, 'A', 5, 1, NULL),
  (23, 55, 'B', 5, 1, NULL),
  (23, 33, 'F', 5, 1, NULL),
  (23, 35, 'F', 5, 1, NULL),
  (23, 40, '先看监控和日志确认影响范围与时间点，再沿链路追踪定位耗时环节；检查慢 SQL、索引缺失和锁等待；查看 CPU、内存、GC 与线程池；排查下游依赖、连接池和网络；确认是否有流量突增或发布变更，必要时回滚、限流或扩容。', 30, 1, NULL),
  (23, 42, '核心表 short_link(id, short_code, original_url, user_id, create_time, expire_time, status)；发号器或哈希生成短码并保证唯一；写入时先查缓存再落库；访问时按短码查 Redis，未命中回源数据库并回填；返回 302 跳转并异步记录访问统计；对恶意刷量做限流。', 30, 1, NULL),
  (24, 12, 'A', 5, 1, NULL),
  (24, 14, 'A', 5, 1, NULL),
  (24, 46, 'A', 5, 1, NULL),
  (24, 47, 'D', 5, 1, NULL),
  (24, 13, 'A', 0, 0, NULL),
  (24, 48, 'A,B,C', 10, 1, NULL),
  (24, 33, 'F', 5, 1, NULL),
  (24, 34, 'T', 5, 1, NULL),
  (24, 41, '查看连接池 active/idle/wait 指标和等待队列；排查慢查询、长事务和未关闭的连接（连接泄漏）；确认最大连接数是否小于业务并发，以及数据库端连接上限；解决方式包括修复泄漏、缩短事务、优化慢 SQL、合理调大池容量和超时时间，并增加监控告警。', 25, 1, NULL),
  (24, 43, '常用 Cache Aside：读时先查缓存，未命中查库并回填；写时先更新数据库再删除缓存。为降低并发脏数据，可使用延迟双删、订阅 binlog 异步刷新、设置合理过期时间，并通过重试和补偿达到最终一致；强一致场景应避免缓存或加分布式锁。', 25, 1, NULL);

-- ============================================================================
-- 11 轮播图模块（4 启用 + 1 禁用）
-- ============================================================================
INSERT INTO `banners` (`id`, `title`, `description`, `image_url`, `link_url`, `sort_order`, `is_active`, `create_time`, `update_time`) VALUES
  (1, '智能刷题，随时开练', '覆盖 Java、数据库、前端等 19 个技术分类，支持按难度和题型筛选。', 'https://picsum.photos/seed/exam-banner-practice/1600/500', '/practice', 1, 1, DATE_SUB(NOW(), INTERVAL 3 DAY), DATE_SUB(NOW(), INTERVAL 3 DAY)),
  (2, '企业真题，直击面试', '聚合一线互联网企业面试真题，按公司、方向、年份快速检索。', 'https://picsum.photos/seed/exam-banner-interview/1600/500', '/interview-questions', 2, 1, DATE_SUB(NOW(), INTERVAL 3 DAY), DATE_SUB(NOW(), INTERVAL 3 DAY)),
  (3, '3 分钟技术短视频', '用碎片时间掌握一个知识点，支持点赞、投稿与分类检索。', 'https://picsum.photos/seed/exam-banner-video/1600/500', '/videos', 3, 1, DATE_SUB(NOW(), INTERVAL 3 DAY), DATE_SUB(NOW(), INTERVAL 3 DAY)),
  (4, '在线考试，检验成果', '选择已发布试卷开始考试，交卷后自动批阅并生成成绩分析。', 'https://picsum.photos/seed/exam-banner-exam/1600/500', '/exam/list', 4, 1, DATE_SUB(NOW(), INTERVAL 3 DAY), DATE_SUB(NOW(), INTERVAL 3 DAY)),
  (5, '旧版活动（已下线）', '该轮播图处于禁用状态，用于验证后台启用/禁用切换。', 'https://picsum.photos/seed/exam-banner-offline/1600/500', '/home', 5, 0, DATE_SUB(NOW(), INTERVAL 2 DAY), DATE_SUB(NOW(), INTERVAL 2 DAY));

-- ============================================================================
-- 12 公告模块（3 种类型 + 3 档优先级 + 启用/禁用）
-- ============================================================================
INSERT INTO `notices` (`id`, `title`, `content`, `type`, `priority`, `is_active`, `create_time`, `update_time`) VALUES
  (1, '系统维护通知', '平台将于本周日 22:00-24:00 进行数据库升级，期间在线考试和视频播放可能短暂中断，请合理安排考试时间。', 'SYSTEM', 2, 1, DATE_SUB(NOW(), INTERVAL 1 DAY), DATE_SUB(NOW(), INTERVAL 1 DAY)),
  (2, 'AI 智能组卷功能上线', '试卷管理新增 AI 智能组卷：按题型、分类、难度和数量自动抽题，生成后可在试卷管理中发布。', 'FEATURE', 1, 1, DATE_SUB(NOW(), INTERVAL 2 DAY), DATE_SUB(NOW(), INTERVAL 2 DAY)),
  (3, '2026 年春季在线考试安排', '春季测评将于本月 20 日开放，包含 Java 基础、Spring Boot、数据库三门科目，请在考试列表中提前确认试卷状态。', 'NOTICE', 1, 1, DATE_SUB(NOW(), INTERVAL 3 DAY), DATE_SUB(NOW(), INTERVAL 3 DAY)),
  (4, '关于规范考试纪律的提醒', '考试过程中请勿切换窗口或刷新页面，系统会记录切屏次数；切屏超过 5 次将标记为异常并人工复核。', 'NOTICE', 0, 1, DATE_SUB(NOW(), INTERVAL 5 DAY), DATE_SUB(NOW(), INTERVAL 5 DAY)),
  (5, '平台使用指南更新', '新增刷题收藏、错题统计和考试成绩排行榜说明，可在首页公告中查看最新指南。', 'SYSTEM', 0, 1, DATE_SUB(NOW(), INTERVAL 8 DAY), DATE_SUB(NOW(), INTERVAL 8 DAY)),
  (6, '历史公告：五一学习打卡活动', '该公告已下线，用于验证公告启用/禁用状态切换。', 'NOTICE', 0, 0, DATE_SUB(NOW(), INTERVAL 20 DAY), DATE_SUB(NOW(), INTERVAL 20 DAY));

-- ============================================================================
-- 13 视频分类模块（4 个一级 + 9 个二级，1 个禁用）
-- ============================================================================
INSERT INTO `video_categories` (`id`, `name`, `description`, `parent_id`, `sort_order`, `status`, `created_at`, `updated_at`) VALUES
  (1, '后端开发', 'Java、Spring、数据库等后端技术', 0, 1, 1, DATE_SUB(NOW(), INTERVAL 45 DAY), DATE_SUB(NOW(), INTERVAL 45 DAY)),
  (2, '前端开发', 'Vue、CSS、JavaScript 等前端技术', 0, 2, 1, DATE_SUB(NOW(), INTERVAL 45 DAY), DATE_SUB(NOW(), INTERVAL 45 DAY)),
  (3, '人工智能', 'Python、机器学习与算法入门', 0, 3, 1, DATE_SUB(NOW(), INTERVAL 45 DAY), DATE_SUB(NOW(), INTERVAL 45 DAY)),
  (4, '职场技能', '面试技巧、职业规划与团队协作', 0, 4, 1, DATE_SUB(NOW(), INTERVAL 45 DAY), DATE_SUB(NOW(), INTERVAL 45 DAY)),
  (5, 'Java 基础', 'Java 语法、集合与面向对象', 1, 1, 1, DATE_SUB(NOW(), INTERVAL 45 DAY), DATE_SUB(NOW(), INTERVAL 45 DAY)),
  (6, 'Spring 全家桶', 'Spring Boot、Spring MVC、MyBatis', 1, 2, 1, DATE_SUB(NOW(), INTERVAL 45 DAY), DATE_SUB(NOW(), INTERVAL 45 DAY)),
  (7, '数据库', 'MySQL、Redis 与 SQL 优化', 1, 3, 1, DATE_SUB(NOW(), INTERVAL 45 DAY), DATE_SUB(NOW(), INTERVAL 45 DAY)),
  (8, 'Vue.js', 'Vue 3 组合式 API 与工程化', 2, 1, 1, DATE_SUB(NOW(), INTERVAL 45 DAY), DATE_SUB(NOW(), INTERVAL 45 DAY)),
  (9, 'CSS 实战', '布局、动画与响应式设计', 2, 2, 1, DATE_SUB(NOW(), INTERVAL 45 DAY), DATE_SUB(NOW(), INTERVAL 45 DAY)),
  (10, 'Python', 'Python 语法与数据处理', 3, 1, 1, DATE_SUB(NOW(), INTERVAL 45 DAY), DATE_SUB(NOW(), INTERVAL 45 DAY)),
  (11, '机器学习', '模型、特征工程与调优', 3, 2, 1, DATE_SUB(NOW(), INTERVAL 45 DAY), DATE_SUB(NOW(), INTERVAL 45 DAY)),
  (12, '面试技巧', '自我介绍、项目复盘与反问', 4, 1, 1, DATE_SUB(NOW(), INTERVAL 45 DAY), DATE_SUB(NOW(), INTERVAL 45 DAY)),
  (13, '职业规划', '技术路线与成长路径', 4, 2, 0, DATE_SUB(NOW(), INTERVAL 45 DAY), DATE_SUB(NOW(), INTERVAL 45 DAY));

-- ============================================================================
-- 14 视频模块（12 已发布 + 待审核/已拒绝/已下架 各 1）
-- ============================================================================
INSERT INTO `videos` (`id`, `title`, `description`, `category_id`, `file_url`, `cover_url`, `duration`, `file_size`, `uploader_name`, `uploader_type`, `user_id`, `admin_id`, `status`, `audit_admin_id`, `audit_time`, `audit_reason`, `view_count`, `like_count`, `tags`, `created_at`, `updated_at`) VALUES
  (1, 'Java 基础语法 3 分钟速览', '用 3 分钟回顾变量、运算符、流程控制和数组等 Java 基础语法。', 5, 'https://www.w3schools.com/html/mov_bbb.mp4', 'https://picsum.photos/seed/exam-video-1/800/450', 185, 1179648, '平台官方', 2, NULL, 1, 1, 1, DATE_SUB(NOW(), INTERVAL 1 DAY), NULL, 1520, 86, 'Java,基础,语法', DATE_SUB(NOW(), INTERVAL 2 DAY), DATE_SUB(NOW(), INTERVAL 2 DAY)),
  (2, 'Spring Boot 自动配置原理', '从 @SpringBootApplication 出发，讲清自动配置类的加载与条件装配。', 6, 'https://www.w3schools.com/html/mov_bbb.mp4', 'https://picsum.photos/seed/exam-video-2/800/450', 240, 1310720, '平台官方', 2, NULL, 1, 1, 1, DATE_SUB(NOW(), INTERVAL 3 DAY), NULL, 1180, 74, 'Spring Boot,自动配置,源码', DATE_SUB(NOW(), INTERVAL 4 DAY), DATE_SUB(NOW(), INTERVAL 4 DAY)),
  (3, 'MyBatis-Plus 分页插件实战', '演示分页插件的配置、Page 对象使用以及常见分页失效原因。', 6, 'https://www.w3schools.com/html/mov_bbb.mp4', 'https://picsum.photos/seed/exam-video-3/800/450', 300, 1441792, '平台官方', 2, NULL, 1, 1, 1, DATE_SUB(NOW(), INTERVAL 5 DAY), NULL, 860, 51, 'MyBatis-Plus,分页,MyBatis', DATE_SUB(NOW(), INTERVAL 6 DAY), DATE_SUB(NOW(), INTERVAL 6 DAY)),
  (4, 'MySQL 索引失效的 5 个场景', '通过执行计划分析隐式转换、函数运算、前导模糊等索引失效场景。', 7, 'https://www.w3schools.com/html/mov_bbb.mp4', 'https://picsum.photos/seed/exam-video-4/800/450', 210, 1572864, '平台官方', 2, NULL, 1, 1, 1, DATE_SUB(NOW(), INTERVAL 7 DAY), NULL, 1430, 93, 'MySQL,索引,SQL优化', DATE_SUB(NOW(), INTERVAL 8 DAY), DATE_SUB(NOW(), INTERVAL 8 DAY)),
  (5, 'Vue 3 Composition API 入门', '对比 Options API，演示 setup、ref、reactive 与组合式函数。', 8, 'https://www.w3schools.com/html/mov_bbb.mp4', 'https://picsum.photos/seed/exam-video-5/800/450', 265, 1703936, '平台官方', 2, NULL, 1, 1, 1, DATE_SUB(NOW(), INTERVAL 9 DAY), NULL, 1740, 112, 'Vue3,Composition API,前端', DATE_SUB(NOW(), INTERVAL 10 DAY), DATE_SUB(NOW(), INTERVAL 10 DAY)),
  (6, 'CSS Flex 布局 3 分钟掌握', '用常见页面布局演示 flex 容器的主轴、交叉轴与换行。', 9, 'https://www.w3schools.com/html/mov_bbb.mp4', 'https://picsum.photos/seed/exam-video-6/800/450', 170, 1835008, '王小明', 1, 2, NULL, 1, 1, DATE_SUB(NOW(), INTERVAL 11 DAY), NULL, 640, 35, 'CSS,Flex,布局', DATE_SUB(NOW(), INTERVAL 12 DAY), DATE_SUB(NOW(), INTERVAL 12 DAY)),
  (7, 'Python 列表推导式', '从 for 循环到列表推导式，写出更简洁的数据处理代码。', 10, 'https://www.w3schools.com/html/mov_bbb.mp4', 'https://picsum.photos/seed/exam-video-7/800/450', 155, 1966080, '李雷', 1, 3, NULL, 1, 1, DATE_SUB(NOW(), INTERVAL 13 DAY), NULL, 520, 28, 'Python,语法,数据处理', DATE_SUB(NOW(), INTERVAL 14 DAY), DATE_SUB(NOW(), INTERVAL 14 DAY)),
  (8, '机器学习中的过拟合', '解释过拟合的成因，以及正则化、早停和数据增强等缓解手段。', 11, 'https://www.w3schools.com/html/mov_bbb.mp4', 'https://picsum.photos/seed/exam-video-8/800/450', 285, 2097152, '平台官方', 2, NULL, 1, 1, 1, DATE_SUB(NOW(), INTERVAL 15 DAY), NULL, 980, 61, '机器学习,过拟合,正则化', DATE_SUB(NOW(), INTERVAL 16 DAY), DATE_SUB(NOW(), INTERVAL 16 DAY)),
  (9, 'Redis 缓存穿透与雪崩', '分析缓存穿透、击穿、雪崩的差异，并给出布隆过滤器、空值缓存等方案。', 7, 'https://www.w3schools.com/html/mov_bbb.mp4', 'https://picsum.photos/seed/exam-video-9/800/450', 235, 2228224, '平台官方', 2, NULL, 1, 1, 1, DATE_SUB(NOW(), INTERVAL 17 DAY), NULL, 1210, 78, 'Redis,缓存,高并发', DATE_SUB(NOW(), INTERVAL 18 DAY), DATE_SUB(NOW(), INTERVAL 18 DAY)),
  (10, 'Git 团队协作规范', '介绍分支模型、提交信息规范和 Code Review 流程。', 12, 'https://www.w3schools.com/html/mov_bbb.mp4', 'https://picsum.photos/seed/exam-video-10/800/450', 205, 2359296, '平台官方', 2, NULL, 1, 1, 1, DATE_SUB(NOW(), INTERVAL 19 DAY), NULL, 710, 42, 'Git,协作,规范', DATE_SUB(NOW(), INTERVAL 20 DAY), DATE_SUB(NOW(), INTERVAL 20 DAY)),
  (11, '面试自我介绍模板', '给出 1 分钟和 3 分钟两版自我介绍结构，并演示如何突出项目亮点。', 12, 'https://www.w3schools.com/html/mov_bbb.mp4', 'https://picsum.photos/seed/exam-video-11/800/450', 165, 2490368, '张伟', 1, 2, NULL, 1, 1, DATE_SUB(NOW(), INTERVAL 21 DAY), NULL, 880, 57, '面试,自我介绍,求职', DATE_SUB(NOW(), INTERVAL 22 DAY), DATE_SUB(NOW(), INTERVAL 22 DAY)),
  (12, '技术面试反问环节怎么问', '从团队、业务、成长三个角度准备反问，避免踩坑。', 12, 'https://www.w3schools.com/html/mov_bbb.mp4', 'https://picsum.photos/seed/exam-video-12/800/450', 190, 2621440, '李娜', 1, 3, NULL, 1, 1, DATE_SUB(NOW(), INTERVAL 23 DAY), NULL, 560, 33, '面试,反问,求职', DATE_SUB(NOW(), INTERVAL 24 DAY), DATE_SUB(NOW(), INTERVAL 24 DAY)),
  (13, 'Spring 事务传播行为详解', '结合代码演示 REQUIRED、REQUIRES_NEW、NESTED 的差异。', 6, 'https://www.w3schools.com/html/mov_bbb.mp4', 'https://picsum.photos/seed/exam-video-13/800/450', 320, 2752512, '陈晨', 1, 17, NULL, 0, NULL, NULL, NULL, 0, 0, 'Spring,事务,传播行为', DATE_SUB(NOW(), INTERVAL 1 DAY), DATE_SUB(NOW(), INTERVAL 1 DAY)),
  (14, '快速上手 TypeScript（审核未通过）', '该视频因音画质量不达标被拒绝，用于演示审核拒绝状态。', 8, 'https://www.w3schools.com/html/mov_bbb.mp4', 'https://picsum.photos/seed/exam-video-14/800/450', 260, 2883584, '刘洋', 1, 5, NULL, 2, 1, DATE_SUB(NOW(), INTERVAL 2 DAY), '音画质量不达标，建议重新录制后再投稿。', 0, 0, 'TypeScript,前端', DATE_SUB(NOW(), INTERVAL 3 DAY), DATE_SUB(NOW(), INTERVAL 3 DAY)),
  (15, '旧版 Java 多线程教程（已下架）', '内容较旧，已被管理员下架，用于演示下架状态。', 5, 'https://www.w3schools.com/html/mov_bbb.mp4', 'https://picsum.photos/seed/exam-video-15/800/450', 400, 3014656, '平台官方', 2, NULL, 1, 3, 1, DATE_SUB(NOW(), INTERVAL 29 DAY), '内容版本过旧，已下架。', 320, 12, 'Java,多线程,旧版', DATE_SUB(NOW(), INTERVAL 30 DAY), DATE_SUB(NOW(), INTERVAL 30 DAY));

-- ============================================================================
-- 15 视频点赞（用于详情页 isLiked / 点赞数演示）
-- ============================================================================
INSERT INTO `video_likes` (`video_id`, `user_ip`, `user_agent`, `created_at`) VALUES
  (1, '192.168.1.11', 'Mozilla/5.0 (Test Data)', DATE_SUB(NOW(), INTERVAL 2 DAY)),
  (1, '192.168.1.12', 'Mozilla/5.0 (Test Data)', DATE_SUB(NOW(), INTERVAL 3 DAY)),
  (1, '192.168.1.13', 'Mozilla/5.0 (Test Data)', DATE_SUB(NOW(), INTERVAL 4 DAY)),
  (2, '192.168.1.11', 'Mozilla/5.0 (Test Data)', DATE_SUB(NOW(), INTERVAL 2 DAY)),
  (2, '192.168.1.12', 'Mozilla/5.0 (Test Data)', DATE_SUB(NOW(), INTERVAL 3 DAY)),
  (2, '192.168.1.13', 'Mozilla/5.0 (Test Data)', DATE_SUB(NOW(), INTERVAL 4 DAY)),
  (4, '192.168.1.11', 'Mozilla/5.0 (Test Data)', DATE_SUB(NOW(), INTERVAL 2 DAY)),
  (4, '192.168.1.12', 'Mozilla/5.0 (Test Data)', DATE_SUB(NOW(), INTERVAL 3 DAY)),
  (4, '192.168.1.13', 'Mozilla/5.0 (Test Data)', DATE_SUB(NOW(), INTERVAL 4 DAY)),
  (5, '192.168.1.11', 'Mozilla/5.0 (Test Data)', DATE_SUB(NOW(), INTERVAL 2 DAY)),
  (5, '192.168.1.12', 'Mozilla/5.0 (Test Data)', DATE_SUB(NOW(), INTERVAL 3 DAY)),
  (5, '192.168.1.13', 'Mozilla/5.0 (Test Data)', DATE_SUB(NOW(), INTERVAL 4 DAY)),
  (9, '192.168.1.11', 'Mozilla/5.0 (Test Data)', DATE_SUB(NOW(), INTERVAL 2 DAY)),
  (9, '192.168.1.12', 'Mozilla/5.0 (Test Data)', DATE_SUB(NOW(), INTERVAL 3 DAY)),
  (9, '192.168.1.13', 'Mozilla/5.0 (Test Data)', DATE_SUB(NOW(), INTERVAL 4 DAY)),
  (11, '192.168.1.11', 'Mozilla/5.0 (Test Data)', DATE_SUB(NOW(), INTERVAL 2 DAY)),
  (11, '192.168.1.12', 'Mozilla/5.0 (Test Data)', DATE_SUB(NOW(), INTERVAL 3 DAY)),
  (11, '192.168.1.13', 'Mozilla/5.0 (Test Data)', DATE_SUB(NOW(), INTERVAL 4 DAY));

-- ============================================================================
-- 16 视频播放（用于后台观看统计）
-- ============================================================================
INSERT INTO `video_views` (`video_id`, `user_ip`, `user_agent`, `view_duration`, `created_at`) VALUES
  (1, '192.168.1.21', 'Mozilla/5.0 (Test Data)', 67, DATE_SUB(NOW(), INTERVAL 4 HOUR)),
  (1, '192.168.1.22', 'Mozilla/5.0 (Test Data)', 127, DATE_SUB(NOW(), INTERVAL 5 HOUR)),
  (1, '192.168.1.23', 'Mozilla/5.0 (Test Data)', 187, DATE_SUB(NOW(), INTERVAL 6 HOUR)),
  (2, '192.168.1.21', 'Mozilla/5.0 (Test Data)', 74, DATE_SUB(NOW(), INTERVAL 7 HOUR)),
  (2, '192.168.1.22', 'Mozilla/5.0 (Test Data)', 134, DATE_SUB(NOW(), INTERVAL 8 HOUR)),
  (2, '192.168.1.23', 'Mozilla/5.0 (Test Data)', 194, DATE_SUB(NOW(), INTERVAL 9 HOUR)),
  (3, '192.168.1.21', 'Mozilla/5.0 (Test Data)', 81, DATE_SUB(NOW(), INTERVAL 10 HOUR)),
  (3, '192.168.1.22', 'Mozilla/5.0 (Test Data)', 141, DATE_SUB(NOW(), INTERVAL 11 HOUR)),
  (3, '192.168.1.23', 'Mozilla/5.0 (Test Data)', 201, DATE_SUB(NOW(), INTERVAL 12 HOUR)),
  (4, '192.168.1.21', 'Mozilla/5.0 (Test Data)', 88, DATE_SUB(NOW(), INTERVAL 13 HOUR)),
  (4, '192.168.1.22', 'Mozilla/5.0 (Test Data)', 148, DATE_SUB(NOW(), INTERVAL 14 HOUR)),
  (4, '192.168.1.23', 'Mozilla/5.0 (Test Data)', 208, DATE_SUB(NOW(), INTERVAL 15 HOUR)),
  (5, '192.168.1.21', 'Mozilla/5.0 (Test Data)', 95, DATE_SUB(NOW(), INTERVAL 16 HOUR)),
  (5, '192.168.1.22', 'Mozilla/5.0 (Test Data)', 155, DATE_SUB(NOW(), INTERVAL 17 HOUR)),
  (5, '192.168.1.23', 'Mozilla/5.0 (Test Data)', 215, DATE_SUB(NOW(), INTERVAL 18 HOUR)),
  (6, '192.168.1.21', 'Mozilla/5.0 (Test Data)', 102, DATE_SUB(NOW(), INTERVAL 19 HOUR)),
  (6, '192.168.1.22', 'Mozilla/5.0 (Test Data)', 162, DATE_SUB(NOW(), INTERVAL 20 HOUR)),
  (6, '192.168.1.23', 'Mozilla/5.0 (Test Data)', 222, DATE_SUB(NOW(), INTERVAL 21 HOUR)),
  (7, '192.168.1.21', 'Mozilla/5.0 (Test Data)', 109, DATE_SUB(NOW(), INTERVAL 22 HOUR)),
  (7, '192.168.1.22', 'Mozilla/5.0 (Test Data)', 169, DATE_SUB(NOW(), INTERVAL 23 HOUR)),
  (7, '192.168.1.23', 'Mozilla/5.0 (Test Data)', 229, DATE_SUB(NOW(), INTERVAL 24 HOUR)),
  (8, '192.168.1.21', 'Mozilla/5.0 (Test Data)', 116, DATE_SUB(NOW(), INTERVAL 25 HOUR)),
  (8, '192.168.1.22', 'Mozilla/5.0 (Test Data)', 176, DATE_SUB(NOW(), INTERVAL 26 HOUR)),
  (8, '192.168.1.23', 'Mozilla/5.0 (Test Data)', 236, DATE_SUB(NOW(), INTERVAL 27 HOUR)),
  (9, '192.168.1.21', 'Mozilla/5.0 (Test Data)', 123, DATE_SUB(NOW(), INTERVAL 28 HOUR)),
  (9, '192.168.1.22', 'Mozilla/5.0 (Test Data)', 183, DATE_SUB(NOW(), INTERVAL 29 HOUR)),
  (9, '192.168.1.23', 'Mozilla/5.0 (Test Data)', 243, DATE_SUB(NOW(), INTERVAL 30 HOUR));

-- ============================================================================
-- 17 真题分类（question_categories 表；后端 Mapper 已就绪，暂无 Controller）
-- ============================================================================
INSERT INTO `question_categories` (`id`, `name`, `parent_id`, `level`, `sort_order`, `description`, `status`, `created_time`, `updated_time`) VALUES
  (1, 'Java', 0, 1, 1, 'Java 后端面试真题', 1, DATE_SUB(NOW(), INTERVAL 30 DAY), DATE_SUB(NOW(), INTERVAL 30 DAY)),
  (2, '前端', 0, 1, 2, '前端开发面试真题', 1, DATE_SUB(NOW(), INTERVAL 30 DAY), DATE_SUB(NOW(), INTERVAL 30 DAY)),
  (3, '数据库', 0, 1, 3, '数据库与 SQL 面试真题', 1, DATE_SUB(NOW(), INTERVAL 30 DAY), DATE_SUB(NOW(), INTERVAL 30 DAY)),
  (4, '算法', 0, 1, 4, '数据结构与算法面试真题', 1, DATE_SUB(NOW(), INTERVAL 30 DAY), DATE_SUB(NOW(), INTERVAL 30 DAY)),
  (5, 'Java 基础', 1, 2, 1, '集合、并发、JVM', 1, DATE_SUB(NOW(), INTERVAL 30 DAY), DATE_SUB(NOW(), INTERVAL 30 DAY)),
  (6, 'Spring', 1, 2, 2, 'Spring 框架与微服务', 1, DATE_SUB(NOW(), INTERVAL 30 DAY), DATE_SUB(NOW(), INTERVAL 30 DAY)),
  (7, 'Vue', 2, 2, 1, 'Vue 原理与工程化', 1, DATE_SUB(NOW(), INTERVAL 30 DAY), DATE_SUB(NOW(), INTERVAL 30 DAY)),
  (8, 'React', 2, 2, 2, 'React 原理与生态', 1, DATE_SUB(NOW(), INTERVAL 30 DAY), DATE_SUB(NOW(), INTERVAL 30 DAY)),
  (9, 'MySQL', 3, 2, 1, '索引、事务与优化', 1, DATE_SUB(NOW(), INTERVAL 30 DAY), DATE_SUB(NOW(), INTERVAL 30 DAY)),
  (10, 'Redis', 3, 2, 2, '缓存与高可用', 1, DATE_SUB(NOW(), INTERVAL 30 DAY), DATE_SUB(NOW(), INTERVAL 30 DAY)),
  (11, '动态规划', 4, 2, 1, 'DP 经典题型', 1, DATE_SUB(NOW(), INTERVAL 30 DAY), DATE_SUB(NOW(), INTERVAL 30 DAY)),
  (12, '贪心与二分', 4, 2, 2, '贪心策略与二分查找', 1, DATE_SUB(NOW(), INTERVAL 30 DAY), DATE_SUB(NOW(), INTERVAL 30 DAY));

SET FOREIGN_KEY_CHECKS = 1;

-- ============================================================================
-- 导入结果自检（可选，取消注释后执行）
-- ============================================================================
-- SELECT '用户' AS 模块, COUNT(*) AS 行数 FROM users
-- UNION ALL SELECT '分类', COUNT(*) FROM categories
-- UNION ALL SELECT '题目', COUNT(*) FROM questions
-- UNION ALL SELECT '选项', COUNT(*) FROM question_choices
-- UNION ALL SELECT '答案', COUNT(*) FROM question_answers
-- UNION ALL SELECT '试卷', COUNT(*) FROM paper
-- UNION ALL SELECT '试卷题目', COUNT(*) FROM paper_question
-- UNION ALL SELECT '考试记录', COUNT(*) FROM exam_records
-- UNION ALL SELECT '答题明细', COUNT(*) FROM answer_record
-- UNION ALL SELECT '轮播图', COUNT(*) FROM banners
-- UNION ALL SELECT '公告', COUNT(*) FROM notices
-- UNION ALL SELECT '视频分类', COUNT(*) FROM video_categories
-- UNION ALL SELECT '视频', COUNT(*) FROM videos;
--
-- 排行榜（应与 ExamRanking.vue 展示一致）：
-- SELECT er.student_name, er.score, p.name AS paper_name, p.total_score
-- FROM exam_records er JOIN paper p ON er.exam_id = p.id
-- WHERE er.status = '已批阅' ORDER BY er.score DESC LIMIT 10;
--
-- 今日考试次数（首页统计）：
-- SELECT COUNT(*) FROM exam_records WHERE DATE(create_time) = CURDATE();
-- ============================================================================
