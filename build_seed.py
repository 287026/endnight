# -*- coding: utf-8 -*-
"""生成在线考试系统各模块测试数据 SQL。"""
import io
import os
from decimal import Decimal

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "exam_system_test_data.sql")


class Raw:
    def __init__(self, v):
        self.v = v


def R(v):
    return Raw(v)


def q(v):
    if v is None:
        return "NULL"
    if isinstance(v, Raw):
        return v.v
    if isinstance(v, bool):
        return "1" if v else "0"
    if isinstance(v, (int, float, Decimal)):
        return str(v)
    s = str(v).replace("\\", "\\\\").replace("'", "''")
    s = s.replace("\r", "").replace("\n", "\\n")
    return "'" + s + "'"


def insert(table, columns, rows, comment=None, chunk=100):
    out = []
    if comment:
        out.append("-- " + comment)
    for i in range(0, len(rows), chunk):
        part = rows[i:i + chunk]
        head = "INSERT INTO `%s` (%s) VALUES\n" % (
            table, ", ".join("`%s`" % c for c in columns))
        body = ",\n".join("  (" + ", ".join(q(v) for v in row) + ")" for row in part)
        out.append(head + body + ";")
    return "\n".join(out)


# ----------------------------------------------------------------------------
# 用户
# ----------------------------------------------------------------------------
USERS = [
    (1, "admin", "admin123", "管理员", "admin", "ACTIVE"),
    (2, "student", "123456", "张伟", "user", "ACTIVE"),
    (3, "lina", "123456", "李娜", "user", "ACTIVE"),
    (4, "wangqiang", "123456", "王强", "user", "ACTIVE"),
    (5, "liuyang", "123456", "刘洋", "user", "ACTIVE"),
    (6, "chenjing", "123456", "陈静", "user", "ACTIVE"),
    (7, "zhaomin", "123456", "赵敏", "user", "ACTIVE"),
    (8, "sunlei", "123456", "孙磊", "user", "ACTIVE"),
    (9, "zhoujie", "123456", "周杰", "user", "ACTIVE"),
    (10, "wuqian", "123456", "吴倩", "user", "ACTIVE"),
    (11, "zhengshuang", "123456", "郑爽", "user", "ACTIVE"),
    (12, "yangfan", "123456", "杨帆", "user", "ACTIVE"),
    (13, "huangli", "123456", "黄丽", "user", "ACTIVE"),
    (14, "xutao", "123456", "徐涛", "user", "ACTIVE"),
    (15, "liming", "123456", "李明", "user", "ACTIVE"),
    (16, "wangfang", "123456", "王芳", "user", "ACTIVE"),
    (17, "chenchen", "123456", "陈晨", "user", "ACTIVE"),
    (18, "zhoumin", "123456", "周敏", "user", "ACTIVE"),
    (19, "wuhao", "123456", "吴昊", "user", "ACTIVE"),
    (20, "hexue", "123456", "何雪", "user", "ACTIVE"),
    (21, "disabled", "123456", "禁用账号", "user", "DISABLED"),
]

# ----------------------------------------------------------------------------
# 题目分类（一级名称必须保持 选择题/判断题/简答题，前端据此映射题型）
# ----------------------------------------------------------------------------
CATEGORIES = [
    (1, "选择题", 0, 1),
    (2, "判断题", 0, 2),
    (3, "简答题", 0, 3),
    (4, "Java基础", 1, 1),
    (5, "Java Web", 1, 2),
    (6, "Spring全家桶", 1, 3),
    (7, "数据库", 1, 4),
    (8, "前端开发", 1, 5),
    (9, "计算机网络", 1, 6),
    (10, "操作系统", 1, 7),
    (11, "设计模式", 1, 8),
    (12, "编程规范", 2, 1),
    (13, "最佳实践", 2, 2),
    (14, "架构设计", 2, 3),
    (15, "性能优化", 2, 4),
    (16, "项目架构", 3, 1),
    (17, "技术方案", 3, 2),
    (18, "故障排查", 3, 3),
    (19, "系统设计", 3, 4),
]


def choice(cid, cat, diff, title, options, correct, analysis, multi=False, score=5):
    assert len(options) == 4
    if multi:
        assert len(correct) >= 2
    else:
        assert len(correct) == 1
    letters = "ABCD"
    answer = ",".join(letters[i] for i in sorted(correct))
    return dict(id=cid, cat=cat, diff=diff, type="CHOICE", multi=1 if multi else 0,
                title=title, options=options, correct=set(correct),
                answer=answer, keywords=None, analysis=analysis, score=score)


def judge(cid, cat, diff, title, val, analysis, score=5):
    return dict(id=cid, cat=cat, diff=diff, type="JUDGE", multi=0, title=title,
                options=None, correct=None,
                answer="TRUE" if val else "FALSE", keywords=None,
                analysis=analysis, score=score)


def textq(cid, cat, diff, title, answer, keywords, analysis, score=10):
    return dict(id=cid, cat=cat, diff=diff, type="TEXT", multi=0, title=title,
                options=None, correct=None, answer=answer,
                keywords=keywords, analysis=analysis, score=score)


