// PortfolioAggregator:多 holding 累加 + 多币种折算的纯函数集合。
//
// 之前的散落:
//   - portfolioTotalValueProvider          → 累加 marketValueOrCost × FX
//   - portfolioTotalProfitProvider         → 累加 profit × FX
//   - portfolioTodayChangeProvider         → 多币种今日涨跌(金额累加避免%错)
//   - portfolioAllocationProvider          → 按 category 分组占比
//   - holdingsTotalValueProvider           → 跟 portfolioTotalValueProvider 同算法
//   - analytics_page.dart inline           → totalCost 累加(2 处)
//   - holdings_page.dart                   → hasMultiCcy 检测
// 这里收口为 Aggregator 类,provider 只做 watch + 调方法。

import 'package:decimal/decimal.dart';

import '../../features/portfolio/models/portfolio_holding.dart';
import '../enums/asset_category.dart';
import 'fx_converter.dart';
import 'types.dart';

/// 今日涨跌:绝对金额(base)+ 百分比。
class TodayChange {
  final Money amount;
  final double percent;
  const TodayChange({required this.amount, required this.percent});
}

/// 资产配置一段(按 category)。
class CategoryAllocation {
  final AssetCategory category;
  final double percent; // 0-100
  const CategoryAllocation({required this.category, required this.percent});
}

class PortfolioAggregator {
  final List<PortfolioHolding> holdings;
  final FxConverter fx;
  const PortfolioAggregator(this.holdings, this.fx);

  // ─── 总市值 / 总成本 ─────────────────────────────────────────

  /// 单个持仓的市值折算到基准货币；行情缺失时回退成本（和 [totalValueInBase]
  /// 逐项用的是同一个数）。
  ///
  /// **跨币种比较、排序、算占比必须用它**。原始币种金额不能直接比：$2 万和
  /// ¥3 万不是一个量级。rates 未加载时 [FxConverter.toBase] 会 1:1 降级。
  Decimal baseValueOf(PortfolioHolding h) =>
      fx.toBase(Money(h.marketValueOrCost, h.currency)).amount;

  /// 按「基准货币口径的市值」降序排列，返回新列表，不改动入参。
  /// [items] 省略时排构造时传入的全部 holding。
  List<PortfolioHolding> sortedByBaseValueDesc([
    Iterable<PortfolioHolding>? items,
  ]) {
    final keyed = [
      for (final h in items ?? holdings) (value: baseValueOf(h), holding: h),
    ]..sort((a, b) => b.value.compareTo(a.value));
    return [for (final e in keyed) e.holding];
  }

  /// Σ marketValueOrCost(每个 holding)折 base。
  /// quote 缺失的 holding 用 totalCost 兜底(marketValueOrCost 已自动 fallback)。
  Money get totalValueInBase {
    var sum = Money.zero(fx.baseCurrency);
    for (final h in holdings) {
      sum = sum + Money(baseValueOf(h), fx.baseCurrency);
    }
    return sum;
  }

  /// Σ totalCost(每个 holding)折 base。
  Money get totalCostInBase {
    var sum = Money.zero(fx.baseCurrency);
    for (final h in holdings) {
      sum = sum + fx.toBase(Money(h.totalCost, h.currency));
    }
    return sum;
  }

  // ─── 总收益 + 累计收益率 ─────────────────────────────────────

  /// Σ profit(每个 holding)折 base。
  /// quote 缺失(profit=null)的 holding 跳过,不纳入累加。
  /// 全部缺失返 null。
  Money? get totalProfitInBase {
    var sum = Money.zero(fx.baseCurrency);
    var anyContributed = false;
    for (final h in holdings) {
      final p = h.profit;
      if (p == null) continue;
      anyContributed = true;
      sum = sum + fx.toBase(Money(p, h.currency));
    }
    return anyContributed ? sum : null;
  }

  /// 累计收益率(%):totalProfit / totalCost × 100。
  /// 数据不足 → null(避免除零或显示 0% 误导)。
  double? get cumulativeReturnPercent {
    final profit = totalProfitInBase;
    if (profit == null) return null;
    final cost = totalCostInBase;
    if (cost.isZero) return null;
    return profit.amount.toDouble() / cost.amount.toDouble() * 100;
  }

  // ─── 今日涨跌(多币种 安全 累加)────────────────────────────

  /// 今日组合涨跌:多币种正确累加路径。
  ///
  /// 算法(避免"加权平均%"在多币种 + 不同涨跌方向时算错):
  /// 1. 每个 holding 算"原币涨跌金额" = marketValue × dayChangePercent / 100
  /// 2. 折 base 累加 → deltaTotal
  /// 3. 同时累加 todayTotal = Σ marketValue 折 base
  /// 4. yesterdayTotal = todayTotal - deltaTotal
  /// 5. percent = deltaTotal / yesterdayTotal × 100
  ///
  /// 没有任何 holding 提供 dayChangePercent 时返 null。
  TodayChange? get todayChange {
    var deltaTotal = Money.zero(fx.baseCurrency);
    var todayTotal = Money.zero(fx.baseCurrency);
    var hasAnyChange = false;
    for (final h in holdings) {
      final mv = h.marketValue;
      if (mv == null) continue;
      todayTotal = todayTotal + fx.toBase(Money(mv, h.currency));
      final chg = h.dayChangePercent;
      if (chg == null) continue;
      hasAnyChange = true;
      // 用 double 算原币涨跌金额(dayChangePercent 是 double 精度足够),
      // 转回 Decimal 通过 String 中介避免双精度误差被放大。
      final deltaOriginDouble = mv.toDouble() * chg / 100;
      final deltaOrigin = Decimal.parse(deltaOriginDouble.toStringAsFixed(8));
      deltaTotal = deltaTotal + fx.toBase(Money(deltaOrigin, h.currency));
    }
    if (!hasAnyChange) return null;
    final yesterdayTotal = todayTotal - deltaTotal;
    final pct = yesterdayTotal.isZero
        ? 0.0
        : deltaTotal.amount.toDouble() / yesterdayTotal.amount.toDouble() * 100;
    return TodayChange(amount: deltaTotal, percent: pct);
  }

  // ─── 资产配置 ────────────────────────────────────────────────

  /// 按 category 聚合的占比(降序)。空持仓 → []。
  List<CategoryAllocation> get allocation {
    final byCat = <AssetCategory, Decimal>{};
    var total = Decimal.zero;
    for (final h in holdings) {
      final m = fx.toBase(Money(h.marketValueOrCost, h.currency)).amount;
      byCat[h.category] = (byCat[h.category] ?? Decimal.zero) + m;
      total += m;
    }
    if (total == Decimal.zero) return const [];
    final out = byCat.entries
        .map(
          (e) => CategoryAllocation(
            category: e.key,
            percent: e.value.toDouble() / total.toDouble() * 100,
          ),
        )
        .toList()
      ..sort((a, b) => b.percent.compareTo(a.percent));
    return out;
  }

  // ─── 多币种检测 ──────────────────────────────────────────────

  /// 持仓里是否有非 base 币种(用于 UI ≈ 前缀检测)。
  /// 稳定币别名(USD base 上的 USDT)算同源,不触发 ≈。
  bool get hasMultipleCurrencies {
    return holdings.any((h) => fx.requiresFx(h.currency));
  }
}
