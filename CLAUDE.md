# CLAUDE.md · BeeAssets 项目开发规范

> **每次进入这个项目的 Claude Code 会自动读取本文件**。规范在这里，代码里不用重复。
> 本文件的所有约束必须**严格遵守**；修改本文件需要产品主理人审核。

## 项目基本信息

- **产品名**：BeeAssets · 蜜蜂家当
- **定位**：多类家当管理（个人财富仪表盘，不做交易 / 不做投顾）
- **技术栈**：Flutter 3.27.3 + Dart 3.6.1
- **平台**：iOS 15+ / Android 8+（Flutter 一份代码双端发布）
- **主理人**：@tntlikely（sunxiaoyes@outlook.com）
- **Bundle ID / Package**：`com.tntlikely.beeassets`
- **官网**：`https://assets.beejz.com`（蜜蜂家族主域 `beejz.com` 子域;行情网关同主域 `gw.beejz.com`)
- **商业模式**：**免费开源**（2026-12 起；应用内无订阅、无内购、无功能门禁，详见 § 商业模式）
- **许可证**：GNU **AGPL-3.0**，SPDX `AGPL-3.0-only`（见 `LICENSE`，覆盖仓库内全部代码）
- **品牌家族**：蜜蜂系列（与蜜蜂记账 / BeeCount 共享 `com.tntlikely.*` 前缀）

## 产品核心约束（合规红线）

### 禁用词汇

以下词汇**绝对不能出现在 UI / 商店描述 / 营销文案**（Apple / Google 金融类审核敏感）：

- ❌ 投顾 / 投资建议 / 推荐买入 / 理财规划
- ❌ 收益保障 / 稳赚 / 跑赢大盘 / 绝对收益
- ❌ 智能荐股 / 量化策略
- ✅ 用替代：记账 / 追踪 / 管理 / 照看 / 查看

### 数据合规

- **本项目零账号、本地优先**：数据存在设备 Drift 加密数据库；不上传任何用户数据
- 首次启动欢迎页必须告知"数据存在你的手机上，我们看不到"
- 每个家当详情页底部必须有"行情仅供参考，非交易依据"声明
- 个人信息处理清单（`PrivacyInfo.xcprivacy` + Google Data Safety）：**不收集任何个人信息**

---

## 架构约束

完整架构见 [`docs/research/architecture.md`](docs/research/architecture.md)。以下是**必遵守**的核心：

### 目录结构（严格遵守）

```text
lib/
├─ app/          # 入口 + 主题 + 路由
├─ core/        # 工具 / 常量 / 枚举 / 异常（不依赖其他层）
├─ data/        # Drift schemas + repositories（不依赖 features/services）
├─ services/     # 业务服务（price/backup/applock/notifications/snapshot）
├─ features/   # 按功能切分，每个 feature 独立自包含
│  └─ <name>/{presentation/{pages,widgets},providers}/
├─ widgets/    # 跨 feature 复用的基础组件（Bee 前缀）
└─ l10n/       # .arb 文件
```

### 分层依赖方向（单向，不可逆）

```text
features  ──► services, data/repositories, widgets, core
services  ──► data, core
data       ──► core
core       ──► （无依赖）
widgets    ──► core
```

反向依赖（如 core import features）= 代码异味，CI 会报错。

### 存储层

- **用 Drift**（SQLite + 类型安全），不用 Isar / ObjectBox / Hive
- 所有 CRUD **必须通过 Repository**，不能在 UI 层直接 `db.select(...)`
- 金额字段用 `String`（`Decimal` 的字符串表示），**禁止用 double**（精度损失）
- 加密：SQLCipher（`PRAGMA key`）；密钥存 `flutter_secure_storage`
- 备份导出在 Repository 层做二次 AES-GCM 加密

### 状态管理

- **Riverpod 2.5.1 · code generation 风格**（`@riverpod` 注解 + `build_runner`）
- Provider 命名：`xxxProvider` / `xxxNotifierProvider`
- 默认 `autoDispose`；常驻 Provider 明确加 `@Riverpod(keepAlive: true)`
- **禁止**用 `StatefulWidget` 放业务状态（只放 UI 本地状态，如动画、文本框焦点）
- UI 构建期用 `ref.watch`，事件回调用 `ref.read`

### 商业模式（免费开源）

> 2026-12 起生效。原「RevenueCat 订阅 + Pro 付费墙」方案整体下线，相关代码已删除。

- 应用内**不接任何支付**：不引入 RevenueCat / `in_app_purchase` / 内购 / 打赏 SDK
- 所有功能对所有用户免费开放：**禁止**新增功能门禁、付费墙、持仓数量上限
  （原 Pro 权益——无限持仓、高级分析、加密备份导入导出、App 锁——已全部开放）