QUESTIONS = [
    # ---- 选择题 / Java基础 ----
    choice(1, 4, "EASY", "以下哪个不是 Java 的基本数据类型？",
           ["int", "boolean", "String", "double"], [2],
           "Java 有 8 种基本数据类型：byte、short、int、long、float、double、char、boolean。String 是引用类型。"),
    choice(2, 4, "MEDIUM", "下列关于 String 的说法，正确的是？",
           ["String 是可变对象", "String 对象创建后内容不可变", "String 必须使用 new 关键字创建", "String 是 Java 的基本数据类型"], [1],
           "String 是不可变类，任何修改都会产生新对象；字面量方式创建时对象存放在字符串常量池。"),
    choice(3, 4, "EASY", "Java 中用于实现接口的关键字是？",
           ["extends", "implements", "abstract", "interface"], [1],
           "类实现接口使用 implements，接口继承接口才使用 extends。"),
    choice(4, 4, "MEDIUM", "以下哪些属于 Java 集合框架中的接口或实现类？（多选）",
           ["ArrayList", "HashMap", "HashSet", "StringBuilder"], [0, 1, 2],
           "ArrayList、HashMap、HashSet 都属于集合框架；StringBuilder 是字符串构建工具，不属于集合。", multi=True, score=10),
    # ---- 选择题 / Java Web ----
    choice(5, 5, "EASY", "Servlet 生命周期中，负责处理客户端请求的方法是？",
           ["init()", "service()", "destroy()", "finalize()"], [1],
           "Servlet 生命周期为 init → service（内部按请求方法分发到 doGet/doPost）→ destroy。"),
    choice(6, 5, "MEDIUM", "以下哪些属于常见的会话跟踪技术？（多选）",
           ["Cookie", "Session", "URL 重写", "TCP 三次握手"], [0, 1, 2],
           "Cookie、Session、URL 重写都可以在多次请求间保持会话状态；TCP 三次握手属于传输层建连机制。", multi=True, score=10),
    choice(7, 5, "MEDIUM", "HTTP 状态码 404 表示？",
           ["服务器内部错误", "请求的资源不存在", "请求成功", "永久重定向"], [1],
           "404 Not Found 表示服务器找不到请求的资源；500 才是服务器内部错误。"),
    # ---- 选择题 / Spring ----
    choice(8, 6, "EASY", "Spring Boot 的核心注解是？",
           ["@SpringBootApplication", "@Configuration", "@EnableAutoConfiguration", "@ComponentScan"], [0],
           "@SpringBootApplication 是组合注解，包含 @SpringBootConfiguration、@EnableAutoConfiguration 和 @ComponentScan。"),
    choice(9, 6, "MEDIUM", "Spring IoC 容器的主要作用是？",
           ["管理对象的创建与依赖注入", "负责生成数据库表", "编译 Java 源码", "实现 HTTP 协议"], [0],
           "IoC 容器负责 Bean 的实例化、依赖注入和生命周期管理，从而降低组件之间的耦合。"),
    choice(10, 6, "MEDIUM", "@Autowired 注解默认按照什么方式注入依赖？",
           ["按名称", "按类型", "按顺序", "按注解值"], [1],
           "@Autowired 默认按类型注入；当同类型存在多个 Bean 时，可配合 @Qualifier 按名称指定。"),
    choice(11, 6, "HARD", "以下哪些属于 Spring AOP 的核心概念？（多选）",
           ["切面（Aspect）", "连接点（JoinPoint）", "切入点（Pointcut）", "事务隔离级别"], [0, 1, 2],
           "AOP 的核心概念包括切面、连接点、切入点、通知、目标对象等；事务隔离级别属于数据库事务范畴。", multi=True, score=10),
    choice(44, 6, "MEDIUM", "以下哪些属于 Spring Boot 官方提供的 Starter？（多选）",
           ["spring-boot-starter-web", "spring-boot-starter-data-jpa", "spring-boot-starter-test", "spring-boot-starter-html"], [0, 1, 2],
           "Web、Data JPA、Test 都是官方 Starter；不存在 spring-boot-starter-html。", multi=True, score=10),
    choice(45, 6, "HARD", "以下哪些属于 Spring 的事务传播行为？（多选）",
           ["REQUIRED", "REQUIRES_NEW", "NESTED", "SERIALIZABLE"], [0, 1, 2],
           "REQUIRED、REQUIRES_NEW、NESTED 都是传播行为；SERIALIZABLE 是隔离级别。", multi=True, score=10),
    # ---- 选择题 / 数据库 ----
    choice(12, 7, "EASY", "SQL 中用于查询数据的关键字是？",
           ["SELECT", "UPDATE", "DELETE", "INSERT"], [0],
           "SELECT 用于查询，UPDATE 修改，DELETE 删除，INSERT 插入。"),
    choice(13, 7, "MEDIUM", "数据库事务的 ACID 特性包括哪些？（多选）",
           ["原子性", "一致性", "隔离性", "持久性"], [0, 1, 2, 3],
           "ACID 分别指 Atomicity、Consistency、Isolation、Durability，四者缺一不可。", multi=True, score=10),
    choice(14, 7, "MEDIUM", "下列哪种索引通常由数据库自动创建？",
           ["主键索引", "全文索引", "空间索引", "哈希索引"], [0],
           "定义主键时数据库会自动创建主键索引，保证唯一性并加速查询。"),
    choice(46, 7, "MEDIUM", "为已有表添加普通索引，正确的 SQL 是？",
           ["CREATE INDEX idx_name ON t(col)", "ADD INDEX idx_name ON t(col)", "ALTER TABLE t ADD COLUMN INDEX idx_name", "UPDATE INDEX idx_name ON t(col)"], [0],
           "CREATE INDEX 用于创建索引；也可以使用 ALTER TABLE t ADD INDEX idx_name(col)。"),
    choice(47, 7, "HARD", "事务隔离级别中，隔离性最高的是？",
           ["READ UNCOMMITTED", "READ COMMITTED", "REPEATABLE READ", "SERIALIZABLE"], [3],
           "SERIALIZABLE 串行化隔离级别最高，可避免脏读、不可重复读和幻读，但并发性能最低。"),
    choice(48, 7, "MEDIUM", "以下哪些属于 SQL 聚合函数？（多选）",
           ["COUNT", "SUM", "AVG", "WHERE"], [0, 1, 2],
           "COUNT、SUM、AVG 都是聚合函数；WHERE 是过滤子句，不是函数。", multi=True, score=10),
    # ---- 选择题 / 前端 ----
    choice(15, 8, "EASY", "CSS 盒模型由哪几部分组成？",
           ["内容、内边距、边框、外边距", "标签、属性、样式、脚本", "头部、主体、底部、侧边栏", "行、列、单元格、表头"], [0],
           "标准盒模型由 content、padding、border、margin 四层组成。"),
    choice(16, 8, "MEDIUM", "Vue 3 中用于创建响应式对象引用的 API 是？",
           ["ref", "computed", "watch", "nextTick"], [0],
           "ref 用于创建基本类型或对象的响应式引用，通过 .value 访问；reactive 用于创建响应式对象。"),
    choice(17, 8, "EASY", "以下哪些是 JavaScript 的基本数据类型？（多选）",
           ["number", "string", "boolean", "array"], [0, 1, 2],
           "number、string、boolean 属于基本类型；array 属于引用类型（对象）。", multi=True, score=10),
    choice(49, 8, "EASY", "以下哪个不是合法的 CSS 选择器？",
           ["#id", ".class", "*", "@media"], [3],
           "@media 是媒体查询规则，不是选择器；#id、.class、* 都是合法选择器。"),
    choice(50, 8, "MEDIUM", "Vue 中用于监听数据变化并执行副作用的是？",
           ["watch", "ref", "v-if", "slot"], [0],
           "watch 用于监听响应式数据的变化并执行回调；ref 创建响应式引用，v-if 控制渲染，slot 用于内容分发。"),
    choice(51, 8, "MEDIUM", "HTTP 请求中，GET 与 POST 的主要区别是？",
           ["GET 参数在 URL 中，POST 参数通常在请求体中", "GET 不能携带参数", "POST 只能传输文件", "GET 请求不需要服务器响应"], [0],
           "GET 参数拼接在 URL 上，长度受限且会被日志记录；POST 参数放在请求体中，更适合传输大量或敏感数据。"),
    # ---- 选择题 / 网络 ----
    choice(18, 9, "EASY", "HTTPS 默认使用的端口号是？",
           ["21", "80", "443", "3306"], [2],
           "HTTP 默认 80，HTTPS 默认 443，FTP 默认 21，MySQL 默认 3306。"),
    choice(19, 9, "MEDIUM", "TCP 三次握手涉及以下哪些标志位？（多选）",
           ["SYN", "ACK", "FIN", "RST"], [0, 1],
           "三次握手使用 SYN 和 ACK：SYN → SYN+ACK → ACK；FIN 用于四次挥手。", multi=True, score=10),
    choice(20, 9, "HARD", "OSI 参考模型中，负责端到端可靠传输的是？",
           ["物理层", "数据链路层", "传输层", "应用层"], [2],
           "传输层（TCP/UDP）负责端到端的数据传输，TCP 提供可靠传输。"),
    choice(53, 9, "EASY", "DNS 的主要作用是？",
           ["将域名解析为 IP 地址", "分配动态 IP 地址", "加密网络流量", "压缩传输数据"], [0],
           "DNS 负责域名到 IP 地址的解析，是访问网站的第一跳。"),
    # ---- 选择题 / 操作系统 ----
    choice(21, 10, "MEDIUM", "进程和线程的主要区别是？",
           ["进程是资源分配的基本单位，线程是调度的基本单位", "线程一定比进程安全", "进程不能并发执行", "线程之间不共享内存"], [0],
           "进程拥有独立地址空间，是资源分配单位；线程共享进程资源，是 CPU 调度的基本单位。"),
    choice(22, 10, "HARD", "产生死锁的必要条件包括？（多选）",
           ["互斥", "请求并保持", "不可剥夺", "循环等待"], [0, 1, 2, 3],
           "死锁的四个必要条件：互斥、请求并保持、不可剥夺、循环等待，破坏任一条件即可预防死锁。", multi=True, score=10),
    choice(54, 10, "MEDIUM", "操作系统中，虚拟内存的主要作用是？",
           ["扩大可用的地址空间", "提高 CPU 主频", "增加磁盘容量", "替代物理内存"], [0],
           "虚拟内存把不常用的页换出到磁盘，使进程可以使用超过物理内存的地址空间。"),
    choice(55, 10, "HARD", "以下哪种调度算法可能导致饥饿？",
           ["先来先服务", "优先级调度", "时间片轮转", "多级反馈队列"], [1],
           "优先级调度中低优先级进程可能长期得不到 CPU；老化技术可以缓解饥饿。"),
    # ---- 选择题 / 设计模式 ----
    choice(23, 11, "MEDIUM", "单例模式的主要目的是？",
           ["保证一个类只有一个实例", "提高程序运行速度", "减少代码行数", "实现多态"], [0],
           "单例模式保证全局唯一实例并提供统一访问点，常用于配置、连接池等场景。"),
    choice(24, 11, "MEDIUM", "观察者模式中，主题对象状态变化时会？",
           ["通知所有观察者", "销毁所有观察者", "阻塞等待观察者", "修改观察者接口"], [0],
           "观察者模式建立一对多依赖，主题状态变化时自动通知所有观察者更新。"),
    # ---- 判断题 ----
    judge(25, 12, "MEDIUM", "Java 接口中未声明访问修饰符的方法默认是 public abstract 的。", True,
          "接口方法默认 public abstract；Java 8 之后还允许 default 和 static 方法。"),
    judge(26, 12, "EASY", "Java 类名应遵循首字母小写的命名规范。", False,
          "类名应使用大驼峰命名，首字母大写；变量和方法名才使用小驼峰。"),
    judge(27, 12, "EASY", "代码中重复出现的固定值应提取为常量。", True,
          "魔法值可读性差且难以维护，应提取为有意义的常量。"),
    judge(28, 13, "MEDIUM", "捕获异常后应当至少记录日志，避免异常被静默吞掉。", True,
          "静默捕获异常会掩盖问题，至少应记录日志或向上抛出。"),
    judge(29, 13, "EASY", "在 Java 中可以使用 == 判断两个字符串的内容是否相同。", False,
          "== 比较的是引用地址，比较字符串内容应使用 equals 方法。"),
    judge(30, 13, "MEDIUM", "使用 for-each 遍历集合时，可以在循环体中安全地删除元素。", False,
          "for-each 底层使用迭代器，直接删除会触发 ConcurrentModificationException，应使用 Iterator.remove。"),
    judge(31, 14, "MEDIUM", "微服务架构一定优于单体架构。", False,
          "架构选型取决于团队规模、业务复杂度和运维能力，微服务会带来分布式事务、链路追踪等额外成本。"),
    judge(32, 14, "EASY", "高内聚、低耦合是软件架构设计的重要目标。", True,
          "高内聚指模块内部职责集中，低耦合指模块之间依赖尽量少，二者是架构设计的基本目标。"),
    judge(33, 15, "MEDIUM", "数据库索引越多，查询性能一定越好。", False,
          "索引会占用空间并降低写入性能，应根据查询模式合理创建。"),
    judge(34, 15, "EASY", "分页查询可以减少单次返回的数据量，降低传输和渲染压力。", True,
          "分页只返回当前页数据，可显著降低网络传输和前端渲染开销。"),
    judge(35, 15, "MEDIUM", "引入缓存后就可以完全解决数据库的性能问题。", False,
          "缓存只能缓解读压力，还须处理一致性、穿透、雪崩等问题，写性能和复杂查询仍需优化。"),
    # ---- 简答题 ----
    textq(36, 16, "MEDIUM", "简述 Spring IoC 的概念和作用。",
          "IoC（控制反转）把对象的创建和依赖关系的维护交给 Spring 容器，开发者通过配置或注解声明依赖，由容器完成注入。作用是降低组件之间的耦合度，提高可测试性和可维护性，并统一管理对象生命周期。",
          "IoC,控制反转,容器,依赖注入,解耦",
          "答出控制反转、容器管理、依赖注入、解耦即可。"),
    textq(37, 16, "MEDIUM", "简述前后端分离架构的优缺点。",
          "优点：前后端可以并行开发，职责边界清晰；前端可独立部署、独立扩展；接口可被多端复用。缺点：首屏渲染和 SEO 需要额外处理；联调依赖接口契约；鉴权、跨域、部署链路更复杂。",
          "并行开发,职责清晰,独立部署,多端复用,接口契约,SEO",
          "需分别答出优点与缺点。"),
    textq(38, 17, "HARD", "如何设计一个高并发秒杀系统？请从限流、库存、异步等角度说明。",
          "入口层做限流和防刷（验证码、令牌桶）；活动前把库存预热到 Redis，用 Lua 脚本原子扣减，防止超卖；扣减成功后写入消息队列异步创建订单，数据库做最终扣减；通过幂等号防重复下单；对非核心链路降级，并做好熔断和监控。",
          "限流,防刷,Redis,原子扣减,消息队列,异步,幂等,防超卖",
          "覆盖限流、缓存预扣库存、异步下单、幂等与降级即可。"),
    textq(39, 17, "MEDIUM", "简述 JWT 的认证流程。",
          "用户登录成功后，服务端用密钥签发 JWT（Header.Payload.Signature）并返回客户端；客户端保存后在后续请求的 Authorization 头中携带；服务端验签并校验过期时间，通过后放行；令牌过期可使用刷新令牌重新获取。",
          "登录,签发,签名,Authorization,验签,过期,刷新令牌",
          "需说明签发、携带、验签三个核心步骤。"),
    textq(40, 18, "HARD", "线上接口响应突然变慢，你会如何排查？",
          "先看监控和日志确认影响范围与时间点，再沿链路追踪定位耗时环节；检查慢 SQL、索引缺失和锁等待；查看 CPU、内存、GC 与线程池；排查下游依赖、连接池和网络；确认是否有流量突增或发布变更，必要时回滚、限流或扩容。",
          "监控,日志,链路追踪,慢SQL,索引,GC,线程池,连接池,回滚",
          "体现从监控到链路、数据库、资源、下游的排查顺序。"),
    textq(41, 18, "MEDIUM", "数据库连接池耗尽时，如何定位和解决？",
          "查看连接池 active/idle/wait 指标和等待队列；排查慢查询、长事务和未关闭的连接（连接泄漏）；确认最大连接数是否小于业务并发，以及数据库端连接上限；解决方式包括修复泄漏、缩短事务、优化慢 SQL、合理调大池容量和超时时间，并增加监控告警。",
          "连接池,active,idle,等待,慢查询,长事务,连接泄漏,最大连接数",
          "需同时给出定位手段和解决办法。"),
    textq(42, 19, "HARD", "设计一个短链接系统，说明核心表结构与关键流程。",
          "核心表 short_link(id, short_code, original_url, user_id, create_time, expire_time, status)；发号器或哈希生成短码并保证唯一；写入时先查缓存再落库；访问时按短码查 Redis，未命中回源数据库并回填；返回 302 跳转并异步记录访问统计；对恶意刷量做限流。",
          "短码,发号器,哈希,唯一,Redis,302,统计,限流",
          "需给出表结构、短码生成、跳转与缓存流程。"),
    textq(43, 19, "HARD", "如何保证缓存与数据库的数据一致性？",
          "常用 Cache Aside：读时先查缓存，未命中查库并回填；写时先更新数据库再删除缓存。为降低并发脏数据，可使用延迟双删、订阅 binlog 异步刷新、设置合理过期时间，并通过重试和补偿达到最终一致；强一致场景应避免缓存或加分布式锁。",
          "CacheAside,更新数据库,删除缓存,延迟双删,binlog,过期时间,最终一致",
          "答出 Cache Aside、删除缓存时机和最终一致方案。"),
]

