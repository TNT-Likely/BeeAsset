// 运行时配置 —— 通过 `--dart-define` 注入，源码里只保留公开的默认值。
//
// 这里只放「公开也无妨」的值。项目零账号、零遥测：App 不接入任何崩溃上报 /
// 埋点 SDK，也不需要任何密钥就能跑。
//
//   ✅ 可以放这里（带公开默认值）：
//     · 公开服务 URL（行情网关 / 官网，用户抓包也能看到）
//     · 客服邮箱（官网本来就展示）
//     · 开源仓库地址
//
//   ❌ 任何情况下都不能进代码：
//     · API Key / Secret / Token（包括所谓 public 的 client-side 凭证）
//     · Database / SSH 私钥、证书私钥、商店签名材料
//
// 用法：
//   const Env.quoteGatewayBaseUrl   ← 直接读

class Env {
  Env._();

  // ─── 行情网关 ───
  //
  // 行情网关是本仓库自带的 Cloudflare Worker（workers/），生产实例绑在家族
  // 主域 beejz.com 的子域 `gw.beejz.com`。想走自部署实例时用
  // `--dart-define=BEE_QUOTE_GATEWAY=https://your-worker.example` 覆盖。

  static const String quoteGatewayBaseUrl = String.fromEnvironment(
    'BEE_QUOTE_GATEWAY',
    defaultValue: 'https://gw.beejz.com',
  );

  // ─── App-facing 站点 / 开源仓库 / 客服邮箱（集中配置）───
  //
  // 换域名 / 换邮箱只改这里 + 默认值。任何 UI 拼接 /privacy /terms /support
  // 都从派生 getter 拿，避免散落硬编码。

  static const String websiteBaseUrl = String.fromEnvironment(
    'BEE_WEBSITE_URL',
    defaultValue: 'https://assets.beejz.com',
  );

  /// 开源仓库地址。设置页「关于 → 开源项目」入口用。
  static const String repoUrl = String.fromEnvironment(
    'BEE_REPO_URL',
    defaultValue: 'https://github.com/TNT-Likely/BeeAsset',
  );

  /// 自建行情网关教程（仓库里的 workers/ 目录）。设置页「如何自建行情网关」用。
  static String get workerGuideUrl => '$repoUrl/tree/main/workers';

  static const String supportEmail = String.fromEnvironment(
    'BEE_SUPPORT_EMAIL',
    defaultValue: 'sunxiaoyes@outlook.com',
  );

  /// 站点 URL 按语言走不同前缀：
  ///   - en：`/privacy`（默认）
  ///   - zh：`/zh/privacy`（Astro 静态站把中文挂在 /zh/ 子路径）
  static String _localePrefix(String? langCode) =>
      (langCode == 'zh' || langCode == 'zh-Hans' || langCode == 'zh-CN')
          ? '/zh'
          : '';

  /// 隐私政策外链。`lang` 传 'zh' / 'en'（也接受 'zh-Hans' 等）。
  static String privacyUrl([String? lang]) =>
      '$websiteBaseUrl${_localePrefix(lang)}/privacy';

  /// 用户协议外链。
  static String termsUrl([String? lang]) =>
      '$websiteBaseUrl${_localePrefix(lang)}/terms';

  /// 帮助 / 支持页外链。
  static String supportUrl([String? lang]) =>
      '$websiteBaseUrl${_localePrefix(lang)}/support';

  /// 去掉协议头的展示字符串（"assets.beejz.com/privacy"），UI subtitle 用。
  static String stripScheme(String url) =>
      url.replaceFirst(RegExp(r'^https?://'), '');
}
