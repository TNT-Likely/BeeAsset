# Contributing

[简体中文](CONTRIBUTING.zh-CN.md) · English

Thanks for your interest in BeeAssets. This document covers how to get a change merged; the coding rules themselves live in [CLAUDE.md](CLAUDE.md) (in Chinese) — layering, design tokens, i18n, testing, observability.

## Before you open an issue

- Search the existing [issues](https://github.com/TNT-Likely/BeeAsset/issues) first to avoid duplicates.
- **Quote problems** (a symbol has no price / the price looks wrong / search can't find it): include the symbol, the asset category, the approximate time and a screenshot. **Do not** post your own holding amounts, transaction names or other private data.
- Product-direction discussions ("should we add X sync?") are welcome as issues — please read "What we don't do" below first.

## Development setup

See [README · Build from source](README.md#-build-from-source). In short: Flutter **3.27.3** (the repo ships an `.fvmrc`); run `flutter gen-l10n` after `flutter pub get` to generate the localization code. No keys are needed.

## Before you open a PR

```bash
fvm flutter analyze          # must report 0 issues (CI fails on info, too)
fvm flutter test             # the whole suite must pass
dart format <files you touched>   # format only what you changed
```

- **Tests**: new or changed Notifiers, Services and Repositories need unit tests; when fixing a bug, add a failing test that reproduces it first.
- **Copy**: every user-visible string goes through `AppLocalizations`; update `lib/l10n/app_zh.arb` and `app_en.arb` **together**, then run `flutter gen-l10n`.
- **Styling**: no hard-coded colors, font sizes or spacing — use tokens such as `context.beeColors`, `BeeSpacing`, `BeeRadius`.
- **Dependencies**: explain why in the PR when adding a third-party package; packages that collect data or ship a tracking SDK will not be accepted.
- **Commit messages**: `type(scope): one line`, e.g. `fix(price): handle 429 from Yahoo`, `feat(holdings): add sort by day change`.

## License

By submitting a PR you agree that your contribution will be released under the project's [AGPL-3.0](LICENSE) license.

## What we don't do

The following conflict with the product's red lines; PRs that add them will not be merged:

- Account systems, phone-number or email sign-up
- Uploading the user's holdings to any server (the quote gateway may only receive the symbol)
- Subscriptions, in-app purchases, ads, paywalls
- API keys / DSNs / tokens committed to source

## Issue responses

This is a spare-time project with no fixed response time. Crashes, data corruption and failed backup restores are handled first.

## Code of conduct

Be kind and criticize the code, not the person. The maintainer reserves the right to close hostile or off-topic discussions.
