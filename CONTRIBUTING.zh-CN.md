# 参与贡献 · Contributing

[English](CONTRIBUTING.md) · 简体中文

谢谢你对蜜蜂家当感兴趣。本文只讲「怎么把改动顺利合进来」；代码规范本身在 [CLAUDE.md](CLAUDE.md)（分层、Design Token、i18n、测试、可观测性）。

## 提问题之前

- 先搜索已有的 [Issues](https://github.com/TNT-Likely/BeeAsset/issues)，避免重复。
- **行情类问题**（某只没价 / 价格不对 / 搜不到）请附上：symbol、资产类别、大概时间、截图。**不要**贴自己的持仓金额、交易名称等私人数据。
- 产品方向类的讨论（「要不要加 XX 同步」）欢迎开 Issue 聊，但请先看下面的「不做的事」。

## 开发环境

见 [README · 从源码构建](README.zh-CN.md#-从源码构建)。要点：Flutter **3.27.3**（仓库带 `.fvmrc`），`flutter pub get` 之后要 `flutter gen-l10n` 生成本地化代码；不需要任何 key。

## 提 PR 之前

```bash
fvm flutter analyze          # 必须 0 issue（CI 里 info 也会判失败）
fvm flutter test             # 全套必须绿
dart format <你改过的文件>     # 只格式化自己动过的文件
```

- **测试**：新增 / 修改 Notifier、Service、Repository 要带单测；修 bug 先补一个能复现的失败用例。
- **文案**：所有用户可见字符串走 `AppLocalizations`，`lib/l10n/app_zh.arb` 和 `app_en.arb` **同时**更新，再跑 `flutter gen-l10n`。
- **样式**：不要硬编码颜色 / 字号 / 间距，用 `context.beeColors`、`BeeSpacing`、`BeeRadius` 等 token。
- **依赖**：新增第三方包请在 PR 里说明理由；会采集数据或带追踪 SDK 的包不会被接受。
- **Commit message**：`类型(模块): 一句话`，例如 `fix(price): handle 429 from Yahoo`、`feat(holdings): add sort by day change`。

## 许可证

提交 PR 即表示你同意：你的贡献将以项目的 [AGPL-3.0](LICENSE) 许可证发布。

## 不做的事

下面这些和产品红线冲突，对应的 PR 不会被合并：

- 账号系统、手机号 / 邮箱注册
- 把用户的家当数据上传到任何服务器（行情网关只允许传 symbol）
- 订阅、内购、广告、功能付费墙
- 在源码里写入 API key / DSN / token

## 关于 Issue 的响应

这是业余维护的项目，没有固定的响应时间。崩溃、数据损坏、备份恢复失败这类问题会优先处理。

## 行为准则

友善、对事不对人。维护者保留关闭不友善或跑题讨论的权利。
