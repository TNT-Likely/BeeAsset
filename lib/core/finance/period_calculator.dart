// PeriodCalculator:给定 trendSeries + portfolio + range,算出该周期的涨跌。
//
// 之前散落:
// - dashboard portfolioPeriodChangeProvider:range==all 用 cumulative,其他用
//   trend 端点差。两条路径在同一个 provider 内分支
// - analytics periodGain/periodReturnPercent:几乎一样的分支,各自实现一遍
// 这里集中:caller 只需准备好 trendSeries + PortfolioAggregator + range,调
// computeChange() 拿统一格式的 PeriodChange。

import 'package:decimal/decimal.dart';

import 'portfolio_aggregator.dart';
import 'range_mapping.dart';
import 'types.dart';

class PeriodCalculator {
  /// 当前周期的市值序列(已折 base)。
  final List<double> trendSeries;

  /// Portfolio 累加器(用于 all 周期 cumulative 路径)。
  final PortfolioAggregator portfolio;

  /// 当前周期。
  final DashboardRange range;

  const PeriodCalculator({
    required this.trendSeries,
    required this.portfolio,
    required this.range,
  });

  /// 算出当前周期的涨跌:
  /// - range == all → cumulative 路径(profit / totalCost,跟分析页 Bee 卡同源)
  /// - 其他 range → trend series 端点差(市场窗口涨跌)
  /// 数据不足 → null。
  PeriodChange? computeChange() {
    if (range == DashboardRange.all) {
      return _computeCumulative();
    }
    return _computeMarketWindow();
  }

  /// "最大" 周期:用真实累计 profit / totalCost。
  /// trend series 的 Tier 2 起点(close@earliestTx × 当前持仓)≠ 真实买入成本,
  /// 所以这里不走端点差,直接用 portfolio 累计 P&L,跟 holding 详情页一致。
  PeriodChange? _computeCumulative() {
    final profit = portfolio.totalProfitInBase;
    if (profit == null) return null;
    final pct = portfolio.cumulativeReturnPercent;
    if (pct == null) return null;
    return PeriodChange(
      rate: ReturnRate(delta: profit, percent: pct),
      semantic: PeriodSemantic.cumulative,
    );
  }

  /// 非 all 周期:trend series 端点差,反映"市场窗口涨跌"。
  /// 因为 Tier 2 假设持仓恒定,这是"假设没买卖时该涨多少"的市场表现。
  PeriodChange? _computeMarketWindow() {
    if (trendSeries.length < 2) return null;
    final start = trendSeries.first;
    final end = trendSeries.last;
    if (start == 0) return null; // 避免除零
    final pct = (end - start) / start * 100;
    final delta = end - start;
    return PeriodChange(
      rate: ReturnRate(
        delta: _toMoney(delta),
        percent: pct,
      ),
      semantic: PeriodSemantic.marketWindow,
    );
  }

  Money _toMoney(double base) {
    // trendSeries 已是 base 币,直接包装。double → Decimal 走 String 中介
    // 避免双精度误差(跟 portfolio_aggregator.todayChange 同思路)。
    return Money(
      Decimal.parse(base.toStringAsFixed(8)),
      portfolio.fx.baseCurrency,
    );
  }
}
