// PortfolioAggregator 测试:多 holding 累加 + 多币种 + today 涨跌 + 配置。

import 'package:beeassets/core/enums/asset_category.dart';
import 'package:beeassets/core/finance/fx_converter.dart';
import 'package:beeassets/core/finance/portfolio_aggregator.dart';
import 'package:beeassets/core/finance/types.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';

import '_helpers.dart';

void main() {
  group('totalValueInBase / totalCostInBase', () {
    test('单币种 多 holding 累加', () {
      // NVDA: 10 × $400 = 4000 cost, 10 × $500 = 5000 mv
      // AAPL: 5 × $200 = 1000 cost, 5 × $250 = 1250 mv
      final holdings = [
        makeHolding(
          asset: makeAsset(symbol: 'NVDA', quantity: '10', costPrice: '400'),
          quote: makeQuote(price: '500'),
        ),
        makeHolding(
          asset: makeAsset(
            id: 2,
            symbol: 'AAPL',
            quantity: '5',
            costPrice: '200',
          ),
          quote: makeQuote(symbol: 'AAPL', price: '250'),
        ),
      ];
      const fx = FxConverter(rates: null, baseCurrency: 'USD');
      final agg = PortfolioAggregator(holdings, fx);

      expect(agg.totalCostInBase, Money(Decimal.parse('5000'), 'USD'));
      expect(agg.totalValueInBase, Money(Decimal.parse('6250'), 'USD'));
    });

    test('多币种 NVDA(USD) + 银行(CNY)折 base', () {
      // NVDA mv 5000 USD → 5000/0.139 ≈ 35971 CNY
      // 银行 mv 10000 CNY
      // 总 mv ≈ 45971 CNY
      final holdings = [
        makeHolding(
          asset: makeAsset(quantity: '10', costPrice: '400'),
          quote: makeQuote(price: '500'),
        ),
        makeHolding(
          asset: makeAsset(
            id: 2,
            symbol: 'BANK',
            category: AssetCategory.cash,
            currency: 'CNY',
            quantity: '1',
            costPrice: '10000',
          ),
        ),
      ];
      final fx = FxConverter(rates: cnyRates(), baseCurrency: 'CNY');
      final agg = PortfolioAggregator(holdings, fx);

      expect(agg.totalValueInBase.currency, 'CNY');
      expect(agg.totalValueInBase.amount.toDouble(), closeTo(45971, 5));
    });
  });

  group('totalProfitInBase / cumulativeReturnPercent', () {
    test('普通资产累计 profit + pct', () {
      // NVDA profit = 1000 USD, cost = 4000 USD
      // pct = 1000 / 4000 = 25%
      final holdings = [
        makeHolding(quote: makeQuote(price: '500')),
      ];
      const fx = FxConverter(rates: null, baseCurrency: 'USD');
      final agg = PortfolioAggregator(holdings, fx);

      expect(agg.totalProfitInBase, Money(Decimal.parse('1000'), 'USD'));
      expect(agg.cumulativeReturnPercent, closeTo(25.0, 0.01));
    });

    test('quote 缺失的 holding 不参与 profit 累加', () {
      final holdings = [
        makeHolding(quote: makeQuote(price: '500')), // profit=1000
        makeHolding(
          asset: makeAsset(id: 2, symbol: 'X', costPrice: '50'),
          quote: null, // 跳过
        ),
      ];
      const fx = FxConverter(rates: null, baseCurrency: 'USD');
      final agg = PortfolioAggregator(holdings, fx);

      // profit 只算到 NVDA 的
      expect(agg.totalProfitInBase, Money(Decimal.parse('1000'), 'USD'));
    });

    test('全部 quote 缺失 → totalProfit=null', () {
      final holdings = [
        makeHolding(quote: null),
        makeHolding(asset: makeAsset(id: 2), quote: null),
      ];
      const fx = FxConverter(rates: null, baseCurrency: 'USD');
      final agg = PortfolioAggregator(holdings, fx);

      expect(agg.totalProfitInBase, isNull);
      expect(agg.cumulativeReturnPercent, isNull);
    });

    test('totalCost=0 → cumulativeReturnPercent=null(避免除零)', () {
      final holdings = [
        makeHolding(
          asset: makeAsset(quantity: '10', costPrice: '0'),
          quote: makeQuote(price: '500'),
        ),
      ];
      const fx = FxConverter(rates: null, baseCurrency: 'USD');
      expect(PortfolioAggregator(holdings, fx).cumulativeReturnPercent, isNull);
    });
  });

  group('todayChange', () {
    test('单 holding 单币种', () {
      // NVDA 10 股 × $500 mv,dayChangePct=2 → delta = 100 USD,
      // yesterday = 4900,pct = 100/4900 ≈ 2.04%
      final holdings = [
        makeHolding(
          quote: makeQuote(price: '500', dayChangePercent: '2'),
        ),
      ];
      const fx = FxConverter(rates: null, baseCurrency: 'USD');
      final agg = PortfolioAggregator(holdings, fx);

      final tc = agg.todayChange;
      expect(tc, isNotNull);
      expect(tc!.amount.amount.toDouble(), closeTo(100, 0.01));
      expect(tc.percent, closeTo(2.04, 0.01));
    });

    test('多币种 不同涨跌方向 用金额累加避免 % 错', () {
      // NVDA: 1 股 × $1000 mv,涨 1% → +$10 / 0.139 ≈ +71.94 CNY
      // 0700.HK: 1 股 × HK$1000 mv,跌 1% → -HK$10 / 1.08 ≈ -9.26 CNY
      // 总 delta ≈ 62.68 CNY
      // 总 today = 1000/0.139 + 1000/1.08 ≈ 7194 + 925.93 = 8120 CNY
      // 总 yesterday = 8120 - 62.68 ≈ 8057
      // pct = 62.68 / 8057 ≈ 0.78%
      final holdings = [
        makeHolding(
          asset: makeAsset(quantity: '1', costPrice: '900'),
          quote: makeQuote(price: '1000', dayChangePercent: '1'),
        ),
        makeHolding(
          asset: makeAsset(
            id: 2,
            symbol: '0700.HK',
            currency: 'HKD',
            quantity: '1',
            costPrice: '900',
          ),
          quote: makeQuote(
            symbol: '0700.HK',
            price: '1000',
            currency: 'HKD',
            dayChangePercent: '-1',
          ),
        ),
      ];
      final fx = FxConverter(rates: cnyRates(), baseCurrency: 'CNY');
      final tc = PortfolioAggregator(holdings, fx).todayChange;

      expect(tc, isNotNull);
      expect(tc!.amount.currency, 'CNY');
      expect(tc.amount.amount.toDouble(), closeTo(62.68, 1));
      expect(tc.percent, closeTo(0.78, 0.05));
    });

    test('全部 dayChangePercent 缺失 → null', () {
      final holdings = [
        makeHolding(quote: makeQuote(price: '500')), // 无 dayChange
      ];
      const fx = FxConverter(rates: null, baseCurrency: 'USD');
      expect(PortfolioAggregator(holdings, fx).todayChange, isNull);
    });
  });

  group('allocation / hasMultipleCurrencies', () {
    test('按 category 聚合占比,降序', () {
      final holdings = [
        // stock: 5000 USD ≈ 35971 CNY (78%)
        makeHolding(quote: makeQuote(price: '500')),
        // cash: 10000 CNY (22%)
        makeHolding(
          asset: makeAsset(
            id: 2,
            symbol: 'BANK',
            category: AssetCategory.cash,
            currency: 'CNY',
            quantity: '1',
            costPrice: '10000',
          ),
        ),
      ];
      final fx = FxConverter(rates: cnyRates(), baseCurrency: 'CNY');
      final alloc = PortfolioAggregator(holdings, fx).allocation;

      expect(alloc.length, 2);
      expect(alloc.first.category, AssetCategory.stock);
      expect(alloc.first.percent, closeTo(78, 1));
      expect(alloc.last.category, AssetCategory.cash);
      expect(alloc.last.percent, closeTo(22, 1));
    });

    test('空持仓 → allocation=[]', () {
      const fx = FxConverter(rates: null, baseCurrency: 'CNY');
      expect(const PortfolioAggregator([], fx).allocation, isEmpty);
    });

    test('hasMultipleCurrencies 检测', () {
      final fx = FxConverter(rates: cnyRates(), baseCurrency: 'CNY');

      // 全 CNY → false
      final cnyOnly = [
        makeHolding(
          asset: makeAsset(currency: 'CNY'),
          quote: makeQuote(currency: 'CNY'),
        ),
      ];
      expect(PortfolioAggregator(cnyOnly, fx).hasMultipleCurrencies, false);

      // 含 USD → true
      final mixed = [
        makeHolding(quote: makeQuote()),
        makeHolding(
          asset: makeAsset(id: 2, currency: 'CNY'),
          quote: makeQuote(currency: 'CNY'),
        ),
      ];
      expect(PortfolioAggregator(mixed, fx).hasMultipleCurrencies, true);
    });
  });

  // ─── 跨币种比较 / 排序口径 ───
  //
  // 原始币种金额不能直接比：$2 万和 ¥3 万不是一个量级。市值排序、Top 持仓
  // 都必须用「折算到基准货币之后」的值，和 totalValueInBase 同一口径。
  group('baseValueOf / sortedByBaseValueDesc', () {
    // 1 CNY = 0.14 USD，即 1 USD ≈ 7.142857 CNY
    FxConverter fxAt14() => FxConverter(
          rates: cnyRates(usdRate: Decimal.parse('0.14')),
          baseCurrency: 'CNY',
        );

    final usdCash = makeHolding(
      asset: makeAsset(
        id: 1,
        symbol: 'USD-CASH',
        category: AssetCategory.cash,
        currency: 'USD',
        quantity: '1',
        costPrice: '20000',
      ),
    );
    final cnyCash = makeHolding(
      asset: makeAsset(
        id: 2,
        symbol: 'CNY-CASH',
        category: AssetCategory.cash,
        currency: 'CNY',
        quantity: '1',
        costPrice: '30000',
      ),
    );

    test('baseValueOf：原始币种金额折算到 base', () {
      final fx = fxAt14();
      final agg = PortfolioAggregator([usdCash, cnyCash], fx);

      // 20000 USD ÷ 0.14 ≈ 142857 CNY
      expect(agg.baseValueOf(usdCash).toDouble(), closeTo(142857.14, 0.01));
      // 同币种原样
      expect(agg.baseValueOf(cnyCash), Decimal.parse('30000'));
    });

    test('行情缺失的 holding 回退成本再折算', () {
      final noQuote = makeHolding(
        asset: makeAsset(
          id: 3,
          symbol: 'NOQUOTE',
          quantity: '10',
          costPrice: '14',
        ),
      );
      final fx = fxAt14();

      expect(
        PortfolioAggregator([noQuote], fx).baseValueOf(noQuote).toDouble(),
        closeTo(1000, 0.01), // 10 × 14 USD ÷ 0.14
      );
    });

    test('rates 未加载 → 1:1 降级（与 totalValueInBase 口径一致）', () {
      const fx = FxConverter(rates: null, baseCurrency: 'CNY');
      final agg = PortfolioAggregator([usdCash], fx);

      expect(agg.baseValueOf(usdCash), Decimal.parse('20000'));
      expect(agg.baseValueOf(usdCash), agg.totalValueInBase.amount);
    });

    test('原始金额大 ≠ base 金额大：排序按 base 口径', () {
      // 原始金额：CNY-CASH 30000 > USD-CASH 20000
      // base 金额：USD-CASH ≈ 142857 > CNY-CASH 30000
      final fx = fxAt14();
      final agg = PortfolioAggregator([cnyCash, usdCash], fx);

      expect(
        agg.sortedByBaseValueDesc().map((h) => h.symbol).toList(),
        ['USD-CASH', 'CNY-CASH'],
      );
    });

    test('不改动传入的列表', () {
      final fx = fxAt14();
      final input = [cnyCash, usdCash];

      PortfolioAggregator(input, fx).sortedByBaseValueDesc();

      expect(input.map((h) => h.symbol).toList(), ['CNY-CASH', 'USD-CASH']);
    });

    test('可以给一组与构造时不同的 holding 排序', () {
      final fx = fxAt14();
      final agg = PortfolioAggregator(const [], fx);

      expect(
        agg.sortedByBaseValueDesc([cnyCash, usdCash]).map((h) => h.symbol),
        ['USD-CASH', 'CNY-CASH'],
      );
    });
  });
}