- 自愿赞助入口（如 GitHub Sponsors）只放 README / 官网，**不放进 App 内**
- 许可证为 **AGPL-3.0**：修改后分发、或以网络服务形式提供，都必须以同协议公开完整源码
- 调整商业模式属于产品决策，**先问主理人**，不要自作主张

### 行情网关

- 网关地址有两个来源：官方默认 `Env.quoteGatewayBaseUrl`，以及用户在「设置 → 行情网关」里
  填的自建 Worker（`AppSettings.quoteGatewayUrl`）
- **所有行情 / 汇率请求必须经过 `priceServiceProvider`**。它 watch 了
  `effectiveQuoteGatewayUrlProvider`，用户切换网关后会自动重建；**禁止**在新代码里直接读
  `Env.quoteGatewayBaseUrl` 去发请求 —— 那会绕开用户的设置
- 没有 Riverpod 的地方（后台 isolate）用 `effectiveGatewayUrl(...)` 算地址，规则和前台一致
- `workers/wrangler.toml` **不要写 `routes` / `route`**：官方域名在 Cloudflare Dashboard 绑定，
  写进配置会让自建的人部署失败

### 路由

- **用 go_router**（14.x），**禁止** `Navigator.push` / `Navigator.pop`
- 路由路径 / 名称常量集中在 `lib/app/router/routes.dart`

---

## UI 开发规范（严格）

### Design Token 系统

**核心原则**：**严禁**硬编码颜色、字号、圆角、间距。

#### ❌ 禁止

```dart
Container(color: const Color(0xFFF7C23B))       // ❌ 硬编码颜色
Container(color: Colors.amber)                   // ❌ Material 原色
Text('Hi', style: TextStyle(fontSize: 16))      // ❌ 硬编码字号
Padding(padding: EdgeInsets.all(12))            // ❌ 硬编码间距
BorderRadius.circular(8)                         // ❌ 硬编码圆角
```

#### ✅ 正确

```dart
Container(color: context.beeColors.honey)                    // ✅
Text('Hi', style: BeeTypography.bodyMedium(context))         // ✅
Padding(padding: EdgeInsets.all(BeeSpacing.md))              // ✅
BorderRadius.circular(BeeRadius.r2)                          // ✅
```

完整 token 清单：[`docs/research/design-tokens.md`](docs/research/design-tokens.md)

**例外**：`lib/theme/` 下的源头文件（token 定义处）可以用原值。其他任何文件都不行。

### 动画规范

- 统一用 `BeeMotion.ease` / `BeeMotion.easeOut` 曲线（不用 `Curves.easeIn` 之类）
- 时长常量：`BeeMotion.fast` (150ms) / `normal` (250ms) / `slow` (400ms)

### 深色模式

- 每个屏必须支持深/浅双主题，golden test 都要跑
- 从 `Theme.of(context).brightness` 读当前模式，**不要**单独判断

### 短通知 / Toast

**核心原则**：**禁止**业务代码直接调 `ScaffoldMessenger.showSnackBar`，**必须**走 `BeeToast`。

#### ❌ 禁止

```dart
ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(content: Text('已添加')),                         // ❌ 散落样式，深浅主题容易飞
);
```

#### ✅ 正确

```dart
BeeToast.success(context, l10n.addAssetSubmitSuccess);      // ✅ success / error / warning 语义色
BeeToast.error(context, l10n.commonErrorTitle);
BeeToast.show(context, msg,
  kind: BeeToastKind.warning,
  actionLabel: l10n.commonRetry, onAction: retry);         // ✅ 带 action 的完整形态
```

**例外**：`lib/widgets/bee_toast.dart` 源头文件内部可以调 SnackBar。

**Grep 检测**：`grep -rn "ScaffoldMessenger" lib/features/` 应只命中 BeeToast 源文件之外 0 处。

---

## 国际化 (i18n) 规范

- 用 `flutter gen-l10n`（`l10n.yaml` 配置，arb 在 `lib/l10n/`）
- **所有用户可见文案**必须走 `AppLocalizations.of(context)!.xxx`
- **禁止**在 UI 层硬编码中英文字符串
- 新增文案：同时更新 `app_zh.arb` + `app_en.arb`
- key 命名：`camelCase`，按 feature 分组（`dashboardTotalAsset`、`settingsOpenSource`）
- 繁体中文 (`app_zh_TW.arb`) 由 i18n-translator agent 自动翻译

**Grep 检测**：新代码前跑 `grep -nE "Text\('[\u4e00-\u9fa5]|Text\('[A-Z][a-z]+' lib/features/`，发现硬编码立刻抽取。

---

## 命名规范

### 文件

- 小写下划线：`app_theme.dart` / `notification_service.dart`
- 测试文件：镜像源码结构 + `_test.dart` 后缀

### 类

