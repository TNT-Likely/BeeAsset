// HoldingMetrics 测试:原币 / base 双视角 + cash 跨币种 FX 收益专路径。

import 'package:beeassets/core/enums/asset_category.dart';
import 'package:beeassets/core/finance/fx_converter.dart';
import 'package:beeassets/core/finance/holding_metrics.dart';
import 'package:beeassets/core/finance/types.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';

import '_helpers.dart';

void main() {
  group('原币派生(无 FX)', () {
    test('普通资产 totalCost / marketValue / profit', () {
      // NVDA 10 股 × $400 成本,现价 $500 → profit = $1000 (25%)
      final h = makeHolding(quote: makeQuote(price: '500'));
      const fx = FxConverter(rates: null, baseCurrency: 'USD');
      final m = HoldingMetrics(h, fx);

      expect(m.totalCostOriginal, Money(Decimal.parse('4000'), 'USD'));
      expect(m.marketValueOriginal, Money(Decimal.parse('5000'), 'USD'));
      expect(m.profitOriginal, Money(Decimal.parse('1000'), 'USD'));
      expect(m.profitPercentOriginal, closeTo(25.0, 0.01));
    });

    test('quote 缺失 → marketValue/profit/profitPercent 都是 null', () {
      final h = makeHolding(quote: null);
      const fx = FxConverter(rates: null, baseCurrency: 'USD');
      final m = HoldingMetrics(h, fx);

      expect(m.marketValueOriginal, isNull);
      expect(m.profitOriginal, isNull);
      expect(m.profitPercentOriginal, isNull);
      // totalCost 仍可算
      expect(m.totalCostOriginal, Money(Decimal.parse('4000'), 'USD'));
    });
  });

  group('FxRouteKind 路径分类', () {
    test('cash 同币种 → sameCurrency', () {
      final h = makeHolding(
        asset: makeAsset(category: AssetCategory.cash, currency: 'CNY'),
      );
      const fx = FxConverter(rates: null, baseCurrency: 'CNY');
      expect(HoldingMetrics(h, fx).fxRoute, FxRouteKind.sameCurrency);
    });

    test('cash 跨币种 → cashCrossCurrency', () {
      final h = makeHolding(
        asset: makeAsset(category: AssetCategory.cash, currency: 'USD'),
      );
      const fx = FxConverter(rates: null, baseCurrency: 'CNY');
      expect(HoldingMetrics(h, fx).fxRoute, FxRouteKind.cashCrossCurrency);
    });

    test('普通资产 + 同币种 → sameCurrency', () {
      final h = makeHolding(
        asset: makeAsset(currency: 'USD'),
        quote: makeQuote(),
      );
      const fx = FxConverter(rates: null, baseCurrency: 'USD');
      expect(HoldingMetrics(h, fx).fxRoute, FxRouteKind.sameCurrency);
    });

    test('普通资产 + 跨币种 → normalAsset', () {
      final h = makeHolding(quote: makeQuote()); // NVDA USD
      final fx = FxConverter(rates: cnyRates(), baseCurrency: 'CNY');
      expect(HoldingMetrics(h, fx).fxRoute, FxRouteKind.normalAsset);
    });

    test('quote 缺失 → unsupported', () {
      final h = makeHolding(quote: null);
      const fx = FxConverter(rates: null, baseCurrency: 'CNY');
      expect(HoldingMetrics(h, fx).fxRoute, FxRouteKind.unsupported);
    });
  });

  group('Base 视角:profitInBase + returnPercentInBase', () {
    test('普通资产 NVDA(USD) + base=CNY:profit 折算 + pct 不变', () {
      // profit 原币 $1000,USD/CNY rate 0.139 → 1000/0.139 ≈ 7194 CNY
      final h = makeHolding(quote: makeQuote(price: '500'));
      final fx = FxConverter(rates: cnyRates(), baseCurrency: 'CNY');
      final m = HoldingMetrics(h, fx);

      expect(m.profitInBase()?.amount.toDouble(), closeTo(7194, 1));
      expect(m.profitInBase()?.currency, 'CNY');
      // 收益率不变,因为分子分母都被 FX 折算
      expect(m.returnPercentInBase(), closeTo(25.0, 0.01));
    });

    test('cash 同币种 → profit=0,return%=0', () {
      // 持有 1000 CNY, base=CNY
      final h = makeHolding(
        asset: makeAsset(
          category: AssetCategory.cash,
          currency: 'CNY',
          quantity: '1',
          costPrice: '1000',
        ),
        quote: null, // cash 没 quote
      );
      const fx = FxConverter(rates: null, baseCurrency: 'CNY');
      final m = HoldingMetrics(h, fx);

      expect(m.profitInBase(), Money.zero('CNY'));
      // 同币种 cash 没有 profit% 概念,默认走 profitPercentOriginal = null
      // (因为 quote 缺失 marketValue=null,profitPercent=null)
      expect(m.returnPercentInBase(), isNull);
    });

    test('cash 跨币种(USD on CNY,fxStart=7.0,fxNow=7.194)', () {
      // 持有 1000 USD,base=CNY
      // quantity=1, costPrice=1000(cash 类约定:qty=1, cost=总额)
      // marketValueOrCost = 1 × 1000 = 1000(USD)
      final h = makeHolding(
        asset: makeAsset(
          category: AssetCategory.cash,
          currency: 'USD',
          quantity: '1',
          costPrice: '1000',
        ),
      );
      // FxRates 0.139 → 1 USD = 1/0.139 ≈ 7.194 CNY
      final fx = FxConverter(rates: cnyRates(), baseCurrency: 'CNY');
      final m = HoldingMetrics(h, fx);

      // 给 fxStart=7.0(假设 1 月前)
      // profit_base = 1000 × (7.194 - 7.0) = 194 CNY
      final profit = m.profitInBase(fxStartRate: Decimal.parse('7.0'));
      expect(profit?.amount.toDouble(), closeTo(194, 1));
      expect(profit?.currency, 'CNY');

      // returnPct = (7.194 - 7.0) / 7.0 × 100 ≈ 2.77%
      final pct = m.returnPercentInBase(fxStartRate: Decimal.parse('7.0'));
      expect(pct, closeTo(2.77, 0.05));
    });

    test('cash 跨币种 + 不传 fxStartRate → null(无法计算)', () {
      final h = makeHolding(
        asset: makeAsset(
          category: AssetCategory.cash,
          currency: 'USD',
          quantity: '1',
          costPrice: '1000',
        ),
      );
      final fx = FxConverter(rates: cnyRates(), baseCurrency: 'CNY');
      final m = HoldingMetrics(h, fx);

      expect(m.profitInBase(), isNull);
      expect(m.returnPercentInBase(), isNull);
    });

    test('unsupported(quote 缺失)→ profit/pct = null', () {
      final h = makeHolding(quote: null);
      final fx = FxConverter(rates: cnyRates(), baseCurrency: 'CNY');
      final m = HoldingMetrics(h, fx);

      expect(m.profitInBase(), isNull);
      expect(m.returnPercentInBase(), isNull);
    });
  });
}
