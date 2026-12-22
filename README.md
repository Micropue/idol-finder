# Idol Finder

一个用于快速检索和整理偶像资料的课程设计项目，采用 Nuxt 4、Nuxt UI、Javalin、MySQL 与 Docker Compose。首页提供电影背景轮播、搜索框以及热门演员、热门电影与类型片单。

## 技术栈

| 模块 | 技术 |
| --- | --- |
| 前端 | Nuxt `4.7.1`、Vue `3.5`、Nuxt UI `4.13.3`、Tailwind CSS `4.3` |
| 后端 | Java `21`、Javalin `7.3.0`、HikariCP、Flyway |
| 数据库 | MySQL `8.4` |
| 运行环境 | Docker Compose、Gradle Wrapper `9.9.4` |

## 快速开始

### 1. 准备环境

- Node.js `26.10.0`（项目已提供 `.nvmrc`，可执行 `nvm use`）
- Docker 与 Docker Compose
- Git

### 2. 启动数据库和 Javalin 后端

```bash
cp .env.example .env
docker compose up --build -d
```

首次构建会下载 Java 依赖并创建 MySQL 数据卷。等待容器就绪后检查接口：

```bash
curl http://localhost:7070/api/health
```

正常响应：

```json
{
  "status": "ok",
  "service": "idol-finder-api",
  "database": "up"
}
```

### 3. 启动 Nuxt 前端

```bash
cd frontend
npm install
npm run dev
```

打开 [http://localhost:3458](http://localhost:3458)。前端默认通过 `http://localhost:7070` 访问后端，可在 `frontend/.env` 中设置 `NUXT_PUBLIC_API_BASE` 覆盖。

开发服务器监听 `0.0.0.0:3458`，同一局域网内的其他设备可通过终端输出的 `Network` 地址访问。

如果前后端部署在不同主机，浏览器端使用 `NUXT_PUBLIC_API_BASE` 指定公网或内网可访问的后端地址，Nuxt 服务端渲染（SSR）使用 `NUXT_API_BASE` 指定服务端可访问的后端地址。

## 常用命令

```bash
# 启动或重建 DB + 后端
docker compose up --build -d

# 查看服务状态与日志
docker compose ps
docker compose logs -f backend

# 停止服务（保留 MySQL 数据）
docker compose down

# 后端测试（使用 Java 21）
cd backend && ./gradlew test

# 前端类型检查与生产构建
cd frontend && npm run typecheck && npm run build
```

停止并清空本地数据库数据时，使用 `docker compose down -v`。

## 项目结构

```text
.
├── backend/
│   ├── src/main/java/com/idolfinder/
│   │   ├── Application.java        # 服务入口
│   │   ├── config/                 # 环境变量配置
│   │   ├── db/                     # HikariCP 与 Flyway
│   │   └── web/                    # Javalin 路由和响应模型
│   ├── src/main/resources/db/migration/  # Flyway 迁移目录
│   ├── src/test/                   # JavalinTest 接口测试
│   ├── build.gradle.kts
│   └── Dockerfile
├── frontend/
│   ├── app/assets/css/main.css     # Nuxt UI 主题变量
│   ├── app/pages/index.vue         # 首页占位
│   └── nuxt.config.ts
├── compose.yaml
├── .env.example
└── README.md
```

## API

| 方法 | 路径 | 说明 |
| --- | --- | --- |
| `GET` | `/api/health` | 服务与数据库健康检查 |
| `GET` | `/api/movies/featured` | 获取首页轮播使用的 5 部精选电影及横版大图 |
| `GET` | `/api/home/discovery` | 获取首页热门演员、热门电影、热门剧集（有数据时）及类型分类 |

## 环境变量

根目录 `.env` 被 Docker Compose 读取；以下均提供适合本地开发的默认值。

| 变量 | 默认值 | 用途 |
| --- | --- | --- |
| `MYSQL_DATABASE` | `idol_finder` | MySQL 数据库名 |
| `MYSQL_USER` | `idol_finder` | 应用数据库用户 |
| `MYSQL_PASSWORD` | `idol_finder_dev` | 应用数据库密码 |
| `MYSQL_ROOT_PASSWORD` | `root_dev` | MySQL root 密码 |
| `MYSQL_PORT` | `3306` | 宿主机 MySQL 端口 |
| `API_PORT` | `7070` | 宿主机 Javalin 端口 |
| `CORS_ORIGINS` | `http://localhost:3458,http://127.0.0.1:3458` | 允许跨域的前端地址 |

后端本地直接运行还支持 `PORT`、`DB_URL`、`DB_USER`、`DB_PASSWORD`。生产部署前请务必替换默认密码并收紧 `CORS_ORIGINS`。

