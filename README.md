# endnight

## 智能考试系统

基于 Vue 3 + Spring Boot 3 的前后端分离智能考试系统，包含题库与试卷管理、在线考试、成绩与排名、视频课程、面试题练习、模拟面试、公告 / 轮播 / 企业管理、激活码以及 AI 判卷等模块。

## 目录结构

- `frontend/`：前端工程（Vue 3 + Vite + Element Plus）
- `backend/`：后端工程（Spring Boot 3 + MyBatis Plus + MySQL + Redis + MinIO）

## 技术栈

**前端**：Vue 3、Vite 4、Vue Router 4、Pinia、Element Plus、Axios、ECharts

**后端**：Java 17、Spring Boot 3.0.5、MyBatis Plus 3.5.3.1、MySQL 8、Redis / Redisson、MinIO、Apache POI、Knife4j、Kimi（Moonshot）AI 接口

## 快速开始

### 1. 初始化数据库

```bash
mysql -u root -p < backend/src/main/resources/sql/init_database_full.sql
```

脚本会创建 `exam_system` 数据库及相关数据表。

### 2. 启动依赖服务

- MySQL（默认 `localhost:3306`，数据库 `exam_system`）
- Redis（地址见 `backend/src/main/resources/application.yml`）
- MinIO（地址见 `backend/src/main/resources/application.yml`）

### 3. 配置环境变量

`application.yml` 中的敏感配置已改为环境变量占位符，启动前请按需设置：

| 环境变量 | 说明 | 默认值 |
| --- | --- | --- |
| `DB_PASSWORD` | MySQL 密码 | `root` |
| `KIMI_API_KEY` | Kimi（Moonshot）API Key | 空 |
| `MINIO_USERNAME` | MinIO 用户名 | `minioadmin` |
| `MINIO_PASSWORD` | MinIO 密码 | `minioadmin` |

Redis、MinIO、数据库等连接地址请根据实际环境调整。请勿将真实密钥提交到仓库。

### 4. 启动后端

```bash
cd backend
mvn spring-boot:run
```

后端默认端口为 `8080`，Knife4j 接口文档默认地址为 `http://localhost:8080/doc.html`。

### 5. 启动前端

```bash
cd frontend
npm install
npm run dev
```

前端开发服务默认端口为 `3001`（见 `frontend/vite.config.js`），启动后访问 `http://localhost:3001`。
