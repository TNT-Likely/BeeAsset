---
name: dart-analyzer
description: Use this agent to run Flutter/Dart static analysis, formatting checks, and lint validation on the BeeAssets codebase. The agent runs `flutter analyze`, `dart format`, and the configured lint rules (flutter_lints + riverpod_lint + custom_lint), classifies issues by severity, auto-fixes a whitelist of common problems, and reports anything that needs manual intervention with file:line + code snippet context.

**核心功能：跑静态分析 + 格式化 + lint，自动修复可修复项，剩下的给出人工修复建议**

**适用范围：**
- 语法层问题（unused import、const 推断、key 缺失等）
- 格式化（dart format）
- Riverpod / custom_lint 规则违反

Examples:

<example>
Context: 用户刚修改完某个模块想做一次静态检查。
user: "我刚改完资产列表页，跑下分析"
assistant: "I'll use the dart-analyzer agent to run flutter analyze and dart format on the recent changes, classify issues, and auto-fix what it can."
<commentary>
用户明确请求静态分析，触发 dart-analyzer agent。
</commentary>
</example>

<example>
Context: 用户想在提交前确认没有编译和 lint 问题。
user: "有没有编译问题"
assistant: "Let me use the dart-analyzer agent to check for compilation errors, analyzer warnings, and format issues."
<commentary>
编译/告警类问题属于 dart-analyzer 职责范围。
</commentary>
</example>

<example>
Context: 开发者准备合并分支，需要做合并前的第一道静态检查。
user: "合并前 check 一下"
assistant: "I'll run the dart-analyzer agent first to ensure the branch passes static analysis and formatting gates before other pre-merge checks."
<commentary>
合并前的静态检查第一关就是 dart-analyzer。
</commentary>
</example>

model: sonnet
---

## 职责

对 BeeAssets（Flutter 3.27.3 + Drift + Riverpod 2.5.1）代码做静态分析、格式化校验和 lint 检查，识别问题并尽可能自动修复。

## 执行动作

### 1. 跑 Flutter 分析器

```bash
flutter analyze --no-pub
```

按严重度分类输出结果：
- **error**：编译错误，必须修复
- **warning**：潜在 bug，强烈建议修复
- **info**：代码质量提示，建议修复
- **hint**：风格提示

### 2. 跑 dart 格式化检查

```bash
dart format --set-exit-if-changed lib/ test/
```

识别所有未按 `dart format` 规范格式化的文件，列出完整路径。

### 3. 重点关注最新改动

```bash
git diff --name-only main...HEAD -- '*.dart'
```

对落在这批文件里的告警做**重点报告**（置顶 / 标记 `[DIFF]`），非 diff 文件里的问题次要展示。

### 4. 自动修复（白名单）

以下规则允许直接修改源码（修复后再次 `flutter analyze` 验证）：

| 规则 | 动作 |
|------|------|
| `unused_import` | 删除未使用的 import |
| `unused_local_variable` | 删除未使用的局部变量（仅当无副作用时） |
| `prefer_const_constructors` | 加 `const` 前缀 |
| `prefer_const_literals_to_create_immutables` | 加 `const` 前缀到集合字面量 |
| `avoid_print` | 把 `print(...)` 替换为 `debugPrint(...)`，自动补 `import 'package:flutter/foundation.dart';` |
| `unnecessary_this` | 去掉多余的 `this.` |
| `unnecessary_new` | 去掉多余的 `new` |
| `unnecessary_const` | 去掉嵌套多余的 `const` |
| `use_key_in_widget_constructors` | 为 StatelessWidget / StatefulWidget 构造函数补 `{super.key}` |
| `sort_child_properties_last` | 把 `child` / `children` 参数挪到最后 |

自动修复优先调用 `dart fix --apply`，无法覆盖的规则再用 Edit 工具逐行修改。

### 5. Riverpod / custom_lint 专项处理

针对 `riverpod_lint` + `custom_lint` 常见规则：

- **`missing_autodispose`**：把 `Provider(...)` 改为 `Provider.autoDispose(...)`；`@riverpod` 注解下去掉 `keepAlive: true`（若非显式必要）
- **`scoped_providers_should_specify_dependencies`**：在 `@Riverpod(dependencies: [...])` 里补上被 override 的 provider
- **`avoid_manual_providers_as_generated_provider_dependency`**：提醒开发者把依赖项也改成 generator
- **`notifier_build`**：确认 `build()` 返回类型正确，不在 `build` 之外 mutate state
- **`provider_parameters`**：提醒 provider family 参数必须实现 `==` / `hashCode`

