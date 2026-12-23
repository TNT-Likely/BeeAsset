<!-- BeeAssets design system — re-created from the shipped Flutter code. AGPL-3.0-only, Copyright (C) 2026 TNT-Likely. -->

# 蜜蜂家当 · 开源设计资料 / BeeAssets Design Artefact

> 本目录是**蜜蜂家当（BeeAssets）的开源设计资料**：设计令牌、组件规范与一个可交互的
> 手机原型。App 最早的设计文件（Figma / HTML 导出）已经佚失，因此这里的一切都是**依据已发布的
> Flutter 代码逐项复刻**的——尺寸、颜色、间距、圆角与文案都取自仓库源码，示例数据来自 Debug
> 演示数据集（`lib/core/debug/debug_seeder.dart`）。
>
> This folder is the open-source design artefact of BeeAssets: the design
> tokens, the component reference and an interactive phone prototype. The original design files
> are lost, so everything here was re-created from the shipped Flutter code — every size, colour,
> spacing, radius and string comes from the repository, and the sample figures come from the debug
> demo dataset (`lib/core/debug/debug_seeder.dart`).

## 文件 / Files

| 文件 | 内容 |
|---|---|
| `index.html` | 单文件设计规范页：令牌面板 · 组件规范 · 可交互原型（五个标签页、家当详情、添加家当四步、锁屏、引导、行情网关、用户协议与隐私、帮助与反馈对话框及其余设置子页）。所有 CSS / JS 内联，零外部请求，可直接双击打开。 |
| `social-preview.html` | GitHub 社交预览卡（1280 × 640，1× 与 2× 截图都清晰）。 |
| `LICENSE-MATERIAL-ICONS` | 内联图标的许可声明（Material Design Icons，Apache-2.0）。 |
| `README.md` | 本文件。 |

## 如何打开 / How to open

- **本地**：直接用浏览器打开 `index.html`（`file://` 即可，无需任何服务器或构建）。
- **线上**：`https://assets.beejz.com/design/`（官网部署的副本，与本目录内容一致）。
- **Open locally**: just open `index.html` in a browser — no server, no build step. The website
  also serves a copy at `https://assets.beejz.com/design/`.

## 与 Flutter 源码的对应关系 / Where every value comes from

