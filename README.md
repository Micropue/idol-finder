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

## 一键生产启动与多公网入口

项目提供 `scripts/start-production.mjs`，用一条命令完成：重建并启动 Javalin 后端 → 安装依赖（如缺失）并构建 Nuxt 生产包 → 在 `127.0.0.1:3459` 启动生产服务 → 同时建立全部公网入口。

```bash
./scripts/start-production.mjs
```

默认行为：

- 本机生产端口为 `3459`，后端端口为 `7070`，均只监听 `127.0.0.1`；MySQL `3323` 不会暴露。
- 自动读取 `.nvmrc`，优先使用已安装的 Node `26.10.0` 构建和运行 Nuxt，可用 `IDOL_NODE_BIN` 覆盖。
- 启动时自动清理上次异常退出遗留的本地服务、隧道进程与状态锁，并迁移卸载旧的 `com.idolfinder.preview` LaunchAgent。
- 公网工具全部同时启动并常驻，不会因为其中一个失效而停掉或切换其他入口：
  `Tailscale Funnel`、`Cloudflare Quick Tunnel (QUIC)`、`ngrok`、`Pinggy`、`localhost.run`。
- 工具一旦输出公网地址就立即展示，不再用启动阶段的健康检查筛选或关闭隧道。
- 启动完成后会在终端列出全部入口及其状态：`[可用]`、`[启动失败]`、`[坏掉]`。
- 运行期间的检查只用于更新状态，不参与切换：隧道进程退出会立即标记为 `坏掉`；连续 2 次公网健康或首页检查失败也会标记为 `坏掉`，之后若恢复则重新标记为 `可用`。
- 全部链接和状态实时写入 `~/Library/Logs/IdolFinder/public-urls.txt`，完整记录写入 `~/Library/Logs/IdolFinder/production-state.json`；`public-url.txt` 保留为第一个可用地址的兼容入口。按 `Ctrl+C` 会同时停止本地生产服务与全部隧道。

### 常用选项

```bash
./scripts/start-production.mjs --port 3461
./scripts/start-production.mjs --providers cloudflared,ngrok,pinggy
./scripts/start-production.mjs --skip-build
./scripts/start-production.mjs --no-tunnel
./scripts/start-production.mjs --help
```

- `--port <端口>`：修改生产端口，`IDOL_PORT` 同效。
- `--providers <列表>`：选择同时启动的隧道工具，例如省略未登录的 `tailscale`；重复项会自动去重。
- `--skip-build`：复用已有 `frontend/.output`；修改前后端代码后应去掉该选项。
- `--no-tunnel`：只启动本机生产服务。
- `--api-port <端口>`：修改 Javalin 宿主机端口，并写入本次 Nuxt 构建的代理配置。
- 其他环境变量：`IDOL_NGROK_URL`（设为 `none` 使用随机 ngrok 域名）、`IDOL_NGROK_CONFIG`、`IDOL_CLOUDFLARE_PROTOCOL`（默认 `quic`）、`IDOL_HEALTH_INTERVAL_MS`（状态检查间隔）、`IDOL_HEALTH_FAILURES`（连续失败多少次标记为坏掉）。

### 隧道工具准备

- `Cloudflare Quick Tunnel`：安装 `cloudflared` 即可，无需登录。
- `ngrok`：已有登录配置时默认使用固定地址 `https://dwarf-backspace-nineteen.ngrok-free.dev`；设置 `IDOL_NGROK_URL=none` 可改用随机地址。
- `Tailscale Funnel`：需已登录并预先配置 Funnel 指向同一端口，脚本只复用其入口，不修改持久 Funnel 配置。
- `Pinggy` 与 `localhost.run`：通过系统 `ssh` 建立反向隧道，无需额外客户端。

公网入口只转发 Nuxt 生产端口，但 `/dashboard` 也会随前台一起暴露。对外使用前请修改初始管理员密码，并在 `.env` 中设置 `ADMIN_COOKIE_SECURE=true` 后重新运行启动脚本。免费隧道地址可能随网络或会话变化，Mac 休眠或断网时也会暂停。

## 管理后台

管理后台使用独立入口 `http://localhost:3458/dashboard`，前台页面不提供入口链接，并禁止搜索引擎收录。初始管理员账号由后端 Flyway 自动迁移创建，凭据由项目管理员单独保管。

- 首次登录后请在“账号安全”中修改密码；新密码至少 8 个字符，修改后现有后台会话会全部失效。
- 后台使用 Nuxt UI Dashboard，可管理作品、演员与明星、角色、类型、首页 5 部轮播、观看/收听渠道、评分、别名、演职员关系、操作日志及登录密码。
- 后台接口统一位于 `/api/admin/**`；除登录外均需有效会话，写操作额外校验 CSRF，登录接口带限流与失败锁定。
- 会话 Cookie 默认有效 8 小时，带有 `HttpOnly` 与 `SameSite=Strict`；登录、修改和删除操作会写入审计日志，不记录密码和会话令牌。
- 本地 HTTP 开发保持 `ADMIN_COOKIE_SECURE=false`；公网 HTTPS 部署必须设置为 `true`，并限制明文后端端口仅由受信代理访问。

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
│   │   ├── admin/                  # 后台认证、内容管理、校验与审计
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
│   ├── app/components/Admin*.vue   # Nuxt UI 后台工作台与管理面板
│   ├── app/composables/            # 防抖搜索、后台会话与 API 地址解析
│   ├── app/pages/                  # 首页、作品详情、明星详情与 /dashboard
│   ├── app/utils/                  # 图片/外链安全校验与展示格式化
│   └── nuxt.config.ts
├── compose.yaml
├── scripts/
│   └── start-production.mjs        # 一键构建、生产启动与多隧道并发状态管理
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
| `POST` | `/api/admin/auth/login` | 管理员登录并签发后台会话 Cookie |
| `GET` | `/api/admin/overview` | 后台内容概览与最近操作 |
| `GET/POST/PUT/DELETE` | `/api/admin/works`、`/api/admin/actors`、`/api/admin/characters`、`/api/admin/genres` | 作品、演员、角色与类型的查询、维护、软删除和恢复 |
| `GET/PUT` | `/api/admin/home/featured` | 读取或更新首页 5 部轮播及顺序 |
| `GET` | `/api/admin/logs` | 查询后台操作审计日志 |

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
| `ADMIN_COOKIE_SECURE` | `false` | 后台会话 Cookie 是否附加 `Secure`；HTTPS 部署设为 `true` |

后端本地直接运行还支持 `PORT`、`DB_URL`、`DB_USER`、`DB_PASSWORD`。生产部署前请务必替换默认密码并收紧 `CORS_ORIGINS`。

