# BeeAssets · 行情网关（Cloudflare Worker）

[English](README_EN.md)

BeeAssets App 的行情网关。App 不直接请求各家行情源，而是访问这个 Worker；它把
Yahoo Finance、Binance、CoinGecko、东方财富、Frankfurter（ECB 汇率）等公开接口
聚合成**统一的响应格式**，并提供多源降级。

- **零密钥**：全部是公开数据源，Worker 不需要配置任何 secret，部署即用。
- **零用户数据**：请求只带行情代码（`symbol`）和资产类别，不带任何用户标识。
- **可自建**：免费额度对个人使用足够，两分钟就能部署一份自己的。

> App 默认连接官方公共实例 `https://gw.beejz.com`。长期自用、二次分发，或者想改
> 行情源，建议部署一份自己的 —— 见下面的「方式 A / 方式 B」。

## 一键部署（推荐，不用命令行）

[![Deploy to Cloudflare](https://deploy.workers.cloudflare.com/button)](https://deploy.workers.cloudflare.com/?url=https://github.com/TNT-Likely/BeeAsset/tree/main/workers)

1. 点上面的按钮，登录 Cloudflare（没有账号就顺手注册，免费）。
2. 确认页面上的仓库名和 Worker 名（默认 `bee-gateway`），点 **Deploy**。
3. 部署完成后会得到一个地址：`https://bee-gateway.<你的子域>.workers.dev`。

Cloudflare 会把本仓库的 `workers/` 子目录复制到你自己的 GitHub 账号下，以后想改
行情源，直接改那份副本，在 Cloudflare Dashboard 里就会自动重新部署。

> 一键部署按钮只对公开仓库生效；按钮不可用时请用方式 B。

## 命令行部署（适合二次开发）

需要 Node 18+。

```bash
git clone https://github.com/TNT-Likely/BeeAsset.git
cd BeeAsset/workers
pnpm install            # 或 npm install
npx wrangler login      # 浏览器里授权一次
npx wrangler deploy
```

最后一步会输出你的地址：`https://bee-gateway.<你的子域>.workers.dev`。验证一下：

```bash
curl https://bee-gateway.<你的子域>.workers.dev/health
# {"ok":true,"name":"bee-gateway","ts":"..."}
```

## 在 App 里连接自建网关

**商店版 / GitHub Release 装的 App**：

`设置 → 数据 → 行情网关` → 粘贴地址 → 点「测试连接」确认通 →「保存并启用」。
保存后前台和后台的行情请求都立即改走你的网关，不需要重启 App；随时可以点
「恢复官方网关」切回来。

**自己从源码编译**：除了上面的设置页，也可以在编译时改默认地址：

```bash
flutter run --dart-define=BEE_QUOTE_GATEWAY=https://bee-gateway.<你的子域>.workers.dev
```

**本地调试**：`pnpm dev` 会在 `http://localhost:8787` 起一个本地 Worker。debug 构建
的 App 允许连接本机 / 模拟器上的 http 地址（Android 模拟器里本机是 `http://10.0.2.2:8787`）；
正式版出于安全只接受 `https://`。

## 进阶

### 开启边缘缓存（可选）

默认每次请求都回源。绑定一个 KV namespace 之后，行情会在 Cloudflare 边缘缓存 5 分钟、
汇率缓存 6 小时，减少对上游的压力：

```bash
npx wrangler kv namespace create BEE_QUOTE_CACHE
# 把输出里的 id 填进 wrangler.toml，并取消注释 [[kv_namespaces]] 那一段
npx wrangler deploy
```

### 绑定自己的域名（可选）

部分地区的网络访问 `*.workers.dev` 不稳定。可以绑一个自己的域名（需托管在同一个
Cloudflare 账号）：Cloudflare Dashboard → **Workers & Pages** → `bee-gateway` →
**Settings → Domains & Routes → Add → Custom Domain**。然后在 App 的行情网关设置里
填 `https://你的域名`。

**不要**把域名写进 `wrangler.toml` 的 `routes` —— 那样别人部署会失败，官方实例的
域名也是在 Dashboard 里绑的。

### 防止被刷（建议）

公开的网关容易被脚本批量调用。建议在自己的 Cloudflare 账号里，给网关所在域名的
**Security → WAF** 加一条 Rate limiting rule（按 IP 限频）。

## 接口

所有接口都是 `GET`，允许跨域（`access-control-allow-origin: *`）。

| Path | 说明 |
|------|------|
| `GET /health` | 健康检查，也是 App「测试连接」用的接口 |
| `GET /quote?symbol=NVDA&category=stock` | 单支报价 |
| `GET /search?q=AAPL&category=stock` | 搜索标的（`category` 可省略） |
| `GET /history?symbol=NVDA&category=stock&range=3mo` | 历史走势 |
| `GET /fx?base=CNY` | 汇率表（约 30 种主要货币） |
| `GET /fx-history?base=USD&target=CNY&range=3mo` | 汇率历史 |

- `category`：`stock` / `etf` / `fund` / `crypto` / `commodity` / `cash` / `other`
- `range`：`1mo` / `3mo` / `6mo` / `1y` / `2y` / `5y` / `max`（默认 `3mo`）

`/quote` 的响应：

```json
{
  "symbol": "NVDA",
  "category": "stock",
  "price": "1364.31",
  "currency": "USD",
  "dayChangePercent": "5.81",
  "fetchedAt": "2026-04-23T10:30:00.000Z",
  "source": "yahoo"
}
```

金额字段都是 **string**（App 端用 `Decimal` 解析，避免浮点精度问题）。

## 本地开发

```bash
cd workers/
pnpm install
pnpm dev               # http://localhost:8787
pnpm run typecheck     # tsc --noEmit
```

访问 <http://localhost:8787/quote?symbol=NVDA&category=stock> 即可测试。

## 源 adapter 约定

每个行情源在 `src/sources/<name>.ts` 一个文件；`src/router.ts` 按 `category` 选择
adapter 并把响应整理成 `src/shape.ts` 里的统一类型。新增数据源时：

1. 在 `src/sources/` 下加一个 adapter；
2. 在 `src/router.ts` 里接上；
3. 跑 `pnpm run typecheck`，提 PR。

## 官方实例（维护者备注）

- **Worker name**：`bee-gateway`
- **生产域名**：`https://gw.beejz.com` —— Custom Domain，在 Cloudflare Dashboard 里绑定。
  `wrangler.toml` 里故意不写 `routes`，这样官方域名不会被部署覆盖，别人也能直接部署。
- **自动部署**：Cloudflare Dashboard 的 Git 集成，推到 `main` 的 `workers/**` 改动
  会自动部署（Root directory `workers`）。
- **环境变量**：`ENV=production`、`QUOTE_CACHE_TTL=300`，没有机密。