QBYID = {x["id"]: x for x in QUESTIONS}
assert len(QBYID) == len(QUESTIONS)

# 题型与一级分类一致性
for x in QUESTIONS:
    parent = 1 if x["type"] == "CHOICE" else 2 if x["type"] == "JUDGE" else 3
    cat = [c for c in CATEGORIES if c[0] == x["cat"]][0]
    assert cat[2] == parent, (x["id"], x["type"], cat)

# ----------------------------------------------------------------------------
# 试卷
# ----------------------------------------------------------------------------
PAPERS = [
    dict(id=1, name="Java 基础知识测试", desc="覆盖 Java 基础语法、集合、Web 基础与 Spring 入门，适合作为入门测评。",
         duration=60, status="PUBLISHED", day=30,
         items=[(1, 5), (2, 5), (3, 5), (8, 5), (4, 10), (13, 10), (25, 5), (26, 5), (36, 25), (37, 25)]),
    dict(id=2, name="Spring Boot 框架开发测试", desc="考察 Spring IoC/AOP、Spring Boot 自动配置、事务与 Web 开发能力。",
         duration=90, status="PUBLISHED", day=24,
         items=[(5, 5), (7, 5), (8, 5), (9, 5), (10, 5), (11, 10), (44, 10), (28, 5), (36, 25), (39, 25)]),
    dict(id=3, name="数据库与 SQL 专项测试", desc="覆盖 SQL 语法、索引、事务 ACID、隔离级别与连接池排查。",
         duration=45, status="PUBLISHED", day=18,
         items=[(12, 5), (14, 5), (46, 5), (47, 5), (13, 10), (48, 10), (33, 5), (34, 5), (41, 25), (43, 25)]),
    dict(id=4, name="前端开发基础测试", desc="Vue 3、CSS 盒模型、JavaScript 基础与前后端协作，草稿状态用于演示编辑。",
         duration=60, status="DRAFT", day=12,
         items=[(15, 5), (16, 5), (49, 5), (50, 5), (51, 5), (29, 5), (30, 5), (34, 5), (37, 30), (43, 30)]),
    dict(id=5, name="计算机网络与操作系统综合测试", desc="TCP/IP、DNS、进程线程、虚拟内存与线上故障排查。",
         duration=75, status="PUBLISHED", day=9,
         items=[(18, 5), (20, 5), (21, 5), (53, 5), (54, 5), (55, 5), (33, 5), (35, 5), (40, 30), (42, 30)]),
    dict(id=6, name="架构设计与性能优化（AI 组卷）", desc="由 AI 智能组卷生成，覆盖设计模式、架构原则、缓存与系统设计。",
         duration=90, status="PUBLISHED", day=5,
         items=[(9, 5), (10, 5), (14, 5), (23, 5), (24, 5), (31, 5), (32, 5), (33, 5), (42, 30), (43, 30)]),
]