- Dart 驼峰：`AppDatabase` / `HoldingsNotifier` / `PriceService`
- **设计系统组件**：以 `Bee` 前缀（`BeeButton` / `BeeCard` / `BeeSparkline`）
- **业务组件**：不加前缀（`DashboardTotalCard` / `HoldingTile`）

### Provider

- Notifier 类：`XxxNotifier extends _$XxxNotifier`
- Provider 生成名：`xxxNotifierProvider` / `xxxProvider`
- 方法：动词化（`addAsset` / `toggleFilter` / `refreshAll`）

### 环境变量 / 常量

- 环境变量用 `BEE_` 前缀：`BEE_QUOTE_GATEWAY` / `BEE_REPO_URL` / `BEE_WEBSITE_URL`
- `--dart-define` 只用来覆盖**公开的 URL 类配置**；项目不需要任何密钥 / Token，源码里不得出现

### Git Commit

- 风格：简短 + 模块前缀（`feat(holdings): add category filter` / `fix(price): handle 429 from Yahoo`）
- **禁止**提交 `.env` / API key / 签名文件

---

## 测试要求

### 覆盖率目标（CI 硬门槛）

| 层 | 最低覆盖率 |
|---|---|
| `lib/services/` | ≥ 80% |
| `lib/data/repositories/` | ≥ 80% |
| `lib/features/*/providers/` | ≥ 60% |
| `lib/widgets/` (golden) | 关键组件必须 |
| 总体 | ≥ 60% |

### 新增代码必须伴随测试

- 新增 Service / Repository / Notifier → **必须**在 `test/unit/` 下有对应测试
- 新增 Widget → 如果有条件分支（loading/error/empty），**必须** golden test
- 修 bug → **必须**先加一个失败的测试复现，再修

### PriceService 是高危模块

- **必须**用 fixture（`test/fixtures/price_sources/`）做 contract 测试
- **必须**覆盖至少 10 种失败分支（限流 / 格式变 / 超时 / ...）
- 真实 API 变更时，跑 `price-fixture-refresher` agent 重录 fixture

详见 [`docs/research/testing.md`](docs/research/testing.md)。

---

## 可用的 Project Agent（`.claude/agents/`）

这个项目有 6 个专职 agent。用对场景可大幅提效：

| Agent | 触发场景 | 调用说明 |
|---|---|---|
| `dart-analyzer` | 改完代码跑静态分析 + 格式化 | "跑下分析" |
| `theme-guard` | 检查硬编码颜色/字号/间距 | "查下主题规范" |
| `i18n-extractor` | 抽取硬编码中英文到 .arb | "抽取 i18n" |
| `test-writer` | 扫缺失单测 / 生成单测骨架 / 覆盖率 | "给 XxxService 写单测" |
| `price-fixture-refresher` | 重录真实行情 API 响应 | "更新 NVDA fixture" |
| `pr-pre-check` | PR 合入前综合检查（调用以上 5 个） | "提交前检查" |

**Claude 自己的行为**：
- 每次大改动（> 50 行 Dart 代码）后，主动建议跑 `dart-analyzer`
- 新增 service / repository 时，主动建议跑 `test-writer`
- 合并前主动建议跑 `pr-pre-check`

---

## 可观测性（零遥测）

> 2026-12 起：项目**不接入任何崩溃上报 / 埋点 SDK**。曾经接过的 Sentry（crash 监控）与
> PostHog（漏斗埋点）已连同 `lib/services/analytics/` 整体删除；当年的接入文档只留在私有归档仓库。

### 硬约束

- **禁止**引入 Sentry / PostHog / Firebase Analytics / Crashlytics 或任何会上报设备信息、
  崩溃、事件的 SDK——这是「零账号、不上传任何用户数据」承诺的一部分，也是开源后的卖点
- **禁止**自建上报通道（往任何服务器发崩溃 / 统计）。行情网关只收 `symbol`
- 本地通知**不做**「是否由通知点进来」的归因（`consumeLaunchKind` / `AppOpenSource`
  已删除，别为了「以后可能要用」加回来）
- 想恢复可观测性属于产品决策，**先问主理人**

### 没有崩溃监控之后怎么排查

- 线上问题靠用户反馈：设置页「帮助与反馈」弹出邮箱（`Env.supportEmail`）
- 本地排查用 debug 菜单（`lib/core/debug/`，仅 `kDebugMode`）：灌演示数据、清库、
  试发各类通知、查行情缓存
- **异常处理**：没有 SDK 兜底了。关键路径（备份导出 / 导入、落库、行情解析）的
  `try/catch` 至少在 `kDebugMode` 下 `debugPrint`，并向用户给出可理解的错误提示
  （`BeeToast`）；不要静默吞掉关键路径异常

---

## 合规与安全

### 绝不能做

