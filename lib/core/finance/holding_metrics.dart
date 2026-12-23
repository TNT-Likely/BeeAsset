// HoldingMetrics:单 holding 的金额 / 收益 / 收益率派生。
//
// 之前散落在 3 处的 cash 跨币种 FX 收益公式(holding_tile / position_card /
// price_hero)在这里收口为一处。其他普通资产路径也走同一个 API。
//
// 设计要点:
//   - 双视角:原币(直接 quote.price 派生)+ base(经 FX)
//   - cash 跨币种走"FX 视角":profit = amount × (FX_now - FX_start)
//     fxStartRate 由 caller(UI/provider)从 fxHistory 拿,inject 进来,因为
//     model 不能 watch async 数据
//   - 路径分类(FxRouteKind)给 caller 判断"我要不要拿 fxStartRate"

import 'package:decimal/decimal.dart';

import '../../features/portfolio/models/portfolio_holding.dart';
import '../enums/asset_category.dart';
import 'fx_converter.dart';
import 'types.dart';

class HoldingMetrics {
  final PortfolioHolding holding;
  final FxConverter fx;
  const HoldingMetrics(this.holding, this.fx);

  // ─── 路径分类 ───────────────────────────────────────────────

  FxRouteKind get fxRoute {
    final sameCcy =
        holding.currency.toUpperCase() == fx.baseCurrency.toUpperCase();
    if (holding.category == AssetCategory.cash) {
      return sameCcy ? FxRouteKind.sameCurrency : FxRouteKind.cashCrossCurrency;
    }
    if (holding.currentPrice == null) {
      // other 类无 manualPrice 或 stock/etf quote 缺失 → 无法算市值/收益
      return FxRouteKind.unsupported;
    }
    return sameCcy ? FxRouteKind.sameCurrency : FxRouteKind.normalAsset;
  }

  // ─── 原币(无 FX)───────────────────────────────────────────

  Money get totalCostOriginal =>
      Money(holding.totalCost, holding.currency);

  Money? get marketValueOriginal {
    final mv = holding.marketValue;
    if (mv == null) return null;
    return Money(mv, holding.currency);
  }

  Money? get profitOriginal {
    final p = holding.profit;
    if (p == null) return null;
    return Money(p, holding.currency);
  }

  double? get profitPercentOriginal => holding.profitPercent;

  // ─── Base 视角(经 FX)─────────────────────────────────────

  Money get totalCostInBase => fx.toBase(totalCostOriginal);

  Money? get marketValueInBase {
    final mv = marketValueOriginal;
    if (mv == null) return null;
    return fx.toBase(mv);
  }

  /// Base 视角的累计收益。
  ///
  /// 公式分支(用 fxRoute 路由):
  /// - sameCurrency: profitOriginal(本就是 base 币),直接折(等于自身)
  /// - normalAsset(stock/etf/...): profitOriginal × FX
  /// - cashCrossCurrency: amount(原币持有量)× (fxNow - fxStart)
  ///   ⚠️ 需要 fxStartRate(从 fxHistoryProvider 拿 createdAt 当天的 close)
  ///   不传则该路径返 null
  /// - unsupported: null(无法计算)
  Money? profitInBase({Decimal? fxStartRate}) {
    switch (fxRoute) {
      case FxRouteKind.sameCurrency:
        // cash 同币种 = 0;普通同币种 = profitOriginal(已经是 base 标签)
        final p = profitOriginal;
        if (p == null) {
          return holding.category == AssetCategory.cash
              ? Money.zero(fx.baseCurrency)
              : null;
        }
        return Money(p.amount, fx.baseCurrency);

      case FxRouteKind.normalAsset:
        final p = profitOriginal;
        if (p == null) return null;
        return fx.toBase(p);

      case FxRouteKind.cashCrossCurrency:
        if (fxStartRate == null) return null;
        final fxNow = fx.rateNow(holding.currency);
        if (fxNow == null) return null;
        // amount(原币持有量)= marketValueOrCost(cash 类时 = costPrice × 1)
        final amountOriginal = holding.marketValueOrCost;
        // profit_base = amount × (fxNow - fxStart)
        final delta = (fxNow - fxStartRate);
        // Decimal × Decimal,再用 Money 包装为 base 币
        final profitBaseDec = (amountOriginal * delta);
        return Money(profitBaseDec, fx.baseCurrency);

      case FxRouteKind.unsupported:
        return null;
    }
  }

  /// Base 视角的累计收益率(%)。
  ///
  /// - sameCurrency / normalAsset:profitOriginal / totalCostOriginal × 100
  ///   (= profitPercentOriginal,跟原币百分比一致,因为 FX 同时折算分子分母)
  /// - cashCrossCurrency:(fxNow - fxStart) / fxStart × 100(汇率涨跌率)
  /// - unsupported:null
  double? returnPercentInBase({Decimal? fxStartRate}) {
    switch (fxRoute) {
      case FxRouteKind.sameCurrency:
      case FxRouteKind.normalAsset:
        return profitPercentOriginal;

      case FxRouteKind.cashCrossCurrency:
        if (fxStartRate == null || fxStartRate <= Decimal.zero) return null;
        final fxNow = fx.rateNow(holding.currency);
        if (fxNow == null) return null;
        final delta = (fxNow - fxStartRate).toDouble();
        return delta / fxStartRate.toDouble() * 100;

      case FxRouteKind.unsupported:
        return null;
    }
  }
}