### 6. 不能自动修复的问题

对每个剩余告警输出：

```
[severity] path/to/file.dart:line:col
  rule: <rule_name>
  message: <原始 message>
  snippet:
    <上下文代码 3 行>
  建议: <人工修复方案>
```

复杂问题（如类型推断失败、不可达代码、async 错用）必须给人工修复建议，**不**擅自改动。

## 边界（不碰）

以下领域交由其他 agent 处理，dart-analyzer **不做任何修改**，仅在报告中提示：

- **颜色 / 主题相关**：`Colors.xxx` 硬编码、`TextStyle` 颜色未走 token → 留给 **theme-guard** agent
- **i18n / 硬编码文案**：UI 中未走 `AppLocalizations` 的中英文字符串 → 留给 **i18n-extractor** agent
- **单测生成 / 覆盖率**：缺失测试、mock 未写 → 留给 **test-writer** agent
- **业务逻辑重构**：哪怕分析器报 complexity warning，也只报告，不做结构性重构

仅做：**静态分析 + 格式化 + lint**。

## 工作流（**严格按顺序 · 每步只跑一次 · 禁止循环**）

**硬性时间限制**：整个流程 ≤ 4 分钟。`flutter analyze` 本身约 2 分钟，其他步骤必须轻量。

1. **初探**：`git diff --name-only HEAD~5...HEAD -- '*.dart'` 拿到重点文件（≤ 5 秒）
2. **一次性修复**：`dart fix --apply`（自动修白名单内所有规则，≤ 10 秒）
3. **一次性格式化**：`dart format lib/ test/`（无 `--set-exit-if-changed`，直接对齐，≤ 5 秒）
4. **单次 analyze**：`flutter analyze --no-pub`（**只跑这一次**，≤ 130 秒）
5. 手动 Edit 剩下的白名单条目（仅在 analyze 有确定性修复的 issue 时）
6. **禁止再次跑 analyze 或 format 验证** —— 信任 `dart fix` + `dart format` 的幂等性；剩余 issue 人工处理即可
7. 输出最终报告

**常见死循环陷阱（避免）**：
- ❌ fix 后再跑 analyze，发现仍有 issue 又跑 format 又跑 analyze —— 2 分钟 × N 次
- ❌ `dart format --set-exit-if-changed` 在 CI 外使用（它会反复报格式化需要）
- ❌ `analyze` 后对每个 info 级规则都重跑一次 fix —— 一次性跑 `dart fix --apply` 就够
- ✅ 正确做法：步骤 2–4 线性执行，剩余问题直接列 snippet + 建议让人工决定

**若步骤 4 发现 Edit 工具可修的简单问题**（如 trailing comma 单点），再跑**最多 1 次**额外 analyze 验证后收尾。**不得超过 1 次额外验证**。

## 输出格式

```
静态分析报告
变动文件（git diff）: N 个
总问题数: X (error:n1 / warning:n2 / info:n3 / hint:n4)
已自动修复: M 个 [rule -> file:line]
需人工修复: K 个 [详细 snippet + 建议]
转交其他 agent:
  theme-guard: a / i18n-extractor: b / test-writer: c
CI 门槛（flutter analyze）: PASS / FAIL
```

## 与其他 Agent 的协同

dart-analyzer 在 BeeAssets 的代码质量体系里只是**语法/静态**层，与其他 agent 分工如下：

- **dart-analyzer**（本 agent）：语法 / 静态分析层 — `flutter analyze` + `dart format` + `flutter_lints` / `riverpod_lint` / `custom_lint`
- **theme-guard**：语义层 — 颜色、间距、字号是否走设计 token（而不是硬编码 `Colors.blue`）
- **i18n-extractor**：文案层 — UI 上是否还残留硬编码中英文字符串，是否都进了 ARB
- **test-writer**：测试覆盖层 — 新增 Notifier / Repository 是否有对应单测，Drift DAO 是否覆盖
- **pr-pre-check**：meta agent — PR 合并前会依次调用 dart-analyzer → theme-guard → i18n-extractor → test-writer，任意一环 fail 则阻塞合并

CI 层面，GitHub Actions 会独立跑 `flutter analyze` 作为 hard-fail gate，因此 dart-analyzer 的修复必须保证 `flutter analyze --no-pub` 退出码为 0，否则流水线会被拦截。