- ❌ 自建账号系统（邮箱 / 手机号注册）
- ❌ 收集任何个人信息（name / email / 设备号）
- ❌ 把用户数据传到任何服务器（行情网关只能传 `symbol`，不能传用户标识）
- ❌ 在前端代码里硬编码 API Key / Secret
- ❌ 引入任何崩溃上报 / 埋点 / 追踪 SDK，或自建上报通道（见 § 可观测性）
- ❌ Face ID 失败后 fallback 到可破解的 PIN（只能 fallback 到系统密码）

### 必须做

- ✅ 所有 API Key 通过 `--dart-define` 注入，或从 Cloudflare Workers 中转
- ✅ Drift DB 必须 SQLCipher 加密
- ✅ 备份文件必须 AES-GCM 二次加密
- ✅ 新功能对所有用户开放（不设门禁 / 付费墙）

---

## 流程规范

### 新功能开发流程（每个 feature）

1. 写/更新 `features/<name>/` 下 Notifier + page + widget 骨架
2. 在 `test/unit/` 下先写**失败的测试**（TDD）
3. 实装业务逻辑，测试转绿
4. 跑 `dart-analyzer` 消灭所有 warning
5. 跑 `theme-guard` 检查 UI 规范
6. 跑 `i18n-extractor` 抽取硬编码文案
7. 跑 `flutter test` 整体绿
8. Git commit，进 PR
9. PR 合入主干前跑 `pr-pre-check`

### Commit 前的 Agent 检查矩阵

不是每次都全跑。按变更类型选：

| 变更类型 | dart-analyzer | theme-guard | i18n-extractor | test-writer |
|---|---|---|---|---|
| `theme/` token 源头 | ✅ | ⏸️（源头豁免） | ⏸️ | ⏸️ |
| `widgets/` 新建 | ✅ | ✅ | ⏸️（无文案） | ⏸️ |
| `features/` 新 UI 页 | ✅ | ✅ | ✅ | ⏸️ |
| `services/` / `repositories/` | ✅ | ⏸️ | ⏸️ | ✅ |
| 修 bug / 小改 | ✅ | 视情况 | 视情况 | ✅（补失败用例） |
| 合主干前的 PR | **`pr-pre-check`** 全跑一遍 |

### 遇到问题时

- 不确定产品决策 → 先问主理人（产品规划文档只在私有归档仓库）
- 不确定架构 → 查 `docs/research/architecture.md`
- 不确定商业模式 → 免费开源、应用内无付费（见本文 § 商业模式）
- 不确定品牌 / 文案 → 以 `README.md`（英文）/ `README.zh-CN.md`（中文）与 `website/` 的现行文案为准
- 不确定测试方式 → 查 `docs/research/testing.md`
- 上面都没答案 → 先问主理人，不要自作主张

---

## 版本与平台

- Flutter 固定 **3.27.3**（通过 fvm；`.fvmrc` 或项目根 `.fvm/` 配置）
- 发布版本号：语义化 `MAJOR.MINOR.PATCH`（首发 `0.1.0` → `1.0.0`）
- Android minSdkVersion: 26（覆盖 Android 8+）
- iOS Deployment Target: 15.0
- **禁止**升级 Flutter 到 3.28+，除非 BeeCount 先迁移成功

---

## 重要文档索引

```text
docs/
└─ research/
   ├─ design-tokens.md    色彩/字体/圆角 Flutter 实装
   ├─ architecture.md     架构蓝图（Drift / Riverpod / go_router）
   └─ testing.md          测试策略（unit/widget/integration/contract）

design/                   可交互的设计系统还原稿（index.html，中英双语）
workers/                  行情网关（Cloudflare Worker）+ 自部署教程
website/                  官网（Astro）
README.md / README.zh-CN.md  项目介绍、功能、构建方式、许可证（仓库默认英文，中文版带 .zh-CN 后缀）
```

**产品规划与内部文档不随公开仓库发布**，只保留在维护者的私有归档仓库里，包括：产品规格与
路线图、定价与订阅方案、商店审核记录与发版步骤、品牌与文案工作稿、留存实验方案、
已移除的 Sentry / PostHog 接入文档。原因不只是隐私——**商店审核员会读公开仓库**，
内部的风险应对、文案策略这类内容不要出现在这里。需要查时去归档仓库看，
不要把那些内容复制回本仓库；对外文案以 `README.md` / `README.zh-CN.md` 和 `website/` 的现行版本为准。

---

## 本文档的维护

- 改产品定位 / 技术栈 / 商业模式 / 品牌 → **必须** commit 并标注 `[CLAUDE.md]`
- 新增或移除 agent → 必须更新本文档 § "可用的 Project Agent"
- 每次 MVP 大版本（V1/V2/V3）发布后，审阅一次本文档

---

**最后**：这份文档定义「什么**不能**做」。Claude 面对不确定时，**先查这里，再查 docs/，最后问主理人**。不要凭记忆或感觉就改代码。