for p in PAPERS:
    assert len(p["items"]) == 10, p["id"]
    total = sum(s for _, s in p["items"])
    assert total == 100, (p["id"], total)
    p["total"] = total
    p["count"] = len(p["items"])
    for qid, _ in p["items"]:
        assert qid in QBYID, qid

# ----------------------------------------------------------------------------
# 考试记录
# ----------------------------------------------------------------------------
# wrong/partial 使用试卷内题目下标（0 开始）
EXAM_RECORDS = [
    dict(id=1, paper=1, name="张伟", status="已批阅", wrong=[0, 1, 2], day=6, hour=9, minute=10, dur=48, sw=1),
    dict(id=2, paper=1, name="李娜", status="已批阅", wrong=[4], day=5, hour=14, minute=0, dur=55, sw=0),
    dict(id=3, paper=1, name="王强", status="已批阅", wrong=[8, 0], day=4, hour=10, minute=30, dur=41, sw=2),
    dict(id=4, paper=1, name="刘洋", status="已完成", wrong=[], today=True, hour=8, minute=40, dur=52, sw=3),
    dict(id=5, paper=1, name="陈静", status="进行中", wrong=[], today=True, hour=10, minute=5, dur=0, sw=0),
    dict(id=6, paper=2, name="张伟", status="已批阅", wrong=[0, 1, 2], day=6, hour=15, minute=0, dur=70, sw=0),
    dict(id=7, paper=2, name="赵敏", status="已批阅", wrong=[3], day=5, hour=9, minute=20, dur=65, sw=1),
    dict(id=8, paper=2, name="孙磊", status="已批阅", wrong=[8, 5, 0], day=3, hour=13, minute=10, dur=80, sw=4),
    dict(id=9, paper=3, name="李娜", status="已批阅", wrong=[4, 5], day=5, hour=11, minute=0, dur=38, sw=0),
    dict(id=10, paper=3, name="周杰", status="已批阅", wrong=[8, 9, 0], day=4, hour=16, minute=20, dur=44, sw=2),
    dict(id=11, paper=3, name="吴倩", status="已完成", wrong=[], today=True, hour=9, minute=15, dur=40, sw=1),
    dict(id=12, paper=5, name="张伟", status="已批阅", wrong=[8], day=6, hour=19, minute=0, dur=62, sw=0),
    dict(id=13, paper=5, name="郑爽", status="已批阅", wrong=[0, 1], day=3, hour=10, minute=45, dur=58, sw=1),
    dict(id=14, paper=1, name="杨帆", status="已批阅", wrong=[9], partial={8: (15, "要点覆盖不完整：提到了控制反转和容器，但未说明依赖注入与解耦作用，建议补充。")},
         day=2, hour=14, minute=30, dur=50, sw=0),
    dict(id=15, paper=2, name="黄丽", status="已批阅", wrong=[5, 6], day=2, hour=9, minute=50, dur=72, sw=0),
    dict(id=16, paper=3, name="徐涛", status="已批阅", wrong=[8, 4, 5], day=1, hour=15, minute=10, dur=45, sw=3),
    dict(id=17, paper=1, name="徐涛", status="已批阅", wrong=[9], day=7, hour=10, minute=0, dur=47, sw=0),
    dict(id=18, paper=6, name="王芳", status="已完成", wrong=[], today=True, hour=11, minute=20, dur=66, sw=0),
    dict(id=19, paper=6, name="陈晨", status="已批阅", wrong=[0, 1, 2], day=2, hour=16, minute=0, dur=75, sw=1),
    dict(id=20, paper=6, name="周敏", status="已批阅", wrong=[3], day=1, hour=9, minute=0, dur=70, sw=0),
    dict(id=21, paper=6, name="吴昊", status="已批阅", wrong=[8], day=1, hour=14, minute=40, dur=68, sw=2),
    dict(id=22, paper=5, name="何雪", status="已完成", wrong=[], today=True, hour=12, minute=30, dur=55, sw=1),
    dict(id=23, paper=5, name="李明", status="已批阅", wrong=[0, 1, 2], day=7, hour=11, minute=30, dur=60, sw=0),
    dict(id=24, paper=3, name="王芳", status="已批阅", wrong=[4], day=8, hour=15, minute=20, dur=41, sw=0),
]

