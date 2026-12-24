<div align="center">

<h1>蜜蜂家当（BeeAssets）</h1>

<p><strong>免费开源的多类家当管理 · 数据只存在你的手机上</strong></p>

<p>股票、ETF、基金、加密货币、商品、现金、房产……放进同一块仪表盘，照看每一份资产。</p>

<p><a href="README.md">English</a> · 简体中文</p>

<p>
  <img src="https://img.shields.io/badge/Flutter-3.27.3-02569B?logo=flutter" alt="Flutter 3.27.3"/>
  <a href="https://github.com/TNT-Likely/BeeAsset/actions/workflows/ci.yml"><img src="https://github.com/TNT-Likely/BeeAsset/actions/workflows/ci.yml/badge.svg" alt="CI"/></a>
  <a href="https://github.com/TNT-Likely/BeeAsset/releases/latest"><img src="https://img.shields.io/github/v/release/TNT-Likely/BeeAsset?label=latest&color=green" alt="Latest release"/></a>
  <img src="https://img.shields.io/badge/price-100%25%20Free-brightgreen" alt="100% Free"/>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-AGPL%20v3-blue.svg" alt="License: AGPL-3.0"/></a>
</p>

<p>
  <a href="https://apps.apple.com/app/id6763686675"><img src="https://img.shields.io/badge/App%20Store-000000?style=for-the-badge&logo=app-store&logoColor=white" alt="Download on the App Store"/></a>
  &nbsp;
  <a href="https://play.google.com/store/apps/details?id=com.tntlikely.beeassets"><img src="https://img.shields.io/badge/Google%20Play-414141?style=for-the-badge&logo=google-play&logoColor=white" alt="Get it on Google Play"/></a>
  &nbsp;
  <a href="https://github.com/TNT-Likely/BeeAsset/releases/latest"><img src="https://img.shields.io/badge/Android-APK-3DDC84?style=for-the-badge&logo=android&logoColor=white" alt="Android APK"/></a>
</p>

<p>
  <a href="https://assets.beejz.com/zh">🌐 官网</a> ·
  <a href="https://assets.beejz.com/zh/privacy">🔒 隐私政策</a> ·
  <a href="#-设计系统">🎨 设计系统</a> ·
  <a href="#-从源码构建">🛠 从源码构建</a> ·
  <a href="#-行情网关">🌐 行情网关</a> ·
  <a href="#-参与贡献">🤝 参与贡献</a>
</p>

</div>

---

## 📸 预览

| 总览 | 持仓 | 分析 |
|:---:|:---:|:---:|
| <img src="website/public/screenshots/dashboard-zh.png" width="260" alt="总览"/> | <img src="website/public/screenshots/holdings-zh.png" width="260" alt="持仓"/> | <img src="website/public/screenshots/analytics-zh.png" width="260" alt="分析"/> |

