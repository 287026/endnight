-- ============================================================
-- 在线考试系统 - 完整数据库建表脚本（与 entity 对齐的最终版）
-- 生成说明：原 V1.0.0__Init_database.sql 仅有 8 张核心表，
-- 且部分表结构与最终 entity 不一致（如 exam_records 的 score 字段）。
-- 本脚本补齐全部 18 张表，并与 src/main/java/com/exam/entity 逐一核对。
-- 使用方法：mysql -u root -p < 本文件
-- ============================================================

CREATE DATABASE IF NOT EXISTS exam_system DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE exam_system;

-- 1. 用户表 users
DROP TABLE IF EXISTS `users`;
CREATE TABLE `users` (
    `id` bigint NOT NULL AUTO_INCREMENT COMMENT '用户ID',
    `username` varchar(50) NOT NULL COMMENT '用户名',
    `password` varchar(100) NOT NULL COMMENT '密码',
    `real_name` varchar(50) DEFAULT NULL COMMENT '真实姓名',
    `role` varchar(20) NOT NULL DEFAULT 'user' COMMENT '角色：admin、user',
    `status` varchar(20) NOT NULL DEFAULT 'ACTIVE' COMMENT '状态',
    `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_username` (`username`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户表';

-- 2. 分类表 categories
DROP TABLE IF EXISTS `categories`;
CREATE TABLE `categories` (
    `id` bigint NOT NULL AUTO_INCREMENT COMMENT '分类ID',
    `name` varchar(50) NOT NULL COMMENT '分类名称',
    `parent_id` bigint NOT NULL DEFAULT '0' COMMENT '父分类ID',
    `sort` int NOT NULL DEFAULT '0' COMMENT '排序',
    PRIMARY KEY (`id`),
    KEY `idx_parent` (`parent_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='题目分类表';

-- 3. 题目表 questions
DROP TABLE IF EXISTS `questions`;
CREATE TABLE `questions` (
    `id` bigint NOT NULL AUTO_INCREMENT COMMENT '题目ID',
    `title` text NOT NULL COMMENT '题目标题',
    `type` varchar(20) NOT NULL COMMENT '题目类型：CHOICE、JUDGE、TEXT',
    `multi` tinyint(1) DEFAULT '0' COMMENT '是否多选',
    `category_id` bigint NOT NULL COMMENT '分类ID',
    `difficulty` varchar(10) NOT NULL COMMENT '难度：EASY、MEDIUM、HARD',
    `score` int NOT NULL DEFAULT '5' COMMENT '分值',
    `analysis` text COMMENT '题目解析',
    `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    KEY `idx_category` (`category_id`),
    KEY `idx_type` (`type`),
    CONSTRAINT `fk_question_category` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='题目表';

-- 4. 选择题选项表 question_choices
DROP TABLE IF EXISTS `question_choices`;
CREATE TABLE `question_choices` (
    `id` bigint NOT NULL AUTO_INCREMENT COMMENT '选项ID',
    `question_id` bigint NOT NULL COMMENT '题目ID',
    `content` text NOT NULL COMMENT '选项内容',
    `is_correct` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否正确答案',
    `sort` int NOT NULL DEFAULT '0' COMMENT '排序',
    PRIMARY KEY (`id`),
    KEY `idx_question` (`question_id`),
    CONSTRAINT `fk_choice_question` FOREIGN KEY (`question_id`) REFERENCES `questions` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='选择题选项表';

-- 5. 题目答案表 question_answers
DROP TABLE IF EXISTS `question_answers`;
CREATE TABLE `question_answers` (
    `id` bigint NOT NULL AUTO_INCREMENT COMMENT '答案ID',
    `question_id` bigint NOT NULL COMMENT '题目ID',
    `answer` text NOT NULL COMMENT '答案内容',
    `keywords` text COMMENT '关键词（用于简答题评分）',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_question` (`question_id`),
    CONSTRAINT `fk_answer_question` FOREIGN KEY (`question_id`) REFERENCES `questions` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='题目答案表';

-- 6. 试卷表 exams（任务书核心：手工组卷、总分校验）
DROP TABLE IF EXISTS `exams`;
CREATE TABLE `exams` (
    `id` bigint NOT NULL AUTO_INCREMENT COMMENT '试卷ID',
    `name` varchar(100) NOT NULL COMMENT '试卷名称',
    `description` text COMMENT '试卷描述',
    `duration` int NOT NULL COMMENT '考试时长（分钟）',
    `pass_score` int NOT NULL COMMENT '及格分数',
    `total_score` int NOT NULL COMMENT '总分',
    `question_count` int NOT NULL COMMENT '题目数量',
    `status` varchar(20) NOT NULL DEFAULT 'DRAFT' COMMENT '状态：DRAFT、PUBLISHED、CLOSED',
    `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    KEY `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='试卷表';

-- 7. 试卷题目关联表 exam_questions
DROP TABLE IF EXISTS `exam_questions`;
CREATE TABLE `exam_questions` (
    `id` bigint NOT NULL AUTO_INCREMENT COMMENT '关联ID',
    `exam_id` bigint NOT NULL COMMENT '试卷ID',
    `question_id` bigint NOT NULL COMMENT '题目ID',
    `question_score` int NOT NULL COMMENT '题目分值',
    `question_order` int NOT NULL COMMENT '题目顺序',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_exam_question` (`exam_id`, `question_id`),
    KEY `idx_exam` (`exam_id`),
    KEY `idx_question` (`question_id`),
    CONSTRAINT `fk_exam_question_exam` FOREIGN KEY (`exam_id`) REFERENCES `exams` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_exam_question_question` FOREIGN KEY (`question_id`) REFERENCES `questions` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='试卷题目关联表';

-- 8. 考试记录表 exam_records（注意：entity 用 score 字段，不是 total_score）
DROP TABLE IF EXISTS `exam_records`;
CREATE TABLE `exam_records` (
    `id` bigint NOT NULL AUTO_INCREMENT COMMENT '记录ID',
    `exam_id` bigint NOT NULL COMMENT '试卷ID',
    `student_name` varchar(50) NOT NULL COMMENT '考生姓名',
    `score` int NOT NULL DEFAULT '0' COMMENT '得分',
    `answers` text COMMENT '答题记录（JSON格式）',
    `start_time` datetime NOT NULL COMMENT '开始时间',
    `end_time` datetime DEFAULT NULL COMMENT '结束时间',
    `status` varchar(20) NOT NULL DEFAULT 'ONGOING' COMMENT '状态：ONGOING、FINISHED、TIMEOUT、已批阅',
    `window_switches` int DEFAULT '0' COMMENT '切屏次数',
    `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    KEY `idx_exam` (`exam_id`),
    KEY `idx_status` (`status`),
    CONSTRAINT `fk_record_exam` FOREIGN KEY (`exam_id`) REFERENCES `exams` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='考试记录表';

-- 9. 答题记录表 answer_record（每题作答明细）
DROP TABLE IF EXISTS `answer_record`;
CREATE TABLE `answer_record` (
    `id` int NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `exam_record_id` int NOT NULL COMMENT '考试记录ID',
    `question_id` int NOT NULL COMMENT '题目ID',
    `user_answer` text COMMENT '用户答案',
    `score` int DEFAULT NULL COMMENT '得分',
    `is_correct` int DEFAULT NULL COMMENT '是否正确（0错1对2部分正确）',
    `ai_correction` text COMMENT 'AI批改意见',
    PRIMARY KEY (`id`),
    KEY `idx_exam_record` (`exam_record_id`),
    KEY `idx_question` (`question_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='答题记录表';

-- 10. 试卷表 paper（扩展模块：新版试卷管理，ExamRecordMapper 关联用）
DROP TABLE IF EXISTS `paper`;
CREATE TABLE `paper` (
    `id` int NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `name` varchar(100) NOT NULL COMMENT '试卷名称',
    `description` text COMMENT '试卷描述',
    `status` varchar(20) DEFAULT NULL COMMENT '状态',
    `total_score` decimal(10,2) DEFAULT NULL COMMENT '总分',
    `question_count` int DEFAULT NULL COMMENT '题目数量',
    `duration` int DEFAULT NULL COMMENT '考试时长',
    `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='试卷表(扩展)';

-- 11. 试卷题目关联表 paper_question
DROP TABLE IF EXISTS `paper_question`;
CREATE TABLE `paper_question` (
    `id` int NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `paper_id` int NOT NULL COMMENT '试卷ID',
    `question_id` bigint NOT NULL COMMENT '题目ID',
    `score` decimal(10,2) DEFAULT NULL COMMENT '题目分数',
    PRIMARY KEY (`id`),
    KEY `idx_paper` (`paper_id`),
    KEY `idx_question` (`question_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='试卷题目关联表(扩展)';

-- 12. 题目分类表 question_categories（QuestionCategoryMapper 用）
DROP TABLE IF EXISTS `question_categories`;
CREATE TABLE `question_categories` (
    `id` int NOT NULL AUTO_INCREMENT COMMENT '分类ID',
    `name` varchar(100) NOT NULL COMMENT '分类名称',
    `parent_id` int NOT NULL DEFAULT '0' COMMENT '父分类ID',
    `level` int DEFAULT '1' COMMENT '层级',
    `sort_order` int DEFAULT '0' COMMENT '排序',
    `description` varchar(500) DEFAULT NULL COMMENT '描述',
    `status` int DEFAULT '1' COMMENT '状态（1启用0禁用）',
    `created_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `updated_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    KEY `idx_parent` (`parent_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='题目分类表(扩展)';

-- 13. 轮播图表 banners
DROP TABLE IF EXISTS `banners`;
CREATE TABLE `banners` (
    `id` bigint NOT NULL AUTO_INCREMENT COMMENT '轮播图ID',
    `title` varchar(200) DEFAULT NULL COMMENT '轮播图标题',
    `description` varchar(500) DEFAULT NULL COMMENT '轮播图描述',
    `image_url` varchar(500) DEFAULT NULL COMMENT '图片URL',
    `link_url` varchar(500) DEFAULT NULL COMMENT '跳转链接',
    `sort_order` int DEFAULT '0' COMMENT '排序顺序',
    `is_active` tinyint(1) DEFAULT '1' COMMENT '是否启用',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='轮播图表';

-- 14. 公告表 notices
DROP TABLE IF EXISTS `notices`;
CREATE TABLE `notices` (
    `id` bigint NOT NULL AUTO_INCREMENT COMMENT '公告ID',
    `title` varchar(200) NOT NULL COMMENT '公告标题',
    `content` text COMMENT '公告内容',
    `type` varchar(20) DEFAULT NULL COMMENT '类型：SYSTEM、FEATURE、NOTICE',
    `priority` int DEFAULT '0' COMMENT '优先级：0普通1重要2紧急',
    `is_active` tinyint(1) DEFAULT '1' COMMENT '是否启用',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='公告表';

-- 15. 视频表 videos
DROP TABLE IF EXISTS `videos`;
CREATE TABLE `videos` (
    `id` bigint NOT NULL AUTO_INCREMENT COMMENT '视频ID',
    `title` varchar(200) NOT NULL COMMENT '标题',
    `description` text COMMENT '描述',
    `category_id` bigint DEFAULT NULL COMMENT '分类ID',
    `file_url` varchar(500) DEFAULT NULL COMMENT '文件URL',
    `cover_url` varchar(500) DEFAULT NULL COMMENT '封面URL',
    `duration` int DEFAULT NULL COMMENT '时长（秒）',
    `file_size` bigint DEFAULT NULL COMMENT '文件大小',
    `uploader_name` varchar(100) DEFAULT NULL COMMENT '上传者姓名',
    `uploader_type` int DEFAULT NULL COMMENT '上传者类型',
    `user_id` bigint DEFAULT NULL COMMENT '用户ID',
    `admin_id` bigint DEFAULT NULL COMMENT '管理员ID',
    `status` int DEFAULT '0' COMMENT '状态',
    `audit_admin_id` bigint DEFAULT NULL COMMENT '审核管理员ID',
    `audit_time` datetime DEFAULT NULL COMMENT '审核时间',
    `audit_reason` varchar(500) DEFAULT NULL COMMENT '审核意见',
    `view_count` bigint DEFAULT '0' COMMENT '播放次数',
    `like_count` bigint DEFAULT '0' COMMENT '点赞次数',
    `tags` varchar(500) DEFAULT NULL COMMENT '标签',
    `created_at` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `updated_at` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    KEY `idx_category` (`category_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='视频表';

-- 16. 视频分类表 video_categories
DROP TABLE IF EXISTS `video_categories`;
CREATE TABLE `video_categories` (
    `id` bigint NOT NULL AUTO_INCREMENT COMMENT '分类ID',
    `name` varchar(100) NOT NULL COMMENT '名称',
    `description` varchar(500) DEFAULT NULL COMMENT '描述',
    `parent_id` bigint DEFAULT '0' COMMENT '父分类ID',
    `sort_order` int DEFAULT '0' COMMENT '排序',
    `status` int DEFAULT '1' COMMENT '状态',
    `created_at` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `updated_at` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    KEY `idx_parent` (`parent_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='视频分类表';

-- 17. 视频点赞表 video_likes
DROP TABLE IF EXISTS `video_likes`;
CREATE TABLE `video_likes` (
    `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'ID',
    `video_id` bigint NOT NULL COMMENT '视频ID',
    `user_ip` varchar(50) DEFAULT NULL COMMENT '用户IP',
    `user_agent` varchar(500) DEFAULT NULL COMMENT '用户代理',
    `created_at` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (`id`),
    KEY `idx_video` (`video_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='视频点赞表';

-- 18. 视频播放表 video_views
DROP TABLE IF EXISTS `video_views`;
CREATE TABLE `video_views` (
    `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'ID',
    `video_id` bigint NOT NULL COMMENT '视频ID',
    `user_ip` varchar(50) DEFAULT NULL COMMENT '用户IP',
    `user_agent` varchar(500) DEFAULT NULL COMMENT '用户代理',
    `view_duration` int DEFAULT NULL COMMENT '播放时长',
    `created_at` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (`id`),
    KEY `idx_video` (`video_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='视频播放表';

-- ============ 初始数据 ============

-- 管理员用户
INSERT INTO `users` (`username`, `password`, `real_name`, `role`, `status`) VALUES
('admin', 'admin123', '管理员', 'admin', 'ACTIVE'),
('student', '123456', '测试学生', 'user', 'ACTIVE');

-- 题型分类（一级分类）
INSERT INTO `categories` (`name`, `parent_id`, `sort`) VALUES
('选择题', 0, 1), ('判断题', 0, 2), ('简答题', 0, 3);

-- 技术分类（二级分类）
INSERT INTO `categories` (`name`, `parent_id`, `sort`) VALUES
('Java基础', 1, 1), ('Java Web', 1, 2), ('Spring全家桶', 1, 3), ('数据库', 1, 4),
('前端开发', 1, 5), ('计算机网络', 1, 6), ('操作系统', 1, 7), ('设计模式', 1, 8),
('编程规范', 2, 1), ('最佳实践', 2, 2), ('架构设计', 2, 3), ('性能优化', 2, 4),
('项目架构', 3, 1), ('技术方案', 3, 2), ('故障排查', 3, 3), ('系统设计', 3, 4);

-- 示例题目
INSERT INTO `questions` (`title`, `type`, `multi`, `category_id`, `difficulty`, `score`, `analysis`) VALUES
('以下哪个不是Java的基本数据类型？', 'CHOICE', 0, 4, 'EASY', 5, 'Java有8种基本数据类型，String是引用类型。');
SET @q1 = LAST_INSERT_ID();
INSERT INTO `question_choices` (`question_id`, `content`, `is_correct`, `sort`) VALUES
(@q1, 'int', 0, 1), (@q1, 'boolean', 0, 2), (@q1, 'String', 1, 3), (@q1, 'double', 0, 4);

INSERT INTO `questions` (`title`, `type`, `multi`, `category_id`, `difficulty`, `score`, `analysis`) VALUES
('Spring Boot的核心注解是？', 'CHOICE', 0, 6, 'EASY', 5, '@SpringBootApplication是组合注解。');
SET @q2 = LAST_INSERT_ID();
INSERT INTO `question_choices` (`question_id`, `content`, `is_correct`, `sort`) VALUES
(@q2, '@SpringBootApplication', 1, 1), (@q2, '@Configuration', 0, 2), (@q2, '@EnableAutoConfiguration', 0, 3), (@q2, '@ComponentScan', 0, 4);

INSERT INTO `questions` (`title`, `type`, `multi`, `category_id`, `difficulty`, `score`, `analysis`) VALUES
('在Java中，接口的所有方法默认都是public abstract的', 'JUDGE', 0, 12, 'MEDIUM', 5, '接口中未声明访问修饰符的方法默认public abstract。');
SET @q3 = LAST_INSERT_ID();
INSERT INTO `question_answers` (`question_id`, `answer`) VALUES (@q3, 'TRUE');

INSERT INTO `questions` (`title`, `type`, `multi`, `category_id`, `difficulty`, `score`, `analysis`) VALUES
('简述Spring IoC的概念和作用', 'TEXT', 0, 16, 'MEDIUM', 10, 'IoC是Spring核心概念。');
SET @q4 = LAST_INSERT_ID();
INSERT INTO `question_answers` (`question_id`, `answer`, `keywords`) VALUES
(@q4, 'IoC（控制反转）是Spring框架的核心概念之一。它将对象的调用权交给容器，降低组件耦合度。', 'IoC,控制反转,容器,解耦,依赖注入');

-- 示例试卷
INSERT INTO `exams` (`name`, `description`, `duration`, `pass_score`, `total_score`, `question_count`, `status`) VALUES
('Java基础知识测试', '测试Java基础知识掌握情况', 60, 60, 100, 4, 'PUBLISHED');

INSERT INTO `exam_questions` (`exam_id`, `question_id`, `question_score`, `question_order`) VALUES
(1, @q1, 25, 1), (1, @q2, 25, 2), (1, @q3, 25, 3), (1, @q4, 25, 4);