def standard_answer(qq):
    if qq["type"] == "CHOICE":
        return qq["answer"]
    if qq["type"] == "JUDGE":
        return "T" if qq["answer"] == "TRUE" else "F"
    return qq["answer"]


def wrong_answer(qq):
    if qq["type"] == "CHOICE":
        if qq["multi"]:
            return qq["answer"].split(",")[0]
        letters = "ABCD"
        correct = letters.index(qq["answer"])
        return letters[(correct + 1) % 4]
    if qq["type"] == "JUDGE":
        return "F" if qq["answer"] == "TRUE" else "T"
    return "没复习到这道题，只能凭印象写了一点，思路不太完整。"


def partial_answer(qq):
    return ("IoC 就是控制反转，把对象交给容器管理，可以降低耦合。"
            if qq["id"] == 36 else "回答了部分要点，但不够完整。")


ANSWER_RECORDS = []
for r in EXAM_RECORDS:
    if r["status"] == "进行中":
        r["score"] = 0
        continue
    paper = [p for p in PAPERS if p["id"] == r["paper"]][0]
    full_score = 0
    correct_cnt = 0
    for idx, (qid, sc) in enumerate(paper["items"]):
        qq = QBYID[qid]
        is_partial = "partial" in r and idx in r["partial"]
        is_wrong = idx in r["wrong"]
        if r["status"] == "已完成":
            user_answer = standard_answer(qq)
            ANSWER_RECORDS.append((r["id"], qid, user_answer, None, None, None))
            continue
        if is_partial:
            psc, feedback = r["partial"][idx]
            ANSWER_RECORDS.append((r["id"], qid, partial_answer(qq), psc, 2, feedback))
            full_score += psc
            continue
        if is_wrong:
            ANSWER_RECORDS.append((r["id"], qid, wrong_answer(qq), 0, 0, None if qq["type"] != "TEXT" else "答案未覆盖关键知识点，建议结合课程重新梳理。"))
        else:
            ANSWER_RECORDS.append((r["id"], qid, standard_answer(qq), sc, 1, None))
            full_score += sc
            correct_cnt += 1
    if r["status"] == "已批阅":
        expected = paper["total"]
        for i in r["wrong"]:
            expected -= paper["items"][i][1]
        for i, (psc, _fb) in r.get("partial", {}).items():
            expected -= paper["items"][i][1] - psc
        assert full_score == expected, (r["id"], full_score, expected)
        r["score"] = full_score
        r["summary"] = ("本次考试共 %d 题，答对 %d 题，得分 %d/%d。%s" % (
            len(paper["items"]), correct_cnt, full_score, paper["total"],
            "整体掌握扎实，可以进入下一阶段学习。" if full_score >= 90 else
            "基础较好，建议针对错题查漏补缺。" if full_score >= 75 else
            "部分知识点掌握不牢，建议复习错题并重新练习。" if full_score >= 60 else
            "基础较薄弱，建议系统学习后再参加补考。"))
    else:
        r["score"] = 0


