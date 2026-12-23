// PeriodCalculator 测试:cumulative 路径(all)+ marketWindow 路径(其他)+ 边界。

import 'package:beeassets/core/finance/fx_converter.dart';
import 'package:beeassets/core/finance/period_calculator.dart';
import 'package:beeassets/core/finance/portfolio_aggregator.dart';
import 'package:beeassets/core/finance/range_mapping.dart';
import 'package:beeassets/core/finance/types.dart';
import 'package:flutter_test/flutter_test.dart';

import '_helpers.dart';

void main() {
  group('range == all → cumulative 路径', () {
    test('用 portfolio.totalProfit + cumulativeReturnPercent', () {
      // NVDA 10×400 cost,quote 500 → profit = 1000 USD,pct = 25%
      final holdings = [makeHolding(quote: makeQuote(price: '500'))];
      const fx = FxConverter(rates: null, baseCurrency: 'USD');
      final agg = PortfolioAggregator(holdings, fx);

      final c = PeriodCalculator(
        trendSeries: const [],  // all 周期不读 trendSeries
        portfolio: agg,
        range: DashboardRange.all,
      );
      final pc = c.computeChange();

      expect(pc, isNotNull);
      expect(pc!.semantic, PeriodSemantic.cumulative);
      expect(pc.rate.percent, closeTo(25.0, 0.01));
      expect(pc.rate.delta.amount.toDouble(), closeTo(1000, 0.01));
    });

    test('totalProfit=null → null', () {
      // 全 quote 缺失 → totalProfit null
      final holdings = [makeHolding(quote: null)];
      const fx = FxConverter(rates: null, baseCurrency: 'USD');
      final agg = PortfolioAggregator(holdings, fx);
      final c = PeriodCalculator(
        trendSeries: const [],
        portfolio: agg,
        range: DashboardRange.all,
      );
      expect(c.computeChange(), isNull);
    });
  });

  group('range != all → marketWindow 路径', () {
    test('trend series 端点差', () {
      // series: [1000, 1100],端点差 100,pct = 10%
      const fx = FxConverter(rates: null, baseCurrency: 'USD');
      final agg = PortfolioAggregator(
        [makeHolding(quote: makeQuote())],
        fx,
      );
      final c = PeriodCalculator(
        trendSeries: const [1000, 1050, 1100],
        portfolio: agg,
        range: DashboardRange.m1,
      );
      final pc = c.computeChange();

      expect(pc, isNotNull);
      expect(pc!.semantic, PeriodSemantic.marketWindow);
      expect(pc.rate.percent, closeTo(10.0, 0.01));
      expect(pc.rate.delta.amount.toDouble(), closeTo(100, 0.01));
      expect(pc.rate.delta.currency, 'USD');
    });

    test('series.length < 2 → null', () {
      const fx = FxConverter(rates: null, baseCurrency: 'USD');
      final agg = PortfolioAggregator(
        [makeHolding(quote: makeQuote())],
        fx,
      );
      final c = PeriodCalculator(
        trendSeries: const [1000],
        portfolio: agg,
        range: DashboardRange.m1,
      );
      expect(c.computeChange(), isNull);
    });

    test('start = 0 → null(避免除零)', () {
      const fx = FxConverter(rates: null, baseCurrency: 'USD');
      final agg = PortfolioAggregator(
        [makeHolding(quote: makeQuote())],
        fx,
      );
      final c = PeriodCalculator(
        trendSeries: const [0, 100],
        portfolio: agg,
        range: DashboardRange.m1,
      );
      expect(c.computeChange(), isNull);
    });

    test('跌幅:start > end → percent 为负', () {
      const fx = FxConverter(rates: null, baseCurrency: 'USD');
      final agg = PortfolioAggregator(
        [makeHolding(quote: makeQuote())],
        fx,
      );
      final c = PeriodCalculator(
        trendSeries: const [1000, 900],
        portfolio: agg,
        range: DashboardRange.m1,
      );
      final pc = c.computeChange();
      expect(pc!.rate.percent, closeTo(-10.0, 0.01));
      expect(pc.rate.delta.amount.toDouble(), closeTo(-100, 0.01));
    });
  });
}
