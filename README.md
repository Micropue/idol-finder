# Idol Finder

一个用于快速检索和整理影视、音乐与明星资料的课程设计项目，采用 Nuxt 4、Nuxt UI、Javalin、MySQL 与 Docker Compose。首页提供同步背景轮播、实时综合搜索，以及热门明星、歌曲、电影、剧集、综艺与类型片单。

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

打开 [http://localhost:3458](http://localhost:3458)。Nuxt 服务端渲染默认直接访问 `http://localhost:7070`，浏览器端请求同源 `/api/**` 并由 Nuxt 代理到后端，因此其他设备无需访问你电脑上的 `localhost`。

开发服务器监听 `0.0.0.0:3458`，同一局域网内的其他设备可通过终端输出的 `Network` 地址访问。

如果前后端部署在不同主机，可用 `NUXT_API_BASE` 指定 Nuxt 代理与服务端渲染访问后端的地址；如确实需要浏览器直连指定后端，则可再设置 `NUXT_PUBLIC_API_BASE`。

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
│   │   ├── actor/                  # 明星资料与作品（含角色）
│   │   ├── catalog/                # Slug、渠道白名单与安全校验
│   │   ├── config/                 # 环境变量配置
│   │   ├── db/                     # HikariCP 与 Flyway 自动迁移
│   │   ├── home/                   # 首页随机定量发现数据
│   │   ├── movie/                  # 精选、详情与同类型推荐
│   │   ├── search/                 # 综合搜索与分页
│   │   └── web/                    # Javalin 路由和响应模型
│   ├── src/main/resources/db/migration/  # Flyway 迁移目录
│   ├── src/test/                   # JavalinTest 与安全校验测试
│   ├── build.gradle.kts
│   └── Dockerfile
├── frontend/
│   ├── app/assets/css/main.css     # Nuxt UI 主题变量
│   ├── app/components/             # 背景展示、搜索、卡片与平台渠道按钮
│   ├── app/composables/            # 防抖搜索与 API 地址解析
│   ├── app/pages/                  # 首页、作品详情与明星详情
│   ├── app/utils/                  # 图片/外链白名单与展示格式化
│   └── nuxt.config.ts
├── compose.yaml
├── .env.example
└── README.md
```

## API

| 方法 | 路径 | 说明 |
| --- | --- | --- |
| `GET` | `/api/health` | 服务与数据库健康检查 |
| `GET` | `/api/movies/featured` | 获取首页轮播的 5 部精选电影、横版大图、片名 Logo 与正版渠道入口 |
| `GET` | `/api/home/discovery` | 每次请求随机定量返回热门明星、分类、歌曲、电影、剧集、综艺及类型片单 |
| `GET` | `/api/movies/{slug}` | 获取电影/剧集/综艺/歌曲详情、角色、正版渠道及同类型随机推荐（最多 8 条） |
| `GET` | `/api/actors/{slug}` | 获取明星资料及带角色名的作品列表 |
| `GET` | `/api/search?q=&page=&pageSize=&type=` | 综合搜索作品、歌曲、明星与角色；`q` 最长 80 字符，`page` 为 1–100，`pageSize` 为 1–24，`type` 支持 `ALL/MOVIE/TV_SERIES/VARIETY/MUSIC/ACTOR/CHARACTER` |

## 环境变量

根目录 `.env` 被 Docker Compose 读取；以下均提供适合本地开发的默认值。

| 变量 | 默认值 | 用途 |
| --- | --- | --- |
| `MYSQL_DATABASE` | `idol_finder` | MySQL 数据库名 |
| `MYSQL_USER` | `idol_finder` | 应用数据库用户 |
| `MYSQL_PASSWORD` | `idol_finder_dev` | 应用数据库密码 |
| `MYSQL_ROOT_PASSWORD` | `root_dev` | MySQL root 密码 |
| `MYSQL_PORT` | `3323` | 宿主机 MySQL 端口 |
| `API_PORT` | `7070` | 宿主机 Javalin 端口 |
| `CORS_ORIGINS` | `http://localhost:3458,http://127.0.0.1:3458` | 允许跨域的前端地址 |
| `NUXT_API_BASE` | `http://localhost:7070` | Nuxt 服务端与 `/api/**` 代理访问后端的地址 |
| `NUXT_PUBLIC_API_BASE` | 空 | 浏览器直连后端时使用；默认走 Nuxt 同源代理 |

后端本地直接运行还支持 `PORT`、`DB_URL`、`DB_USER`、`DB_PASSWORD`。生产部署前请务必替换默认密码并收紧 `CORS_ORIGINS`。