# ----------------------------------------------------------------------------
# 轮播图
# ----------------------------------------------------------------------------
BANNERS = [
    (1, "智能刷题，随时开练", "覆盖 Java、数据库、前端等 19 个技术分类，支持按难度和题型筛选。",
     "https://picsum.photos/seed/exam-banner-practice/1600/500", "/practice", 1, 1),
    (2, "企业真题，直击面试", "聚合一线互联网企业面试真题，按公司、方向、年份快速检索。",
     "https://picsum.photos/seed/exam-banner-interview/1600/500", "/interview-questions", 2, 1),
    (3, "3 分钟技术短视频", "用碎片时间掌握一个知识点，支持点赞、投稿与分类检索。",
     "https://picsum.photos/seed/exam-banner-video/1600/500", "/videos", 3, 1),
    (4, "在线考试，检验成果", "选择已发布试卷开始考试，交卷后自动批阅并生成成绩分析。",
     "https://picsum.photos/seed/exam-banner-exam/1600/500", "/exam/list", 4, 1),
    (5, "旧版活动（已下线）", "该轮播图处于禁用状态，用于验证后台启用/禁用切换。",
     "https://picsum.photos/seed/exam-banner-offline/1600/500", "/home", 5, 0),
]

# ----------------------------------------------------------------------------
# 公告
# ----------------------------------------------------------------------------
NOTICES = [
    (1, "系统维护通知", "平台将于本周日 22:00-24:00 进行数据库升级，期间在线考试和视频播放可能短暂中断，请合理安排考试时间。",
     "SYSTEM", 2, 1, 1),
    (2, "AI 智能组卷功能上线", "试卷管理新增 AI 智能组卷：按题型、分类、难度和数量自动抽题，生成后可在试卷管理中发布。",
     "FEATURE", 1, 1, 2),
    (3, "2026 年春季在线考试安排", "春季测评将于本月 20 日开放，包含 Java 基础、Spring Boot、数据库三门科目，请在考试列表中提前确认试卷状态。",
     "NOTICE", 1, 1, 3),
    (4, "关于规范考试纪律的提醒", "考试过程中请勿切换窗口或刷新页面，系统会记录切屏次数；切屏超过 5 次将标记为异常并人工复核。",
     "NOTICE", 0, 1, 5),
    (5, "平台使用指南更新", "新增刷题收藏、错题统计和考试成绩排行榜说明，可在首页公告中查看最新指南。",
     "SYSTEM", 0, 1, 8),
    (6, "历史公告：五一学习打卡活动", "该公告已下线，用于验证公告启用/禁用状态切换。",
     "NOTICE", 0, 0, 20),
]

# ----------------------------------------------------------------------------
# 视频分类
# ----------------------------------------------------------------------------
VIDEO_CATEGORIES = [
    (1, "后端开发", "Java、Spring、数据库等后端技术", 0, 1, 1),
    (2, "前端开发", "Vue、CSS、JavaScript 等前端技术", 0, 2, 1),
    (3, "人工智能", "Python、机器学习与算法入门", 0, 3, 1),
    (4, "职场技能", "面试技巧、职业规划与团队协作", 0, 4, 1),
    (5, "Java 基础", "Java 语法、集合与面向对象", 1, 1, 1),
    (6, "Spring 全家桶", "Spring Boot、Spring MVC、MyBatis", 1, 2, 1),
    (7, "数据库", "MySQL、Redis 与 SQL 优化", 1, 3, 1),
    (8, "Vue.js", "Vue 3 组合式 API 与工程化", 2, 1, 1),
    (9, "CSS 实战", "布局、动画与响应式设计", 2, 2, 1),
    (10, "Python", "Python 语法与数据处理", 3, 1, 1),
    (11, "机器学习", "模型、特征工程与调优", 3, 2, 1),
    (12, "面试技巧", "自我介绍、项目复盘与反问", 4, 1, 1),
    (13, "职业规划", "技术路线与成长路径", 4, 2, 0),
]

# title, desc, cat, duration, uploader_type, uploader_name, user_id, admin_id, status, views, likes, tags, day
VIDEOS = [
    ("Java 基础语法 3 分钟速览", "用 3 分钟回顾变量、运算符、流程控制和数组等 Java 基础语法。", 5, 185, 2, "平台官方", None, 1, 1, 1520, 86, "Java,基础,语法", 2),
    ("Spring Boot 自动配置原理", "从 @SpringBootApplication 出发，讲清自动配置类的加载与条件装配。", 6, 240, 2, "平台官方", None, 1, 1, 1180, 74, "Spring Boot,自动配置,源码", 4),
    ("MyBatis-Plus 分页插件实战", "演示分页插件的配置、Page 对象使用以及常见分页失效原因。", 6, 300, 2, "平台官方", None, 1, 1, 860, 51, "MyBatis-Plus,分页,MyBatis", 6),
    ("MySQL 索引失效的 5 个场景", "通过执行计划分析隐式转换、函数运算、前导模糊等索引失效场景。", 7, 210, 2, "平台官方", None, 1, 1, 1430, 93, "MySQL,索引,SQL优化", 8),
    ("Vue 3 Composition API 入门", "对比 Options API，演示 setup、ref、reactive 与组合式函数。", 8, 265, 2, "平台官方", None, 1, 1, 1740, 112, "Vue3,Composition API,前端", 10),
    ("CSS Flex 布局 3 分钟掌握", "用常见页面布局演示 flex 容器的主轴、交叉轴与换行。", 9, 170, 1, "王小明", 2, None, 1, 640, 35, "CSS,Flex,布局", 12),
    ("Python 列表推导式", "从 for 循环到列表推导式，写出更简洁的数据处理代码。", 10, 155, 1, "李雷", 3, None, 1, 520, 28, "Python,语法,数据处理", 14),
    ("机器学习中的过拟合", "解释过拟合的成因，以及正则化、早停和数据增强等缓解手段。", 11, 285, 2, "平台官方", None, 1, 1, 980, 61, "机器学习,过拟合,正则化", 16),
    ("Redis 缓存穿透与雪崩", "分析缓存穿透、击穿、雪崩的差异，并给出布隆过滤器、空值缓存等方案。", 7, 235, 2, "平台官方", None, 1, 1, 1210, 78, "Redis,缓存,高并发", 18),
    ("Git 团队协作规范", "介绍分支模型、提交信息规范和 Code Review 流程。", 12, 205, 2, "平台官方", None, 1, 1, 710, 42, "Git,协作,规范", 20),
    ("面试自我介绍模板", "给出 1 分钟和 3 分钟两版自我介绍结构，并演示如何突出项目亮点。", 12, 165, 1, "张伟", 2, None, 1, 880, 57, "面试,自我介绍,求职", 22),
    ("技术面试反问环节怎么问", "从团队、业务、成长三个角度准备反问，避免踩坑。", 12, 190, 1, "李娜", 3, None, 1, 560, 33, "面试,反问,求职", 24),
    ("Spring 事务传播行为详解", "结合代码演示 REQUIRED、REQUIRES_NEW、NESTED 的差异。", 6, 320, 1, "陈晨", 17, None, 0, 0, 0, "Spring,事务,传播行为", 1),
    ("快速上手 TypeScript（审核未通过）", "该视频因音画质量不达标被拒绝，用于演示审核拒绝状态。", 8, 260, 1, "刘洋", 5, None, 2, 0, 0, "TypeScript,前端", 3),
    ("旧版 Java 多线程教程（已下架）", "内容较旧，已被管理员下架，用于演示下架状态。", 5, 400, 2, "平台官方", None, 1, 3, 320, 12, "Java,多线程,旧版", 30),
]

