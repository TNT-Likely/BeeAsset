// 删持仓 / 删流水后的统一 cleanup —— 清掉 stale cache + invalidate Riverpod
// provider,让 dashboard 立刻反映新的数据态。
//
// 之前的 bug:删 2019 年的最早一笔流水后,首页趋势图(全部周期)X 轴起点仍然
// 是 2019。根因是 earliestTransactionDateProvider 缓存了旧值 + trend_series_cache
// Drift 表留有旧曲线 + trendSeriesProvider keepAlive。本 service 一次性处理。

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/enums/asset_category.dart';
import '../../features/dashboard/providers/dashboard_providers.dart';
import '../providers.dart';

class DataCleanupService {
  DataCleanupService(this._ref);
  final Ref _ref;

  /// 删一个 asset 之后调用 —— 清掉它专属的 quote / history,以及全 portfolio
  /// 级的 trend cache(因为持仓清单变了);并 invalidate 相关 Riverpod provider。
  Future<void> afterAssetDeleted({
    required String symbol,
    required AssetCategory category,
  }) async {
    await Future.wait([
      _ref
          .read(priceCacheRepositoryProvider)
          .deleteForSymbol(symbol, category),
      _ref
          .read(historyCacheRepositoryProvider)
          .deleteForSymbol(symbol, category),
      _ref.read(trendSeriesCacheRepositoryProvider).clearAll(),
    ]);
    _invalidatePortfolioProviders();
  }

  /// 删一笔 transaction 之后调用 —— 清掉 trend cache(权重 / 时间窗变了)。
  /// price / history cache 不动(那是 symbol 级,跟单笔流水无关)。
  Future<void> afterTransactionDeleted() async {
    await _ref.read(trendSeriesCacheRepositoryProvider).clearAll();
    _invalidatePortfolioProviders();
  }

  void _invalidatePortfolioProviders() {
    _ref.invalidate(portfolioHoldingsProvider);
    _ref.invalidate(earliestTransactionDateProvider);
    // family invalidate:5 个 DashboardRange 实例都重算,5 张持久化 cache 也
    // 跟着 trendSeriesProvider 的 persist() 重新写入。
    _ref.invalidate(trendSeriesProvider);
    _ref.invalidate(cachedTrendSeriesProvider);
  }
}

final dataCleanupServiceProvider = Provider<DataCleanupService>((ref) {
  return DataCleanupService(ref);
});
