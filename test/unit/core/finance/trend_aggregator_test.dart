// trend_aggregator 测试:多 holding × 多日期聚合 + cutoff 切片 + FX 路径分流。

import 'package:beeassets/core/enums/asset_category.dart';
import 'package:beeassets/core/finance/fx_converter.dart';
import 'package:beeassets/core/finance/trend_aggregator.dart';
import 'package:beeassets/services/price/price_models.dart';
import 'package:flutter_test/flutter_test.dart';

import '_helpers.dart';

void main() {
  HistoryPoint hp(DateTime t, double close) =>
      HistoryPoint(time: t, close: close);

  test('单 holding + 5 天 history → cutoff 全在,5 个点', () {
    final h = makeHolding(quote: makeQuote(price: '500'));
    final dates = List.generate(
      5,
      (i) => DateTime.utc(2026, 4, 24 + i),
    );
    final hist = [
      for (var i = 0; i < 5; i++) hp(dates[i], 100.0 + i),
    ];
    const fx = FxConverter(rates: null, baseCurrency: 'USD');
    final out = aggregateHistoryToTrend(
      holdings: [h],
      perHist: [hist],
      sortedDates: dates,
      cutoff: dates.first,
      fx: fx,
    );

    expect(out.length, 5);
    // qty=10, day0 close=100 → 10×100=1000
    expect(out.first, 1000);
    // day4 close=104 → 10×104=1040
    expect(out.last, 1040);
  });

  test('cutoff 切片:cutoff 之前不输出', () {
    final h = makeHolding(quote: makeQuote(price: '500'));
    final dates = List.generate(
      5,
      (i) => DateTime.utc(2026, 4, 24 + i),
    );
    final hist = [for (var i = 0; i < 5; i++) hp(dates[i], 100.0 + i)];
    const fx = FxConverter(rates: null, baseCurrency: 'USD');
    final out = aggregateHistoryToTrend(
      holdings: [h],
      perHist: [hist],
      sortedDates: dates,
      cutoff: dates[2], // 从第 3 天开始输出
      fx: fx,
    );

    expect(out.length, 3);
    // day2 close=102 → 10×102=1020
    expect(out.first, 1020);
  });

  test('多 holding 不同长度 history → 前向填充 lastClose', () {
    // h1: 3 天数据;h2: 只在第 2 天有数据
    final dates = [
      DateTime.utc(2026, 4, 24),
      DateTime.utc(2026, 4, 25),
      DateTime.utc(2026, 4, 26),
    ];
    final h1 = makeHolding(
      asset: makeAsset(quantity: '10'),
      quote: makeQuote(),
    );
    final h2 = makeHolding(
      asset: makeAsset(id: 2, symbol: 'AAPL', quantity: '5'),
      quote: makeQuote(symbol: 'AAPL'),
    );
    const fx = FxConverter(rates: null, baseCurrency: 'USD');
    final out = aggregateHistoryToTrend(
      holdings: [h1, h2],
      perHist: [
        [hp(dates[0], 100), hp(dates[1], 110), hp(dates[2], 120)],
        [hp(dates[1], 200)], // 只有 day 1
      ],
      sortedDates: dates,
      cutoff: dates.first,
      fx: fx,
    );

    expect(out.length, 3);
    // day 0:h1=10×100=1000, h2 没数据用 baseline = marketValueOrCost(USD)
    //   AAPL marketValue = 5 × 500 = 2500 USD,baseline=2500
    expect(out[0], closeTo(1000 + 2500, 0.01));
    // day 1:h1=10×110=1100, h2=5×200=1000
    expect(out[1], closeTo(1100 + 1000, 0.01));
    // day 2:h1=10×120=1200, h2 用 lastClose=200 → 5×200=1000
    expect(out[2], closeTo(1200 + 1000, 0.01));
  });

  test('cash 跨币种 走 FX 路径(close 是汇率,不再 FX)', () {
    final h = makeHolding(
      asset: makeAsset(
        category: AssetCategory.cash,
        currency: 'USD',
        quantity: '1',
        costPrice: '1000',
      ),
    );
    final dates = [
      DateTime.utc(2026, 4, 24),
      DateTime.utc(2026, 4, 25),
    ];
    // close = 当日 1 USD 等多少 CNY(汇率)
    final hist = [hp(dates[0], 7.0), hp(dates[1], 7.2)];
    final fx = FxConverter(rates: cnyRates(), baseCurrency: 'CNY');
    final out = aggregateHistoryToTrend(
      holdings: [h],
      perHist: [hist],
      sortedDates: dates,
      cutoff: dates.first,
      fx: fx,
    );

    expect(out.length, 2);
    // qty=1, value = 1 × 7.0 = 7.0 CNY,**不再 FX**(已经是 base)
    expect(out[0], closeTo(7.0, 0.01));
    expect(out[1], closeTo(7.2, 0.01));
  });

  test('普通跨币种资产:close × FX 折 base', () {
    // NVDA 10 股,close 100 USD → 10×100=1000 USD → 1000/0.139 ≈ 7194 CNY
    final h = makeHolding(quote: makeQuote(price: '100'));
    final dates = [DateTime.utc(2026, 4, 24)];
    final hist = [hp(dates[0], 100)];
    final fx = FxConverter(rates: cnyRates(), baseCurrency: 'CNY');
    final out = aggregateHistoryToTrend(
      holdings: [h],
      perHist: [hist],
      sortedDates: dates,
      cutoff: dates.first,
      fx: fx,
    );
    expect(out.length, 1);
    expect(out[0], closeTo(7194, 5));
  });

  test('history 全空 → 全部用 baseline', () {
    final h = makeHolding(quote: makeQuote(price: '500'));
    // 没数据但 sortedDates 也空 → 输出空
    const fx = FxConverter(rates: null, baseCurrency: 'USD');
    final out = aggregateHistoryToTrend(
      holdings: [h],
      perHist: const [<HistoryPoint>[]],
      sortedDates: const [],
      cutoff: DateTime.utc(2026, 1, 1),
      fx: fx,
    );
    expect(out, isEmpty);
  });
}
