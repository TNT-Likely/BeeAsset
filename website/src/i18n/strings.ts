// 站点全文案 —— English + 简体中文。每页通过 t(locale, key) 取。

export const strings = {
  en: {
    nav: { home: 'Home', privacy: 'Privacy', terms: 'Terms', support: 'Support' },
    site: {
      brand: 'BeeAssets',
      tagline: 'See every asset you own',
      repoUrl: 'https://github.com/TNT-Likely/BeeAsset',
      repoLabel: 'GitHub',
      designLabel: 'Design',
    },

    home: {
      badge: '🐝 Free & open source',
      title: 'Every asset, in one calm place.',
      lead:
        'Stocks, crypto, ETFs, mutual funds, commodities, cash and real estate — track everything you own, with multi-currency totals and a privacy-first design. Free, open source, and zero-telemetry: no account, no ads, no in-app purchases.',
      ctaAppStore: 'Download on the App Store',
      ctaPlay: 'Get it on Google Play',
      ctaGitHub: 'View source on GitHub',
      previewAlt: 'BeeAssets app screenshot',
      featuresTitle: 'What it does',
      features: [
        {
          icon: '📊',
          title: '7 categories of assets',
          body:
            'Stocks (US / A-share / HK), crypto, ETFs, funds, commodities, cash in 26 currencies, plus custom assets.',
        },
        {
          icon: '🌍',
          title: 'Multi-currency totals',
          body:
            'Set your base currency. Cross-currency holdings convert automatically with daily ECB reference rates.',
        },
        {
          icon: '📈',
          title: 'Live prices & history',
          body:
            'Auto-updated quotes and historical charts via Yahoo, CoinGecko, Binance, eastmoney.',
        },
        {
          icon: '🔒',
          title: 'Privacy-first',
          body:
            'No account, no analytics, no crash-reporting SDK. Nothing leaves your phone except ticker symbols. SQLCipher encrypted local storage; encrypted backup files (AES-256-GCM).',
        },
        {
          icon: '🐝',
          title: 'Calm by design',
          body:
            'No noise, no ads, no paywall. Every feature is free. Designed for people who want clarity, not another trading app.',
        },
        {
          icon: '🌗',
          title: 'Light & dark mode',
          body:
            'Red-up-green-down or green-up-red-down — pick the convention you grew up with.',
        },
      ],
      footerNote:
        'Prices are aggregated from public gateways for reference only. BeeAssets is a tracking tool, not investment advice.',
    },

    privacy: {
      title: 'Privacy Policy',
      lastUpdated: 'Last updated: 2026-12-23',
      summary:
        'Short version: BeeAssets is built privacy-first. We do not collect, store, or transmit any of your personal information or financial data.',
      sections: [
        {
          h: '1. What we collect',
          p:
            'Nothing. BeeAssets does not collect any personal data. There is no account system, no email signup, and no analytics or crash-reporting SDK of any kind. All your portfolio data lives only on your device.',
        },
        {
          h: '2. What stays on your device',
          p:
            'Your asset list, transactions, settings, and any backups you create are stored in an encrypted SQLite database (SQLCipher) on your phone. The encryption key is generated locally and stored in the OS keychain (Keychain on iOS, Keystore on Android). We never see this data.',
        },
        {
          h: '3. Network requests',
          p:
            'BeeAssets makes anonymous requests to a quote gateway to fetch real-time prices, historical charts, and exchange rates. By default that gateway is the official public instance (gw.beejz.com, a Cloudflare Worker); if you configure a self-hosted gateway in Settings, those requests go to your own address instead. These requests contain only a symbol (e.g. "NVDA", "BTC") and a category — no user identifiers, no IP-based tracking. The gateway forwards to public market data sources (Yahoo, CoinGecko, Binance, eastmoney, frankfurter.app) and returns aggregated quotes. Standard server access logs at Cloudflare are retained for at most 30 days for abuse prevention. Apart from these quote requests, the app makes no network requests of its own.',
        },
        {
          h: '4. No third-party data SDKs',
          p:
            'The app contains no advertising, analytics, or crash-reporting SDKs. Earlier versions included RevenueCat (for an optional subscription) and Sentry / PostHog (diagnostics); all three have been removed, and the current version does not contain them.',
        },
        {
          h: '5. Permissions',
          p:
            'BeeAssets does not actively request access to your photos, camera, microphone, contacts, or location. Some bundled libraries reference these system APIs and require Info.plist declarations under Apple guidelines, but the app code never invokes them. The optional App Lock feature uses the system Face ID / Touch ID / passcode prompt — no biometric data leaves your device.',
        },
        {
          h: '6. Children',
          p:
            'BeeAssets is not directed at children under 13 (or 16 in the EU). We do not knowingly collect any data from minors.',
        },
        {
          h: '7. Open source',
          p:
            'BeeAssets is open source under the GNU AGPL-3.0 license at github.com/TNT-Likely/BeeAsset, so you can verify every claim on this page in the code.',
        },
        {
          h: '8. Changes',
          p:
            'If this policy changes, the updated version will be published at this URL with a new "Last updated" date.',
        },
        {
          h: '9. Contact',
          p:
            'Questions? Email sunxiaoyes@outlook.com.',
        },
      ],
    },

    terms: {
      title: 'Terms of Service',
      lastUpdated: 'Last updated: 2026-12-23',
      sections: [
        {
          h: '1. The app',
          p:
            'BeeAssets is a free, open-source personal asset-tracking tool. It helps you record what you own and shows aggregated market data for reference. It is not a brokerage, not a trading platform, not an investment advisor.',
        },
        {
          h: '2. No investment advice',
          p:
            'Quotes, charts, and analytics shown in BeeAssets are for informational purposes only. They are not investment advice or a recommendation to buy or sell any asset. Always do your own research and consult a licensed advisor before making financial decisions.',
        },
        {
          h: '3. Data accuracy',
          p:
            'Prices are aggregated from public sources (Yahoo, CoinGecko, Binance, eastmoney, frankfurter.app) and may be delayed, incomplete, or wrong. You should not rely on BeeAssets for time-critical trading decisions.',
        },
        {
          h: '4. Free and open source',
          p:
            'BeeAssets is free. There are no subscriptions, in-app purchases, or paid features. The source code is published under the GNU AGPL-3.0 license at github.com/TNT-Likely/BeeAsset, and the app is also distributed through the Apple App Store and Google Play. If you purchased a Pro subscription in an earlier version, it is managed and billed by Apple or Google, not by us — see the next section.',
        },
        {
          h: '5. Refunds',
          p:
            'The current version is free, so there is nothing to refund. If you paid for a Pro subscription in an earlier version, cancel it from your Apple ID or Google Play account to stop future renewals. For refunds, contact Apple App Store or Google Play directly per their respective policies. EU users have 14 days statutory right of withdrawal where applicable.',
        },
        {
          h: '6. Acceptable use',
          p:
            'You agree not to abuse the gateway (e.g. high-frequency scraping). We may rate-limit or block traffic that threatens the availability of this shared service.',
        },
        {
          h: '7. Liability',
          p:
            'BeeAssets is provided "as is". To the maximum extent permitted by law, the developer is not liable for any losses arising from your use of the app, including but not limited to investment losses, data loss, or service interruption.',
        },
        {
          h: '8. Changes',
          p:
            'These terms may change. Continued use of the app after changes constitutes acceptance.',
        },
        {
          h: '9. Contact',
          p:
            'Questions? Email sunxiaoyes@outlook.com.',
        },
      ],
    },

    support: {
      title: 'Support',
      lead: 'Got a question, bug, or feature request? Reach us through any of the channels below.',
      sections: [
        {
          h: 'Email',
          body: 'sunxiaoyes@outlook.com',
        },
        {
          h: 'GitHub',
          body: 'https://github.com/TNT-Likely/BeeAsset — bug reports, feature requests, and pull requests are welcome. The code is licensed under AGPL-3.0.',
        },
        {
          h: 'FAQ',
          body: 'Common topics:',
          items: [
            'I had a Pro subscription — what happens to it? BeeAssets is now free and open source, and the app no longer has any subscriptions. A Pro subscription bought in an earlier version is managed and billed by Apple or Google: cancel it from Apple Settings → Apple ID → Subscriptions, or Google Play → Subscriptions, so that it stops renewing.',
            'I lost my backup password — can you recover my data? No. Backup files are encrypted client-side; without the password the data is unrecoverable. Always keep a safe copy of your password.',
            'Why is my fund / commodity price not updating? Some sources are slower (T+1 for funds). Pull-to-refresh on the holdings list to force re-fetch.',
            'Is my data uploaded anywhere? No. The app has no account, no analytics, and no crash reporting. Its only network requests are for quotes and exchange rates, and they carry just the ticker symbol. See our Privacy Policy.',
            'Can I run my own quote gateway? Yes. The Cloudflare Worker in the source repository deploys to your own Cloudflare account in one click and needs no keys. Once it is running, enter its address under Settings → Data → Quote gateway. The guide is in workers/README.md in the GitHub repository.',
          ],
        },
      ],
      disclaimer: 'BeeAssets is a personal asset tracker. Not a brokerage. Not investment advice.',
    },
  },

  zh: {
    nav: { home: '首页', privacy: '隐私政策', terms: '用户协议', support: '支持' },
    site: {
      brand: '蜜蜂家当',
      tagline: '一个地方，照看你所有家当',
      repoUrl: 'https://github.com/TNT-Likely/BeeAsset',
      repoLabel: 'GitHub',
      designLabel: '设计稿',
    },

    home: {
      badge: '🐝 免费开源',
      title: '一个安静的地方，看见你所有家当。',
      lead:
        '股票、加密、ETF、基金、商品、现金、房产 —— 把你拥有的全部记下来，多币种自动折算，本机加密存储。免费开源、零遥测：零账号、无广告、无内购。',
      ctaAppStore: '在 App Store 下载',
      ctaPlay: '在 Google Play 下载',
      ctaGitHub: '在 GitHub 查看源码',
      previewAlt: '蜜蜂家当 app 截图',
      featuresTitle: '功能特性',
      features: [
        {
          icon: '📊',
          title: '7 类家当统一管理',
          body: '美股/A股/港股、加密货币、ETF、公募基金、贵金属与原油、26 种法币现金，以及房产、艺术品等自定义家当。',
        },
        {
          icon: '🌍',
          title: '多币种自动折算',
          body: '设定基准货币后，跨币种持仓按欧央行汇率每日自动换算到基准。',
        },
        {
          icon: '📈',
          title: '实时行情与历史走势',
          body: '行情来自 Yahoo / Binance / CoinGecko / 东方财富，自动刷新。',
        },
        {
          icon: '🔒',
          title: '隐私优先',
          body: '零账号，零遥测：没有埋点和崩溃上报 SDK，除了行情代码没有任何数据离开手机。本机 SQLCipher 加密存储；备份文件 AES-256-GCM 二次加密。',
        },
        {
          icon: '🐝',
          title: '克制的设计',
          body: '不喧哗，不诱导。没有广告，没有付费墙，所有功能全部免费。给想看清自己拥有什么、又不想看交易软件红绿数字的人。',
        },
        {
          icon: '🌗',
          title: '深浅主题 + 涨跌色',
          body: '红涨绿跌（国内）/ 绿涨红跌（欧美）随你切换。',
        },
      ],
      footerNote: '行情数据来自公开源聚合，仅供参考。蜜蜂家当是追踪工具，不构成投资建议。',
    },

    privacy: {
      title: '隐私政策',
      lastUpdated: '更新日期：2026-12-23',
      summary:
        '一句话：蜜蜂家当从设计上就是隐私优先的。我们不收集、不存储、不传输你的任何个人信息或财务数据。',
      sections: [
        {
          h: '1. 我们收集什么',
          p: '什么都不收集。蜜蜂家当没有账号系统、不要邮箱，也不含任何埋点或崩溃上报 SDK。你的所有家当数据只在你自己的设备上。',
        },
        {
          h: '2. 数据存在哪',
          p: '家当列表、交易记录、设置、备份文件都存在你手机上的加密 SQLite 数据库（SQLCipher）。加密密钥本机生成，存在系统钥匙串（iOS Keychain / Android Keystore）。我们看不到这些数据。',
        },
        {
          h: '3. 网络请求',
          p: '蜜蜂家当会向行情网关发起匿名请求，用于拉取实时行情、历史 K 线和汇率。默认网关是官方公共实例（gw.beejz.com，一个 Cloudflare Worker）；如果你在设置里配置了自建网关，请求会改发往你自己的地址。请求只包含 symbol（如 "NVDA"、"BTC"）和类目，不含任何用户身份信息。网关转发到公开数据源（Yahoo / CoinGecko / Binance / 东方财富 / frankfurter.app）。Cloudflare 的标准访问日志按反滥用需要保留最长 30 天。除了这些行情请求，App 不会主动发起任何其他网络请求。',
        },
        {
          h: '4. 不含第三方数据 SDK',
          p: 'App 内不含广告、埋点或崩溃上报 SDK。早期版本曾接入 RevenueCat（订阅）与 Sentry / PostHog（诊断），现已全部移除，当前版本不包含这些 SDK。',
        },
        {
          h: '5. 权限',
          p: '蜜蜂家当不主动请求相册、相机、麦克风、通讯录、位置权限。引入的某些第三方库会引用相关系统 API，按 Apple 规定必须在 Info.plist 声明，但 app 代码不会真去调用。可选的 App Lock 功能用系统的 Face ID / Touch ID / 锁屏密码——生物识别数据从不离开你的设备。',
        },
        {
          h: '6. 儿童',
          p: '蜜蜂家当不面向 13 岁（欧盟 16 岁）以下儿童。我们不会有意收集未成年人数据。',
        },
        {
          h: '7. 开源可验证',
          p: '蜜蜂家当以 GNU AGPL-3.0 协议开源，源码在 github.com/TNT-Likely/BeeAsset，本页的每一条承诺都可以在代码里核对。',
        },
        {
          h: '8. 修改',
          p: '本政策若有修改，将在此页面发布更新版本，并标注新的"更新日期"。',
        },
        {
          h: '9. 联系',
          p: '问题反馈：sunxiaoyes@outlook.com',
        },
      ],
    },

    terms: {
      title: '用户协议',
      lastUpdated: '更新日期：2026-12-23',
      sections: [
        {
          h: '1. 关于本应用',
          p: '蜜蜂家当是一个免费开源的个人家当追踪工具，帮你记录你拥有什么，并展示聚合的行情数据用作参考。它不是券商、不是交易平台、也不是投资顾问。',
        },
        {
          h: '2. 不构成投资建议',
          p: '应用内显示的报价、走势和分析仅供信息参考。不构成任何买卖建议。请自行研究、必要时咨询持牌专业人士后再做财务决定。',
        },
        {
          h: '3. 数据准确性',
          p: '行情来自 Yahoo / CoinGecko / Binance / 东方财富 / frankfurter 等公开源，可能存在延迟、缺失或错误。请不要依赖蜜蜂家当做时效性强的交易决策。',
        },
        {
          h: '4. 免费开源',
          p: '蜜蜂家当完全免费，没有订阅、内购或付费功能。源码以 GNU AGPL-3.0 协议发布在 github.com/TNT-Likely/BeeAsset，App 同时通过 Apple App Store 和 Google Play 发行。如果你在早期版本购买过 Pro 订阅，它由 Apple 或 Google（而不是我们）管理和扣费，处理方式见下一节。',
        },
        {
          h: '5. 退款',
          p: '当前版本免费，不存在退款。如果你在早期版本购买过 Pro 订阅，请在 Apple ID 或 Google Play 账户里取消，以免继续续费。需要退款请直接联系 Apple App Store 或 Google Play，按平台政策处理。欧盟用户在适用情形下享有 14 天无理由撤回权。',
        },
        {
          h: '6. 合理使用',
          p: '你同意不滥用网关（如高频抓取）。对于影响这个共享服务可用性的流量，我们可能限流或拦截。',
        },
        {
          h: '7. 责任限制',
          p: '蜜蜂家当按"现状"提供。在法律允许的最大范围内，开发者不对你使用本应用产生的任何损失负责，包括但不限于投资损失、数据丢失、服务中断。',
        },
        {
          h: '8. 修改',
          p: '本协议可能修改。修改后继续使用应用即视为接受新协议。',
        },
        {
          h: '9. 联系',
          p: '问题反馈：sunxiaoyes@outlook.com',
        },
      ],
    },

    support: {
      title: '支持',
      lead: '有问题、bug 或功能建议？通过下面任一渠道联系我们。',
      sections: [
        {
          h: '邮件',
          body: 'sunxiaoyes@outlook.com',
        },
        {
          h: 'GitHub',
          body: 'https://github.com/TNT-Likely/BeeAsset —— 欢迎提 bug、功能建议和 PR。代码采用 AGPL-3.0 协议。',
        },
        {
          h: '常见问题',
          body: '主理人最常被问到的：',
          items: [
            '我以前买过 Pro 订阅，现在怎么办？蜜蜂家当已免费开源，App 里不再有任何订阅。早期版本购买的 Pro 订阅由 Apple 或 Google 管理和扣费：iPhone 打开 设置 → Apple ID → 订阅，Android 打开 Google Play → 订阅，取消后即停止续费。',
            '我备份密码忘了，能恢复数据吗？不能。备份文件是客户端加密的，没有密码任何人都解不开。请妥善保管。',
            '我的基金 / 商品行情怎么不更新？基金是 T+1，每日收盘后才更新。在持仓列表下拉刷新可强制重拉。',
            '我的数据上传到哪里了吗？没有。App 没有账号、没有埋点、没有崩溃上报，唯一的网络请求是查询行情和汇率，且只带代码（symbol）。详见隐私政策。',
            '我可以使用自己部署的行情网关吗？可以。源码仓库里的 Cloudflare Worker 支持一键部署到你自己的 Cloudflare 账号，不需要任何密钥。部署好以后，在 App 的「设置 → 数据 → 行情网关」里填上地址即可。教程见 GitHub 仓库里的 workers/README.md。',
          ],
        },
      ],
      disclaimer: '蜜蜂家当是个人家当追踪工具，不是券商，不构成投资建议。',
    },
  },
} as const;

export type Locale = 'en' | 'zh';

export function t(locale: Locale | undefined) {
  return strings[locale ?? 'en'];
}