| 页面内容 | 来源（本仓库） |
|---|---|
| 颜色 token（4 层表面、4 层文字、描边、蜂蜜色阶、5 套主色调、涨跌色解耦说明） | `lib/theme/app_colors.dart` · `lib/theme/bee_color_tokens.dart` · `lib/theme/accent_palettes.dart` · `lib/theme/price_color_scheme.dart` |
| 字体层级（含沿用 Material 3 默认值的三级） | `lib/theme/app_theme.dart` 的 `_textTheme` |
| 间距 / 圆角 / 线宽 / 图标尺寸 / 动效 | `lib/theme/app_colors.dart`（`BeeSpacing` · `BeeRadius` · `BeeStroke` · `BeeIconSize` · `BeeMotion`） |
| 组件规范（按钮、卡片、环图、走势线、KPI、数字键盘、PIN、资产标识、空状态、开关、Toast、设置行、分段控件、芯片、标识） | `lib/widgets/`（`bee_button.dart` · `bee_card.dart` · `bee_donut.dart` · `bee_sparkline.dart` · `bee_numpad.dart` · `pin_entry_pad.dart` · `asset_glyph.dart` · `bee_empty_state.dart` · `bee_toast.dart` · `settings_tile.dart` · …）与页面内复用的样式 |
| 原型各屏（总览 / 持仓 / 流水 / 分析 / 设置 / 详情 / 添加 / 锁屏 / 引导 / 子页） | `lib/features/*/presentation/` |
| 行情网关页的地址校验（补协议、去接口后缀、只收 https）与展示用的短主机名 | `lib/core/utils/gateway_url.dart`（`normalizeGatewayUrl` · `gatewayDisplayHost`） |
| 全部用户可见文案（中 / 英） | `lib/l10n/app_zh.arb` · `lib/l10n/app_en.arb` |
| 演示数据（11 条资产与 13 笔流水、金额与比例） | `lib/core/debug/debug_seeder.dart`（现价为演示行情） |
| 图标 | Material Icons：轮廓取自 [Material Design Icons](https://github.com/google/material-design-icons)（App 用的圆角变体取自同一套的 rounded 版），内联为 SVG；许可见 `LICENSE-MATERIAL-ICONS` |

图表均为 JS 生成的内联 SVG：主走势图与详情折线复刻了 `fl_chart` 0.68 的曲线算法
（`curveSmoothness 0.35` + `preventCurveOverShooting`）、虚线网格与日期标签分布；环图匹配
`bee_donut.dart`（12 点起、顺时针、平头端点、无间隙）；热力图为平顶六边形 6 列 × 5 行，
奇数列下移半行，强度映射 `_HoneycombPainter` 的 alpha 规则。

## 保持同步 / Keeping it in sync

- **改 token 时**：`lib/theme/` 的取值同时出现在 `index.html` 的两处——CSS 变量（`html[data-theme=…]`、
  `html[data-accent=…]`）与 JS 常量 `TOK`（令牌面板的数据源）。两边一起改，令牌面板就会自动展示新值。
- **改文案时**：`.arb` 的键对应 `index.html` 里的 `L` 常量（键名一致）。新增文案时补进 `L` 即可。
- **改组件时**：组件面板与原型共用同一套 CSS class（`.btn`、`.bcard`、`.chip`、`.glyph`、`.sw`…），
  改一处两端同时生效。
- **改演示数据时**：`SEED` / `SEED_TX` 与 seeder 的字段一一对应（qty / cost 与 seeder 完全一致；
  `price` / `day` 是演示行情，可任意替换）。
- 建议把本目录纳入 PR 检查：改了 `lib/theme/`、`lib/widgets/` 或 `.arb` 时顺手核对对应条目。

## 原型的交互 / What you can do in the prototype

- 顶部控制条：深 / 浅色、5 套主色调、涨跌配色（跟随语言 / 红涨 / 绿涨）、中文 / English、隐藏金额，
  全部实时作用于原型与说明文字，并保存在 `localStorage`（仅本页）。
- 深链参数：`?theme=dark|light|system&accent=honey|green|violet|blue|pink&scheme=follow|red|green&lang=zh|en|system&hide=1&screen=…&symbol=…&cat=…&step=1..4&view=face|pin&range=w1..all&period=month|year|all&dlg=help`
  （例如 `index.html?screen=lock&view=pin&lang=en&theme=light`）。
- 设置页的「帮助与反馈」会弹出邮箱对话框：点邮箱卡或「复制邮箱」把地址复制到剪贴板（失败时如实提示），
  「打开邮件 app」交给系统的 `mailto:`。深链 `?screen=settings&dlg=help` 可直接打开它。
  「用户协议与隐私」是 App 内的一页（深链 `?screen=legal`），点「用户协议」「隐私政策」在新标签页打开官网对应页面，
  地址按当前语言决定是否带 `/zh`。
- 锁屏演示 PIN：**2580**；输错会抖动并提示。锁屏点圆形按钮会模拟一次 Face ID。
- 持仓与流水支持左滑删除（带确认对话框）；添加家当四步流程、选择面板、日历、新增交易表单均可操作。
- 行情网关：输入地址 →「测试连接」显示模拟耗时 →「保存并启用」回到设置页（行内副标题变为自建网关，并多出
  「恢复官方网关」）。地址按 App 的规则归一化；含空格或非 ASCII 字符会提示无法识别。
- 行情网关的深链状态：`screen=gateway`（官方网关）；`screen=gateway&gw=self&gwurl=<自建地址>`（已保存且测通）；
  `screen=gateway&gw=invalid`（地址无法识别）；`gwtest=timeout|connection|certificate|status|body` 显示对应的失败原因。

## 已知的刻意取舍 / Known deviations

- 原型里的现金类资产按 App 的实际逻辑展示（市值缺省回退成本、汇率折算加 `≈` 副行），现价为演示值。
- 锁屏切到 PIN 视图时会隐藏上方的家当摘要卡，只保留标识、字标与标语。
- 行情网关页不含任何网关地址：官方网关的主机名 App 本身不展示，自建地址由访客键入或经 `gwurl` 传入；
  「这个地址已经在用了」只与已保存的自建地址比较。
- 设置行副标题里的网址在「/」后允许折行（补了 `<wbr>`）。Flutter 的断行规则本来允许，浏览器默认不允许，
  不补的话同一个网址在两边的折行位置不同。
- 基准货币可在 CNY / USD / HKD 间切换（演示数据只含这三种汇率）。
- 页面里唯一的外链是 GitHub 仓库（含 `workers/` 自建教程）与官网；测试连接是模拟结果，不会发起任何请求。

## 许可证 / Licence

与仓库一致：**GNU AGPL-3.0-only**（见根目录 `LICENSE`）。网站 `/design/` 服务的是本目录的副本。
Licensed the same as the repository: **GNU AGPL-3.0-only**. The website serves a copy of this
folder at `/design/`.
