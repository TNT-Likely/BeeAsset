// Analytics 周期感知 providers + 热力图真历史数据。
//
// 收益 / 收益率分支(market window vs cumulative)统一走 finance.PeriodCalculator,
// 跟 dashboard 的 portfolioPeriodChangeProvider 同源,语义一致。

import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/finance/fx_converter.dart';
import '../../../core/finance/period_calculator.dart';
import '../../../core/finance/portfolio_aggregator.dart';
import '../../../data/providers.dart';
import '../../../services/price/price_providers.dart';
import '../../../theme/theme_providers.dart';
import '../../dashboard/providers/dashboard_providers.dart';

enum AnalyticsPeriod { month, year, all }

final analyticsPeriodProvider =
    StateProvider<AnalyticsPeriod>((ref) => AnalyticsPeriod.month);

/// 把 analytics 的 period 映射到 dashboard 的 range,复用 trendSeries family。
DashboardRange _periodToRange(AnalyticsPeriod p) => switch (p) {
      AnalyticsPeriod.month => DashboardRange.m1,
      AnalyticsPeriod.year => DashboardRange.y1,
      AnalyticsPeriod.all => DashboardRange.all,
    };

/// 当前 analytics period 的市值序列(端点差就是周期内涨跌)。
final periodTrendSeriesProvider = FutureProvider<List<double>>((ref) {
  final period = ref.watch(analyticsPeriodProvider);
  return ref.watch(trendSeriesProvider(_periodToRange(period)).future);
});

/// 内部 helper:构造 PeriodCalculator(完整状态)。
PeriodCalculator? _calculator(Ref ref, List<double> series) {
  final period = ref.watch(analyticsPeriodProvider);
  final holdings = ref.watch(portfolioHoldingsProvider).valueOrNull ?? const [];
  final fx = FxConverter(
    rates: ref.watch(fxRatesProvider).valueOrNull,
    baseCurrency: ref.watch(baseCurrencyProvider),
  );
  return PeriodCalculator(
    trendSeries: series,
    portfolio: PortfolioAggregator(holdings, fx),
    range: _periodToRange(period),
  );
}

/// 该周期收益(金额,base)。
/// "最大" 走 cumulative 路径,其他走 trend series 端点差(由 PeriodCalculator 处理)。
final periodGainProvider = FutureProvider<Decimal?>((ref) async {
  final series = await ref.watch(periodTrendSeriesProvider.future);
  final pc = _calculator(ref, series)?.computeChange();
  return pc?.rate.delta.amount;
});

/// 该周期收益率(百分比)。语义同上。
final periodReturnPercentProvider = FutureProvider<double?>((ref) async {
  final series = await ref.watch(periodTrendSeriesProvider.future);
  return _calculator(ref, series)?.computeChange()?.rate.percent;
});

/// 该周期持仓数变化:用 asset.createdAt 估算。
/// "最大" 周期 = 自最早交易日起,变化 = 持仓数本身,无需额外提示 → 返回 null
/// 让 UI 不显示 "(+N)" 后缀。
final periodHoldingsChangeProvider = FutureProvider<int?>((ref) async {
  final period = ref.watch(analyticsPeriodProvider);
  if (period == AnalyticsPeriod.all) return null;
  // duration:month=30d, year=365d
  final duration = period == AnalyticsPeriod.month
      ? const Duration(days: 30)
      : const Duration(days: 365);
  final cutoff = DateTime.now().subtract(duration);
  final repo = ref.watch(assetRepositoryProvider);
  final all = await repo.watchAll().first;
  final beforeCount = all.where((a) => a.createdAt.isBefore(cutoff)).length;
  return all.length - beforeCount;
});

/// 当前 period 是否有真实 trend 数据(>=2 点,可算端点差)。
/// false 时 UI 显示"数据积累中"提示。
final periodHasRealDataProvider = FutureProvider<bool>((ref) async {
  final series = await ref.watch(periodTrendSeriesProvider.future);
  return series.length >= 2;
});

// ─── 热力图：真实日盈亏序列 ─────────────────────────────────────

class DailyPnl {
  final DateTime date;

  /// 当日盈亏(base 单位,正负有意义)。
  final double pnl;
  const DailyPnl({required this.date, required this.pnl});
}

/// 最近 30 天的日盈亏:用 m1 trend series 的相邻天差。
/// trendSeriesProvider 已经走了三级 fallback,稀疏 snapshot 时也能拿到 Tier 2
/// 真实历史回放数据。series < 2 → const []。
final dailyPnlSeriesProvider = FutureProvider<List<DailyPnl>>((ref) async {
  final series =
      await ref.watch(trendSeriesProvider(DashboardRange.m1).future);
  if (series.length < 2) return const [];
  final today = DateTime.now();
  // 假设 series[i] 对应 cutoff 之后的第 i 天;近似映射到日期。
  final out = <DailyPnl>[];
  final span = const Duration(days: 30).inMilliseconds;
  for (var i = 1; i < series.length; i++) {
    final t = i / (series.length - 1);
    final date = today.subtract(
      Duration(milliseconds: (span * (1 - t)).round()),
    );
    out.add(DailyPnl(date: date, pnl: series[i] - series[i - 1]));
  }
  return out;
});

/// 热力图是否是合成数据(m1 trend 走到 Tier 3)。UI 用此挂"示例"提示。
final heatmapIsSyntheticProvider = FutureProvider<bool>((ref) {
  return ref.watch(trendIsSyntheticProviderFamily(DashboardRange.m1).future);
});
