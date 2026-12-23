// AppDatabase —— BeeAssets 的 Drift 数据库入口。
// MVP v1 只需 onCreate，并 seed 一条 AppSettings 单例。V1.1+ 才写 onUpgrade。

import 'package:drift/drift.dart';

// 生成的 database.g.dart 作为 `part`，与本文件共享 import —— 因此必须在这里
// 显式 import enum 文件，否则 .g.dart 里的 Companion 构造签名找不到类型。
import '../core/enums/asset_category.dart';
import '../core/enums/price_source.dart';
import '../core/enums/transaction_type.dart';
import 'schemas/allocation_target.dart';
import 'schemas/app_settings.dart';
import 'schemas/asset.dart';
import 'schemas/fx_history_cache.dart';
import 'schemas/fx_rates_cache.dart';
import 'schemas/history_cache.dart';
import 'schemas/notification_log.dart';
import 'schemas/notification_settings.dart';
import 'schemas/portfolio_snapshot.dart';
import 'schemas/price_cache.dart';
import 'schemas/transaction.dart';
import 'schemas/trend_series_cache.dart';

part 'database.g.dart';

@DriftDatabase(
  tables: [
    Assets,
    Transactions,
    AppSettingsTable,
    PriceCaches,
    PortfolioSnapshots,
    AllocationTargets,
    HistoryCaches,
    FxHistoryCaches,
    FxRatesCaches,
    TrendSeriesCaches,
    NotificationSettingsTable,
    NotificationLogTable,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// 让 DateTime 存为 ISO 8601 文本（微秒精度，跨平台一致）。
  /// 默认 Drift 存 unix 秒级时间戳，精度不足（同一毫秒内写入无法区分先后）。
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);

  @override
  int get schemaVersion => 8;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          // 插入单例 settings（默认值已在 column withDefault 声明）
          await into(appSettingsTable).insert(
            AppSettingsTableCompanion.insert(),
          );
          // seed 默认资产配置目标
          await _seedAllocationTargets();
        },
        onUpgrade: (m, from, to) async {
          // v1 → v2: AppSettingsTable 加 priceColorScheme 列
          if (from < 2) {
            await m.addColumn(
              appSettingsTable,
              appSettingsTable.priceColorScheme,
            );
          }
          // v2 → v3: 加 portfolio_snapshots 表（每日组合快照，trend chart 真历史）
          if (from < 3) {
            await m.createTable(portfolioSnapshots);
          }
          // v3 → v4: 加 allocation_targets 表 + seed 默认目标
          if (from < 4) {
            await m.createTable(allocationTargets);
            await _seedAllocationTargets();
          }
          // v4 → v5: 加 history_cache / fx_history_cache / fx_rates_cache 三张
          // 持久化缓存表 + AppSettings.dashboardRange 列。SWR 冷启动秒出 + 周期
          // 选择记忆需要这些表。
          if (from < 5) {
            await m.createTable(historyCaches);
            await m.createTable(fxHistoryCaches);
            await m.createTable(fxRatesCaches);
            await m.addColumn(
              appSettingsTable,
              appSettingsTable.dashboardRange,
            );
          }
          // v5 → v6: 加 trend_series_cache(已合成好的曲线 cache,冷启秒渲染)。
          if (from < 6) {
            await m.createTable(trendSeriesCaches);
          }
          // v6 → v7: 加本地通知两张表(设置 + 已发记录,去重/冷却/快照)。
          if (from < 7) {
            await m.createTable(notificationSettingsTable);
            await m.createTable(notificationLogTable);
          }
          // v7 → v8: AppSettings 加 quoteGatewayUrl 列(自建行情网关地址;
          // null = 官方默认网关)。只加一列、可空,老数据原样保留。
          if (from < 8) {
            await m.addColumn(
              appSettingsTable,
              appSettingsTable.quoteGatewayUrl,
            );
          }
        },
        // 每次打开 DB 都强制开启外键约束，否则 Transactions.assetId
        // 级联删除和级联更新不会生效。
        beforeOpen: (_) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  Future<void> _seedAllocationTargets() async {
    final defaults = {
      AssetCategory.stock: 40,
      AssetCategory.etf: 15,
      AssetCategory.fund: 15,
      AssetCategory.crypto: 10,
      AssetCategory.commodity: 5,
      AssetCategory.cash: 10,
      AssetCategory.other: 5,
    };
    final now = DateTime.now();
    for (final entry in defaults.entries) {
      await into(allocationTargets).insertOnConflictUpdate(
        AllocationTargetsCompanion.insert(
          category: entry.key,
          percentage: entry.value,
          updatedAt: now,
        ),
      );
    }
  }
}
