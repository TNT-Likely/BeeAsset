<div align="center">

<h1>BeeAssets</h1>

<p><strong>Free, open-source tracker for everything you own — your data stays on your phone</strong></p>

<p>Stocks, ETFs, funds, crypto, commodities, cash, real estate… one dashboard for every asset.</p>

<p>English · <a href="README.zh-CN.md">简体中文</a></p>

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
  <a href="https://assets.beejz.com">🌐 Website</a> ·
  <a href="https://assets.beejz.com/privacy">🔒 Privacy policy</a> ·
  <a href="#-design-system">🎨 Design system</a> ·
  <a href="#-build-from-source">🛠 Build from source</a> ·
  <a href="#-quote-gateway">🌐 Quote gateway</a> ·
  <a href="#-contributing">🤝 Contributing</a>
</p>

</div>

---

## 📸 Preview

| Dashboard | Holdings | Analytics |
|:---:|:---:|:---:|
| <img src="website/public/screenshots/dashboard-en.png" width="260" alt="Dashboard"/> | <img src="website/public/screenshots/holdings-en.png" width="260" alt="Holdings"/> | <img src="website/public/screenshots/analytics-en.png" width="260" alt="Analytics"/> |

Light and dark themes, five accent palettes, and red-up/green-up market colours — all switchable in Settings. The whole design system, including an interactive prototype, is open source too — see [🎨 Design system](#-design-system).

## ✨ Features

- 🐝 **Every asset on one board**: stocks / ETFs / funds / crypto / commodities (gold, silver, oil…)/ cash / other (property, cars, collectibles). Holdings in different currencies are converted into the base currency you pick.
- 🔒 **Local-first**: your data lives in a Drift (SQLite) database on the device, encrypted with SQLCipher. **No account**, no sign-up, and your portfolio is never uploaded.
- 🚫 **Zero telemetry**: no crash-reporting SDK, no analytics, no ad SDKs, and no keys to configure — the app never sends your data or usage to any server.
- 📈 **Automatic quotes**: a bundled Cloudflare Worker gateway aggregates public quote sources (Yahoo Finance, Binance, CoinGecko, Eastmoney, …). Only the ticker symbol is sent — never any user identifier. The gateway can be deployed as your own in one click and switched to from the app.
- 📊 **Analytics**: total value / profit / return KPIs, allocation "target vs. current", a daily P/L heatmap, and top holdings.
- 💾 **Encrypted backups**: export an AES-256-GCM encrypted file and import it on a new device. The password never leaves your hands.
- 👁 **Privacy details**: hide amounts with one tap, a blur shield in the app switcher, and an app lock (Face ID / Touch ID / device passcode).
- 🔔 **Local reminders**: daily summary, weekly report, and price-move alerts — generated on the device, no push server involved.
- 🌏 **Bilingual + themes**: English / Simplified Chinese, light and dark.
- 💯 **Everything is free**: no subscription, no in-app purchase, no feature gates.
- 🎨 **A complete design system**: warm graphite surfaces with honey accents, light and dark themes, five accent palettes, and market colours decoupled from the brand colour. The design tokens and an interactive prototype are open source too.

> Quotes are for reference only and are not trading advice. BeeAssets is a tracker — it does not place trades and does not provide investment advice.

## 📥 Download

- **iOS**: [App Store](https://apps.apple.com/app/id6763686675) (iOS 15+)
- **Android**: [Google Play](https://play.google.com/store/apps/details?id=com.tntlikely.beeassets) (Android 8+), or grab the APK from [Releases](https://github.com/TNT-Likely/BeeAsset/releases/latest)

## 🛠 Build from source

You need [Flutter 3.27.3](https://docs.flutter.dev/get-started/install) (the repo ships an `.fvmrc`, so [fvm](https://fvm.app) is the easy way) plus Xcode and/or Android Studio.

```bash
git clone https://github.com/TNT-Likely/BeeAsset.git
cd BeeAsset

fvm install          # or: install Flutter 3.27.3 yourself
fvm flutter pub get
fvm flutter gen-l10n # generates lib/l10n/app_localizations*.dart (not committed)
fvm flutter run
```

**No keys required** to get it running:

- The quote gateway defaults to the public instance at `https://gw.beejz.com`.
- The app has no crash-reporting or analytics SDK, so there is no key to configure. The only `--dart-define` values
  are URL overrides (see `lib/core/constants/env.dart`).

Before opening a PR:

```bash
fvm flutter analyze
fvm flutter test
```

## 🧱 Tech stack

Flutter 3.27.3 · Dart 3.6.1 · Riverpod 2.5 · go_router 14 · Drift 2.20 (SQLCipher) · Cloudflare Workers (TypeScript)

```text
lib/
├─ app/        # entry point, theme, routing
├─ core/       # utils / constants / enums (depends on nothing else)
├─ data/       # Drift schema + repositories
├─ services/   # quotes, FX, backup, app lock, notifications, daily snapshots
├─ features/   # feature-first: dashboard / holdings / transactions / analytics / settings …
├─ widgets/    # shared base widgets (Bee prefix)
└─ l10n/       # English + Chinese .arb
workers/       # quote gateway (Cloudflare Worker)
website/       # marketing site (Astro)
design/        # design system: interactive prototype (single-file HTML)
```

Layering rules, design tokens, and testing conventions are documented in [CLAUDE.md](CLAUDE.md) and [`docs/`](docs) (mostly in Chinese) — those two places are the source of truth for contributors.

## 🎨 Design system

The app's visual language is a complete design system: four levels of warm-graphite (dark) and warm-paper (light) surfaces, four levels of text, hairline dividers, honey yellow as the accent — plus forest, lavender, sky and sakura accent palettes. Market colours are decoupled from the brand colour, so red-up or green-up is a switch.

- **Interactive preview online**: <https://assets.beejz.com/design/> — toggle light/dark, accent palette, market colours, Chinese/English and hidden amounts, and tap through every screen.
- **Source**: [`design/index.html`](design/index.html) (a single file with no external resources — download it and open it in a browser); notes in [`design/README.md`](design/README.md) (in Chinese).
- **Flutter implementation**: the tokens in [`lib/theme/`](lib/theme), documented in [`docs/research/design-tokens.md`](docs/research/design-tokens.md).

The design files and the code share the same AGPL-3.0 licence; you are welcome to use them in your own project (just open-source as the licence requires).

## 🌐 Quote gateway

The app never talks to the quote sources directly. It calls a Cloudflare Worker that ships in this repo (`workers/`), which normalises responses and falls back between sources — so a quote source can change without an app release.

The app uses the official public instance by default — **please use it fairly**. If you rely on it long term or redistribute the app, deploying your own takes about two minutes (no keys needed, and the Cloudflare free tier is plenty for personal use):

<div align="center">

[![Deploy to Cloudflare](https://deploy.workers.cloudflare.com/button)](https://deploy.workers.cloudflare.com/?url=https://github.com/TNT-Likely/BeeAsset/tree/main/workers)

</div>

Once deployed you get `https://bee-gateway.<your-subdomain>.workers.dev`. Enter it in the app:
**Settings → Data → Quote gateway** → paste the address → Test connection → Save and use. Quote requests from the foreground and the background switch to your gateway immediately, with no restart.

Command-line deployment, edge caching and custom domains are covered in [`workers/README.md`](workers/README.md) ([中文](workers/README.zh-CN.md)).

## 🤝 Contributing

Issues and pull requests are welcome — quote-source adapters, translations, and UI polish especially. Please read [CONTRIBUTING.md](CONTRIBUTING.md) first; for security problems, follow [SECURITY.md](SECURITY.md) and report them privately.

This is a spare-time open-source project: there is no commercial SLA, but crash and data-related reports get priority.

## 💝 Support the author

BeeAssets is free with no in-app purchases. If it is useful to you, a coffee is always appreciated ☕:

[![PayPal](https://img.shields.io/badge/PayPal-Donate-0070BA?logo=paypal&logoColor=white&style=for-the-badge)](https://paypal.me/sunxiaoyes)
[![Ko-fi](https://ko-fi.com/img/githubbutton_sm.svg)](https://ko-fi.com/sunxiao)

<details>
<summary>Alipay / WeChat QR codes</summary>

| Alipay | WeChat Pay |
|:---:|:---:|
| <img src="docs/donate/alipay.png" width="160" alt="Alipay"/> | <img src="docs/donate/wechat.png" width="160" alt="WeChat"/> |

</details>

<details>
<summary>USDT (Binance Pay / TRC20)</summary>

**Binance Pay** — scan with the Binance app:

<img src="docs/donate/binance.png" width="220" alt="Binance Pay QR code"/>

**On-chain USDT (TRC20)** — scan with any TRON wallet:

Address: `TKBV69B2AoU67p3vDhnJUbMJtZ1DxuUF5C`

<img src="docs/donate/trc20.png" width="220" alt="USDT TRC20 address QR code"/>

</details>

## 📄 License

Copyright (C) 2026 TNT-Likely. BeeAssets is released under the [GNU AGPL-3.0](LICENSE) (SPDX: `AGPL-3.0-only`). The license covers all code in this repository: the app, the quote gateway in `workers/`, and the website.

You are free to use, modify, and self-host it. If you distribute a modified version, or make your modified version available to others as a network service, you must release your complete corresponding source code under the same AGPL-3.0 license.

## 🙏 Thanks

Quote data comes from public APIs provided by Yahoo Finance, Binance, CoinGecko, Eastmoney, Frankfurter (ECB reference rates), and others. Thanks for keeping them available.