深色 / 浅色主题、5 套强调色、红涨绿跌或绿涨红跌，都可以在设置里切换。整套设计系统连同可交互的设计稿一并开源，见 [🎨 设计系统](#-设计系统)。

## ✨ 特性

- 🐝 **多类家当一个看板**：股票 / ETF / 基金 / 加密货币 / 商品（黄金、白银、原油…）/ 现金 / 其他（房产、车、收藏品），多币种持仓按你选的基准货币自动折算。
- 🔒 **本地优先**：数据存在手机上的 Drift（SQLite）数据库，SQLCipher 加密；**零账号**，没有注册登录，家当数据不会上传。
- 🚫 **零遥测**：没有崩溃上报 SDK、没有埋点、没有广告 SDK，也不需要任何密钥——App 不会向任何服务器发送你的数据和使用行为。
- 📈 **行情自动更新**：通过自带的 Cloudflare Worker 网关聚合公开行情源（Yahoo Finance、Binance、CoinGecko、东方财富等），行情只传代码，不传任何用户标识。网关可以一键部署成自己的，在 App 里切换即可使用。
- 📊 **分析**：总市值 / 累计收益 / 收益率 KPI、资产配置「目标 vs 当前」、日收益热力图、Top 持仓。
- 💾 **加密备份**：导出 AES-256-GCM 加密的备份文件，换机时导入恢复；密码只在你手里。
- 👁 **隐私细节**：一键隐藏金额、切后台时模糊遮罩、App 锁（Face ID / Touch ID / 系统密码）。
- 🔔 **本地提醒**：每日汇总、周报、持仓波动提醒，全部在设备上生成，不经过推送服务器。
- 🌏 **双语 + 主题**：简体中文 / English，深浅主题。
- 💯 **全部功能免费**：没有订阅、没有内购、没有功能限制。
- 🎨 **成套的设计系统**：暖石墨底 + 蜂蜜黄点缀，深浅双主题、5 套强调色、涨跌色与品牌色解耦；Design Token 和可交互的设计稿一并开源。

> 行情仅供参考，非交易依据。蜜蜂家当只做记录与追踪，不提供交易功能，也不构成任何投资建议。

## 📥 下载

- **iOS**：[App Store](https://apps.apple.com/app/id6763686675)（iOS 15+）
- **Android**：[Google Play](https://play.google.com/store/apps/details?id=com.tntlikely.beeassets)（Android 8+），或到 [Releases](https://github.com/TNT-Likely/BeeAsset/releases/latest) 下载 APK

## 🛠 从源码构建

环境：[Flutter 3.27.3](https://docs.flutter.dev/get-started/install)（仓库带 `.fvmrc`，推荐用 [fvm](https://fvm.app)）+ Xcode / Android Studio。

```bash
git clone https://github.com/TNT-Likely/BeeAsset.git
cd BeeAsset

fvm install          # 或：自己装好 Flutter 3.27.3
fvm flutter pub get
fvm flutter gen-l10n # 生成 lib/l10n/app_localizations*.dart（生成物不入库）
fvm flutter run
```

**不需要配置任何 key** 就能跑起来：

- 行情网关默认指向官方公共实例 `https://gw.beejz.com`。
- App 不接入任何崩溃上报 / 埋点 SDK，所以也没有需要配置的密钥。能用 `--dart-define` 覆盖的只有 URL 类配置
  （见 `lib/core/constants/env.dart`）。

提交代码前跑一遍检查：

```bash
fvm flutter analyze
fvm flutter test
```

## 🧱 技术栈

Flutter 3.27.3 · Dart 3.6.1 · Riverpod 2.5 · go_router 14 · Drift 2.20（SQLCipher）· Cloudflare Workers（TypeScript）

```text
lib/
├─ app/        # 入口、主题、路由
├─ core/       # 工具 / 常量 / 枚举（不依赖其他层）
├─ data/       # Drift schema + Repository
├─ services/   # 行情、汇率、备份、App 锁、通知、每日快照
├─ features/   # 按功能切分：dashboard / holdings / transactions / analytics / settings …
├─ widgets/    # 跨 feature 的基础组件（Bee 前缀）
└─ l10n/       # 中英 .arb
workers/       # 行情网关（Cloudflare Worker）
website/       # 官网（Astro）
design/        # 设计系统：可交互的设计稿还原（单文件 HTML）
```

分层约束、Design Token、测试约定都写在 [CLAUDE.md](CLAUDE.md) 和 [`docs/`](docs) 里；给开发者的规范以这两处为准。

## 🎨 设计系统

App 的视觉语言是一套完整的设计系统：4 级暖石墨 / 暖米白的界面层级、4 级文字层级、发丝线分割，蜂蜜黄作强调色，另有森林、薰衣草、天空、樱花 4 套强调色；涨跌色独立于品牌色，红涨绿跌和绿涨红跌随你切。

- **在线交互预览**：<https://assets.beejz.com/design/> —— 可以切换深浅主题、强调色、涨跌配色、中英文和金额隐藏，并点按体验各个页面。
- **源码**：[`design/index.html`](design/index.html)（单文件，不依赖任何外部资源，下载后直接用浏览器打开）；说明见 [`design/README.md`](design/README.md)。
- **Flutter 实装**：[`lib/theme/`](lib/theme) 里的 Token，对照文档是 [`docs/research/design-tokens.md`](docs/research/design-tokens.md)。

设计稿和代码采用同一份 AGPL-3.0 许可证，欢迎用在自己的项目里（按许可证要求开源即可）。

## 🌐 行情网关

App 不直接请求各行情源，而是走仓库里的 Cloudflare Worker（`workers/`）：统一响应格式、多源自动降级，行情源变更时 App 不用发版。

App 默认使用作者维护的公共实例，**请合理使用**；长期自用或二次分发，建议花两分钟部署一份自己的（不需要任何密钥，Cloudflare 免费额度足够个人使用）：

<div align="center">

[![Deploy to Cloudflare](https://deploy.workers.cloudflare.com/button)](https://deploy.workers.cloudflare.com/?url=https://github.com/TNT-Likely/BeeAsset/tree/main/workers)

</div>

部署完成后会得到 `https://bee-gateway.<你的子域>.workers.dev`，在 App 里填上它：
**设置 → 数据 → 行情网关** → 粘贴地址 → 测试连接 → 保存并启用。前后台的行情请求会立即改走你的网关，不需要重启。

也可以用命令行部署、开启边缘缓存或绑定自己的域名，完整教程见 [`workers/README.zh-CN.md`](workers/README.zh-CN.md)（[English](workers/README.md)）。

## 🤝 参与贡献

欢迎提 Issue 和 PR——尤其是行情源适配、翻译、UI 细节。开始前请读 [CONTRIBUTING.zh-CN.md](CONTRIBUTING.zh-CN.md)；安全问题请按 [SECURITY.zh-CN.md](SECURITY.zh-CN.md) 私下反馈。

这是业余维护的开源项目：没有商业 SLA，但会尽量及时处理崩溃和数据相关问题。

## 💝 支持作者

蜜蜂家当免费、无内购。如果它对你有帮助，欢迎请作者喝杯咖啡 ☕：

[![PayPal](https://img.shields.io/badge/PayPal-Donate-0070BA?logo=paypal&logoColor=white&style=for-the-badge)](https://paypal.me/sunxiaoyes)
[![Ko-fi](https://ko-fi.com/img/githubbutton_sm.svg)](https://ko-fi.com/sunxiao)

<details>
<summary>支付宝 / 微信二维码</summary>

| 支付宝 | 微信支付 |
|:---:|:---:|
| <img src="docs/donate/alipay.png" width="160" alt="支付宝"/> | <img src="docs/donate/wechat.png" width="160" alt="微信支付"/> |

</details>

<details>
<summary>USDT（币安 Pay / TRC20）</summary>

**币安 Pay**（币安 App 内扫码转账）：

<img src="docs/donate/binance.png" width="220" alt="币安 Pay 收款码"/>

**链上 USDT（TRC20）**——任意 TRON 钱包扫码：

地址：`TKBV69B2AoU67p3vDhnJUbMJtZ1DxuUF5C`

<img src="docs/donate/trc20.png" width="220" alt="USDT TRC20 地址二维码"/>

</details>

## 📄 许可证

Copyright (C) 2026 TNT-Likely。本项目基于 [GNU AGPL-3.0](LICENSE)（SPDX：`AGPL-3.0-only`）发布，覆盖本仓库内的全部代码：App、行情网关 `workers/` 与官网 `website/`。

你可以自由使用、修改、自部署。如果你修改了它并对外分发，或者把修改版作为网络服务提供给别人使用，就必须以相同的 AGPL-3.0 协议公开你修改后的完整源码。

## 🙏 致谢

行情数据来自 Yahoo Finance、Binance、CoinGecko、东方财富、Frankfurter（ECB 汇率）等公开接口，感谢它们持续提供数据。
