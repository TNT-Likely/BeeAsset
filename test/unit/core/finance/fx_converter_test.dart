// FxConverter 测试:同币种 / 跨币种 / 稳定币别名 / FX 缺失 / 未知币种。

import 'package:beeassets/core/finance/fx_converter.dart';
import 'package:beeassets/core/finance/types.dart';
import 'package:beeassets/services/price/price_models.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // 测试用 FxRates: 1 base = X target → amount(base) = amount / rates[target]
  // base=CNY, USD/CNY rate=0.139 (即 1 CNY = 0.139 USD,反过来 1 USD = 7.2 CNY)
  // 注:FxRates 约定 rate[USD] = 1 CNY 值多少 USD = 1/7.2 ≈ 0.1389
  final cnyRates = FxRates(
    base: 'CNY',
    rates: {
      'USD': Decimal.parse('0.139'),
      'JPY': Decimal.parse('21.5'),
      'HKD': Decimal.parse('1.08'),
    },
    fetchedAt: DateTime.utc(2026, 4, 28),
  );

  group('toBase', () {
    test('同币种 → amount 不变,只换 currency 标签', () {
      final fx = FxConverter(rates: cnyRates, baseCurrency: 'CNY');
      final m = Money(Decimal.parse('100'), 'CNY');
      final r = fx.toBase(m);
      expect(r.amount, Decimal.parse('100'));
      expect(r.currency, 'CNY');
    });

    test('跨币种 USD → CNY(rate=0.139)', () {
      final fx = FxConverter(rates: cnyRates, baseCurrency: 'CNY');
      final m = Money(Decimal.parse('100'), 'USD');
      final r = fx.toBase(m);
      // 100 USD / 0.139 = 719.42 CNY
      expect(r.amount.toDouble(), closeTo(719.42, 0.5));
      expect(r.currency, 'CNY');
    });

    test('稳定币 USDT → 走 USD rate', () {
      final fx = FxConverter(rates: cnyRates, baseCurrency: 'CNY');
      final m = Money(Decimal.parse('100'), 'USDT');
      final r = fx.toBase(m);
      // FxRates.convertToBase 内部把 USDT 映射到 USD,所以结果跟 USD 一样
      expect(r.amount.toDouble(), closeTo(719.42, 0.5));
      expect(r.currency, 'CNY');
    });

    test('rates 为 null → 1:1 降级,数值不变,标签换 base', () {
      const fx = FxConverter(rates: null, baseCurrency: 'CNY');
      final m = Money(Decimal.parse('100'), 'USD');
      final r = fx.toBase(m);
      expect(r.amount, Decimal.parse('100'));
      expect(r.currency, 'CNY');
    });

    test('未知币种 → 1:1 降级', () {
      final fx = FxConverter(rates: cnyRates, baseCurrency: 'CNY');
      final m = Money(Decimal.parse('100'), 'XYZ');
      final r = fx.toBase(m);
      expect(r.amount, Decimal.parse('100'));
      expect(r.currency, 'CNY');
    });

    test('大小写不敏感', () {
      final fx = FxConverter(rates: cnyRates, baseCurrency: 'cny');
      final m = Money(Decimal.parse('50'), 'CNY');
      final r = fx.toBase(m);
      expect(r.amount, Decimal.parse('50'));
    });
  });

  group('requiresFx', () {
    test('同币种 → false', () {
      final fx = FxConverter(rates: cnyRates, baseCurrency: 'CNY');
      expect(fx.requiresFx('CNY'), false);
      expect(fx.requiresFx('cny'), false);
    });

    test('跨币种 → true', () {
      final fx = FxConverter(rates: cnyRates, baseCurrency: 'CNY');
      expect(fx.requiresFx('USD'), true);
      expect(fx.requiresFx('JPY'), true);
    });

    test('USD base + USDT 持仓 → false(稳定币别名)', () {
      final fx = FxConverter(rates: cnyRates, baseCurrency: 'USD');
      expect(fx.requiresFx('USDT'), false);
      expect(fx.requiresFx('USDC'), false);
      expect(fx.requiresFx('DAI'), false);
    });

    test('CNY base + USDT 持仓 → true(USDT 跟 CNY 不同源,需要 FX)', () {
      final fx = FxConverter(rates: cnyRates, baseCurrency: 'CNY');
      expect(fx.requiresFx('USDT'), true);
    });
  });

  group('rateNow', () {
    test('同币种 → 1.0', () {
      final fx = FxConverter(rates: cnyRates, baseCurrency: 'CNY');
      expect(fx.rateNow('CNY'), Decimal.one);
    });

    test('跨币种 → FxRates.convertToBase(1, ccy)', () {
      final fx = FxConverter(rates: cnyRates, baseCurrency: 'CNY');
      // 1 USD = ? CNY → 1 / 0.139 = 7.194
      final r = fx.rateNow('USD');
      expect(r, isNotNull);
      expect(r!.toDouble(), closeTo(7.194, 0.01));
    });

    test('rates 为 null → null', () {
      const fx = FxConverter(rates: null, baseCurrency: 'CNY');
      expect(fx.rateNow('USD'), isNull);
    });

    test('未知币种 → null', () {
      final fx = FxConverter(rates: cnyRates, baseCurrency: 'CNY');
      expect(fx.rateNow('XYZ'), isNull);
    });
  });
}
