// 数据层的 Riverpod providers。
// main.dart 在 App 启动时通过 override 注入真实的 AppDatabase；
// 测试时用 `AppDatabase(NativeDatabase.memory())` override。

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'database.dart';
import 'repositories/allocation_target_repository.dart';
import 'repositories/asset_repository.dart';
import 'repositories/fx_history_cache_repository.dart';
import 'repositories/fx_rates_cache_repository.dart';
import 'repositories/history_cache_repository.dart';
import 'repositories/notification_repository.dart';
import 'repositories/portfolio_snapshot_repository.dart';
import 'repositories/price_cache_repository.dart';
import 'repositories/settings_repository.dart';
import 'repositories/transaction_repository.dart';
import 'repositories/trend_series_cache_repository.dart';

/// 主会话必须在 main() 里 override 这个 Provider：
///
/// ```dart
/// final db = await DatabaseInitializer().open();
/// runApp(ProviderScope(
///   overrides: [appDatabaseProvider.overrideWithValue(db)],
///   child: const BeeAssetsApp(),
/// ));
/// ```
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  throw UnimplementedError(
    'appDatabaseProvider must be overridden in main() / tests',
  );
});

// ─── Repositories ───

final assetRepositoryProvider = Provider<AssetRepository>((ref) {
  return AssetRepository(ref.watch(appDatabaseProvider));
});

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  return TransactionRepository(ref.watch(appDatabaseProvider));
});

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepository(ref.watch(appDatabaseProvider));
});

final priceCacheRepositoryProvider = Provider<PriceCacheRepository>((ref) {
  return PriceCacheRepository(ref.watch(appDatabaseProvider));
});

final portfolioSnapshotRepositoryProvider =
    Provider<PortfolioSnapshotRepository>((ref) {
  return PortfolioSnapshotRepository(ref.watch(appDatabaseProvider));
});

final allocationTargetRepositoryProvider =
    Provider<AllocationTargetRepository>((ref) {
  return AllocationTargetRepository(ref.watch(appDatabaseProvider));
});

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  return NotificationRepository(ref.watch(appDatabaseProvider));
});

final historyCacheRepositoryProvider = Provider<HistoryCacheRepository>((ref) {
  return HistoryCacheRepository(ref.watch(appDatabaseProvider));
});

final fxHistoryCacheRepositoryProvider =
    Provider<FxHistoryCacheRepository>((ref) {
  return FxHistoryCacheRepository(ref.watch(appDatabaseProvider));
});

final fxRatesCacheRepositoryProvider = Provider<FxRatesCacheRepository>((ref) {
  return FxRatesCacheRepository(ref.watch(appDatabaseProvider));
});

final trendSeriesCacheRepositoryProvider =
    Provider<TrendSeriesCacheRepository>((ref) {
  return TrendSeriesCacheRepository(ref.watch(appDatabaseProvider));
});
