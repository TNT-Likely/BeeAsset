# BeeAssets · Website

蜜蜂家当官网 —— Astro 5 静态站，托管在 **Cloudflare Pages**，绑定子域 `assets.beejz.com`(蜜蜂家族主域 `beejz.com` 下)。

页面：

| 路径 | 用途 |
|---|---|
| `/`、`/zh/` | 首页（产品介绍、App Store / Google Play 下载入口） |
| `/privacy`、`/zh/privacy` | 隐私政策（Apple / Google 审核必填） |
| `/terms`、`/zh/terms` | 用户协议 |
| `/support`、`/zh/support` | 用户支持（FAQ + 联系方式） |
| `/design/` | 设计系统交互预览（仓库根 `design/` 的拷贝，构建时自动同步） |

支持 **EN / 简体中文** 双语 + **明亮 / 暗色** 主题切换（localStorage 记忆，默认跟随系统）。

---

## 本地开发

```bash
# 1. 进入目录
cd website

# 2. 安装（用 pnpm）
pnpm install

# 3. 开发
pnpm dev          # http://localhost:4321

# 4. 生产构建
pnpm build        # 输出到 website/dist/

# 5. 本地预览构建产物
pnpm preview
```

> Node 版本：≥ 18.17。仓库根没有 monorepo workspace，pnpm-lock 仅在 `website/` 内。

---

## 部署到 Cloudflare Pages

### 一次性设置

1. 登录 Cloudflare 控制台 → **Workers & Pages** → **Create** → **Pages** → **Connect to Git**。
2. 选择 GitHub 仓库 `TNT-Likely/BeeAsset`，授权访问。
3. 项目配置：

   | 字段 | 值 |
   |---|---|
   | Project name | `beeassets` |
   | Production branch | `main` |
   | Framework preset | **Astro**（自动识别） |
   | Build command | `pnpm build` |
   | Build output directory | `dist` |
   | Root directory (advanced) | `website` ⚠️ |
   | Environment variable | `NODE_VERSION` = `20`（可选） |

4. **重要**：把 Root directory 设成 `website`，否则 CF 会去仓库根找 `package.json`。

5. 触发首次构建。完成后会得到 `beeassets.pages.dev` 临时域名。

### 绑定自定义域

1. Pages 项目 → **Custom domains** → **Set up a custom domain**。
2. 输入 `assets.beejz.com`。
3. CF 会自动在 `beejz.com` zone（必须托管在同一个 CF 账户）里创建 CNAME 到 `beeassets.pages.dev`，并签发 SSL。
4. 等几分钟，访问 `https://assets.beejz.com/` 应可看到首页。

### 与 Workers 共存

行情网关 `gw.beejz.com`（Cloudflare Worker `bee-gateway`)和本站都挂在同一个 `beejz.com` zone:

- Pages 部署：`beeassets.pages.dev` → `assets.beejz.com`
- Workers 部署:`bee-gateway` → custom domain `gw.beejz.com`(workers.dev 默认域 `bee-gateway.sunxiaoyes.workers.dev` 仍在线作 fallback)

互不冲突。

---

## 部署时机（重要）

Production branch 是 `main`，**合入 main 即刻上线** `assets.beejz.com`；非生产分支的 push 会生成预览部署，不影响线上。

隐私政策 / 用户协议 / FAQ 描述的是「商店里当前在售的版本」。涉及商业模式、数据收集、SDK 变化的文案改动，
必须和对应的商店版本**同一时间**上线——提前上线会和审核包对不上，延后上线则线上声明与实际不符。

## 修改文案

所有可见文案集中在 [`src/i18n/strings.ts`](src/i18n/strings.ts)。修改后保存即生效（dev server 热更新；生产环境推一个 commit 即触发 CF Pages 重新构建）。

样式 token 在 [`src/styles/global.css`](src/styles/global.css) 顶部 `:root` 与 `[data-theme='dark']` 块。

---

## 许可证

本站内容（文档、文案）© BeeAssets。代码部分遵循仓库根 `LICENSE`。