# ----------------------------------------------------------------------------
# 真题分类（question_categories 表，后端 Mapper 已存在）
# ----------------------------------------------------------------------------
QUESTION_CATEGORIES = [
    (1, "Java", 0, 1, 1, "Java 后端面试真题", 1),
    (2, "前端", 0, 1, 2, "前端开发面试真题", 1),
    (3, "数据库", 0, 1, 3, "数据库与 SQL 面试真题", 1),
    (4, "算法", 0, 1, 4, "数据结构与算法面试真题", 1),
    (5, "Java 基础", 1, 2, 1, "集合、并发、JVM", 1),
    (6, "Spring", 1, 2, 2, "Spring 框架与微服务", 1),
    (7, "Vue", 2, 2, 1, "Vue 原理与工程化", 1),
    (8, "React", 2, 2, 2, "React 原理与生态", 1),
    (9, "MySQL", 3, 2, 1, "索引、事务与优化", 1),
    (10, "Redis", 3, 2, 2, "缓存与高可用", 1),
    (11, "动态规划", 4, 2, 1, "DP 经典题型", 1),
    (12, "贪心与二分", 4, 2, 2, "贪心策略与二分查找", 1),
]


# ----------------------------------------------------------------------------
# 输出
# ----------------------------------------------------------------------------
def build():
    parts = []
    w = parts.append

    w("""-- ============================================================================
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
""")

    tables = ["users", "categories", "questions", "question_choices", "question_answers",
              "exams", "exam_questions", "exam_records", "answer_record", "paper",
              "paper_question", "question_categories", "banners", "notices", "videos",
              "video_categories", "video_likes", "video_views"]
    w("-- 清空旧数据（测试库专用）")
    for t in tables:
        w("TRUNCATE TABLE `%s`;" % t)
    w("")

    w("-- ============================================================================")
    w("-- 01 用户模块（登录 / 权限）")
    w("-- ============================================================================")
    w(insert("users", ["id", "username", "password", "real_name", "role", "status"],
             [(i, u, p, rn, role, st) for i, u, p, rn, role, st in USERS],
             comment="admin/admin123 为管理员；其余账号密码均为 123456"))
    w("")

    w("-- ============================================================================")
    w("-- 02 题目分类模块（一级分类名称固定，前端据此映射题型）")
    w("-- ============================================================================")
    w(insert("categories", ["id", "name", "parent_id", "sort"], CATEGORIES))
    w("")

    w("-- ============================================================================")
    w("-- 03 题目模块（35 道选择题 + 11 道判断题 + 8 道简答题）")
    w("-- ============================================================================")
    qrows = []
    for x in QUESTIONS:
        qrows.append((x["id"], x["title"], x["type"], x["multi"], x["cat"],
                      x["diff"], x["score"], x["analysis"],
                      R("DATE_SUB(NOW(), INTERVAL %d DAY)" % (40 - x["id"] // 3)),
                      R("DATE_SUB(NOW(), INTERVAL %d DAY)" % (40 - x["id"] // 3))))
    w(insert("questions", ["id", "title", "type", "multi", "category_id", "difficulty",
                           "score", "analysis", "create_time", "update_time"], qrows))
    w("")

    w("-- ============================================================================")
    w("-- 04 选择题选项")
    w("-- ============================================================================")
    crows = []
    for x in QUESTIONS:
        if x["type"] != "CHOICE":
            continue
        for idx, opt in enumerate(x["options"]):
            crows.append((x["id"], opt, 1 if idx in x["correct"] else 0, idx + 1))
    w(insert("question_choices", ["question_id", "content", "is_correct", "sort"], crows))
    w("")

    w("-- ============================================================================")
    w("-- 05 题目标准答案（选择题为选项字母，判断题为 TRUE/FALSE，简答题含关键词）")
    w("-- ============================================================================")
    arows = [(x["id"], x["answer"], x["keywords"]) for x in QUESTIONS]
    w(insert("question_answers", ["question_id", "answer", "keywords"], arows))
    w("")

    w("-- ============================================================================")
    w("-- 06 试卷模块（5 份已发布 + 1 份草稿，总分均为 100）")
    w("-- ============================================================================")
    prows = []
    for p in PAPERS:
        t = R("DATE_SUB(NOW(), INTERVAL %d DAY)" % p["day"])
        prows.append((p["id"], p["name"], p["desc"], p["status"], p["total"],
                      p["count"], p["duration"], t, t))
    w(insert("paper", ["id", "name", "description", "status", "total_score",
                       "question_count", "duration", "create_time", "update_time"], prows))
    w("")

    w("-- ============================================================================")
    w("-- 07 试卷题目关联（每份试卷 10 题，分值合计 100）")
    w("-- ============================================================================")
    pqrows = []
    for p in PAPERS:
        for qid, sc in p["items"]:
            pqrows.append((p["id"], qid, sc))
    w(insert("paper_question", ["paper_id", "question_id", "score"], pqrows))
    w("")

    w("-- ============================================================================")
    w("-- 08 兼容表 exams / exam_questions")
    w("-- exam_records.exam_id 在 init_database_full.sql 中仍外键指向 exams(id)，")
    w("-- 因此这里写入与 paper 同 id 的镜像记录，避免外键失败；实际业务读取 paper。")
    w("-- ============================================================================")
    erows = []
    for p in PAPERS:
        st = "PUBLISHED" if p["status"] == "PUBLISHED" else "DRAFT"
        t = R("DATE_SUB(NOW(), INTERVAL %d DAY)" % p["day"])
        erows.append((p["id"], p["name"], p["desc"], p["duration"], 60,
                      p["total"], p["count"], st, t, t))
    w(insert("exams", ["id", "name", "description", "duration", "pass_score",
                       "total_score", "question_count", "status", "create_time", "update_time"], erows))
    w("")
    eqrows = []
    for p in PAPERS:
        for order, (qid, sc) in enumerate(p["items"], start=1):
            eqrows.append((p["id"], qid, sc, order))
    w(insert("exam_questions", ["exam_id", "question_id", "question_score", "question_order"], eqrows))
    w("")

    w("-- ============================================================================")
    w("-- 09 考试记录模块（进行中 / 已完成待批阅 / 已批阅，含今日考试）")
    w("-- 状态必须使用中文：进行中、已完成、已批阅（排行榜 SQL 只取“已批阅”）")
    w("-- ============================================================================")
    rrows = []
    for r in EXAM_RECORDS:
        if r["status"] == "进行中":
            # 保证导入后这场考试一定处于“进行中”，可直接进入考试页继续作答
            start = R("DATE_SUB(NOW(), INTERVAL 25 MINUTE)")
        else:
            day = 0 if r.get("today") else r["day"]
            offset = r["hour"] * 60 + r["minute"]
            start = R("DATE_ADD(DATE_SUB(CURDATE(), INTERVAL %d DAY), INTERVAL %d MINUTE)" % (day, offset))
        if r["status"] == "进行中":
            end = None
        else:
            end = R("DATE_ADD(%s, INTERVAL %d MINUTE)" % (start.v, r["dur"]))
        rrows.append((r["id"], r["paper"], r["name"], r["score"],
                      r.get("summary") if r["status"] == "已批阅" else None,
                      start, end, r["status"], r["sw"], start, end if end else start))
    w(insert("exam_records", ["id", "exam_id", "student_name", "score", "answers",
                              "start_time", "end_time", "status", "window_switches",
                              "create_time", "update_time"], rrows))
    w("")

    w("-- ============================================================================")
    w("-- 10 答题明细模块（考试结果页逐题得分 / AI 评语）")
    w("-- is_correct: 1=正确 0=错误 2=部分正确")
    w("-- ============================================================================")
    w(insert("answer_record", ["exam_record_id", "question_id", "user_answer",
                               "score", "is_correct", "ai_correction"], ANSWER_RECORDS))
    w("")

    w("-- ============================================================================")
    w("-- 11 轮播图模块（4 启用 + 1 禁用）")
    w("-- ============================================================================")
    brows = []
    for b in BANNERS:
        t = R("DATE_SUB(NOW(), INTERVAL %d DAY)" % (b[6] + 2))
        brows.append((b[0], b[1], b[2], b[3], b[4], b[5], b[6], t, t))
    w(insert("banners", ["id", "title", "description", "image_url", "link_url",
                         "sort_order", "is_active", "create_time", "update_time"], brows))
    w("")

    w("-- ============================================================================")
    w("-- 12 公告模块（3 种类型 + 3 档优先级 + 启用/禁用）")
    w("-- ============================================================================")
    nrows = []
    for n in NOTICES:
        t = R("DATE_SUB(NOW(), INTERVAL %d DAY)" % n[6])
        nrows.append((n[0], n[1], n[2], n[3], n[4], n[5], t, t))
    w(insert("notices", ["id", "title", "content", "type", "priority",
                         "is_active", "create_time", "update_time"], nrows))
    w("")

    w("-- ============================================================================")
    w("-- 13 视频分类模块（4 个一级 + 9 个二级，1 个禁用）")
    w("-- ============================================================================")
    vcrows = []
    for c in VIDEO_CATEGORIES:
        t = R("DATE_SUB(NOW(), INTERVAL 45 DAY)")
        vcrows.append((c[0], c[1], c[2], c[3], c[4], c[5], t, t))
    w(insert("video_categories", ["id", "name", "description", "parent_id",
                                  "sort_order", "status", "created_at", "updated_at"], vcrows))
    w("")

    w("-- ============================================================================")
    w("-- 14 视频模块（12 已发布 + 待审核/已拒绝/已下架 各 1）")
    w("-- ============================================================================")
    vrows = []
    for idx, v in enumerate(VIDEOS, start=1):
        title, desc, cat, dur, utype, uname, uid, aid, status, views, likes, tags, day = v
        t = R("DATE_SUB(NOW(), INTERVAL %d DAY)" % day)
        audit = None
        audit_reason = None
        if status in (1, 2, 3):
            audit = R("DATE_SUB(NOW(), INTERVAL %d DAY)" % max(day - 1, 0))
        if status == 2:
            audit_reason = "音画质量不达标，建议重新录制后再投稿。"
        if status == 3:
            audit_reason = "内容版本过旧，已下架。"
        vrows.append((idx, title, desc, cat,
                      "https://www.w3schools.com/html/mov_bbb.mp4",
                      "https://picsum.photos/seed/exam-video-%d/800/450" % idx,
                      dur, 1048576 + idx * 131072, uname, utype, uid, aid, status,
                      1 if status in (1, 2, 3) else None, audit, audit_reason,
                      views, likes, tags, t, t))
    w(insert("videos", ["id", "title", "description", "category_id", "file_url", "cover_url",
                        "duration", "file_size", "uploader_name", "uploader_type",
                        "user_id", "admin_id", "status", "audit_admin_id", "audit_time",
                        "audit_reason", "view_count", "like_count", "tags",
                        "created_at", "updated_at"], vrows))
    w("")

    w("-- ============================================================================")
    w("-- 15 视频点赞（用于详情页 isLiked / 点赞数演示）")
    w("-- ============================================================================")
    lrows = []
    for vid in [1, 2, 4, 5, 9, 11]:
        for k in range(1, 4):
            lrows.append((vid, "192.168.1.%d" % (10 + k), "Mozilla/5.0 (Test Data)",
                          R("DATE_SUB(NOW(), INTERVAL %d DAY)" % (k + 1))))
    w(insert("video_likes", ["video_id", "user_ip", "user_agent", "created_at"], lrows))
    w("")

    w("-- ============================================================================")
    w("-- 16 视频播放（用于后台观看统计）")
    w("-- ============================================================================")
    vvrows = []
    for vid in range(1, 10):
        for k in range(1, 4):
            vvrows.append((vid, "192.168.1.%d" % (20 + k), "Mozilla/5.0 (Test Data)",
                           R("%d" % (60 * k + vid * 7)),
                           R("DATE_SUB(NOW(), INTERVAL %d HOUR)" % (vid * 3 + k))))
    w(insert("video_views", ["video_id", "user_ip", "user_agent", "view_duration", "created_at"], vvrows))
    w("")

    w("-- ============================================================================")
    w("-- 17 真题分类（question_categories 表；后端 Mapper 已就绪，暂无 Controller）")
    w("-- ============================================================================")
    qcrows = []
    for c in QUESTION_CATEGORIES:
        t = R("DATE_SUB(NOW(), INTERVAL 30 DAY)")
        qcrows.append((c[0], c[1], c[2], c[3], c[4], c[5], c[6], t, t))
    w(insert("question_categories", ["id", "name", "parent_id", "level", "sort_order",
                                     "description", "status", "created_time", "updated_time"], qcrows))
    w("")

    w("SET FOREIGN_KEY_CHECKS = 1;")
    w("")
    w("""-- ============================================================================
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
""")

    return "\n".join(parts)


def main():
    sql = build()
    with io.open(OUT, "w", encoding="utf-8", newline="\n") as f:
        f.write(sql)
    print("written:", OUT)
    print("size:", len(sql), "chars,", sql.count("\n") + 1, "lines")


if __name__ == "__main__":
    main()
