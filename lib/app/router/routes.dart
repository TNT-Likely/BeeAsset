// 路由 path + name 常量。
// 与 docs/research/architecture.md § 3.1 保持一致。
//
// 所有跳转必须用 `context.goNamed` / `context.pushNamed` + 这里的 n* 常量，
// 禁止散落的字符串字面量。

class AppRoutes {
  AppRoutes._();

  // ── Paths ──
  static const onboarding = '/onboarding';
  static const lock = '/lock';
  static const dashboard = '/';
  static const holdings = '/holdings';
  static const assetDetail = '/assets/:id';
  static const addAsset = '/add';
  static const transactions = '/transactions';
  static const analytics = '/analytics';
  static const allocationTarget = '/analytics/targets';
  static const settings = '/settings';
  static const legal = '/settings/legal';
  static const backupExport = '/settings/backup/export';
  static const backupImport = '/settings/backup/import';
  static const quoteGateway = '/settings/gateway';
  static const notifications = '/settings/notifications';
  static const pinSetup = '/settings/applock/setup';
  static const pinVerify = '/settings/applock/verify';
  // Debug-only(kDebugMode 才注册路由 + 入口)。
  static const debugCacheInspector = '/debug/cache';

  // ── Route names（类型安全跳转）──
  static const nOnboarding = 'onboarding';
  static const nLock = 'lock';
  static const nDashboard = 'dashboard';
  static const nHoldings = 'holdings';
  static const nAssetDetail = 'asset-detail';
  static const nAddAsset = 'add-asset';
  static const nTransactions = 'transactions';
  static const nAnalytics = 'analytics';
  static const nAllocationTarget = 'allocation-target';
  static const nSettings = 'settings';
  static const nLegal = 'legal';
  static const nBackupExport = 'backup-export';
  static const nBackupImport = 'backup-import';
  static const nQuoteGateway = 'quote-gateway';
  static const nNotifications = 'notifications';
  static const nPinSetup = 'pin-setup';
  static const nPinVerify = 'pin-verify';
  static const nDebugCacheInspector = 'debug-cache-inspector';
}
