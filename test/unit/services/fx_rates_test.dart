// FxRates 纯函数单测：fromJson 解析 + convertToBase 约定。
//
// 约定复盘（重要，接口会被 UI 直接用）：
//   frankfurter 返 `{base: 'CNY', rates: {USD: 0.1385}}` 意思是
//   "1 CNY = 0.1385 USD"。所以 x USD → y CNY 是 y = x / 0.1385。

import 'package:beeassets/services/price/price_models.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FxRates.fromJson', () {
    test('合法 JSON → 正常解析，base 自身 = 1', () {
      final r = FxRates.fromJson({
        'base': 'cny',
        'fetchedAt': '2026-04-25T00:00:00Z',
        'rates': {'USD': '0.1385', 'HKD': '1.08', 'CNY': '1'},
      });
      expect(r.base, 'CNY');
      expect(r.rates['USD'], Decimal.parse('0.1385'));
      expect(r.rates['HKD'], Decimal.parse('1.08'));
      expect(r.rates['CNY'], Decimal.one);
      expect(r.fetchedAt.year, 2026);
    });

    test('num 类型的 rate 也接受', () {
      final r = FxRates.fromJson({
        'base': 'CNY',
        'fetchedAt': '2026-04-25T00:00:00Z',
        'rates': {'USD': 0.1385},
      });
      expect(r.rates['USD'], Decimal.parse('0.1385'));
    });

    test('missing base → 抛 PriceParseException', () {
      expect(
        () => FxRates.fromJson({
          'fetchedAt': '2026-04-25T00:00:00Z',
          'rates': {'USD': '0.1385'},
        }),
        throwsA(isA<PriceParseException>()),
      );
    });

    test('非法 rate（负 / 0 / 非数字）→ 被跳过', () {
      final r = FxRates.fromJson({
        'base': 'CNY',
        'fetchedAt': '2026-04-25T00:00:00Z',
        'rates': {
          'USD': '0.1385',
          'BAD': '-1',
          'ZERO': '0',
          'NAN': 'hello',
        },
      });
      expect(r.rates.containsKey('USD'), isTrue);
      expect(r.rates.containsKey('BAD'), isFalse);
      expect(r.rates.containsKey('ZERO'), isFalse);
      expect(r.rates.containsKey('NAN'), isFalse);
    });
  });

  group('FxRates.convertToBase', () {
    late FxRates rates;
    setUp(() {
      rates = FxRates(
        base: 'CNY',
        rates: {
          'CNY': Decimal.one,
          'USD': Decimal.parse('0.1385'),
          'HKD': Decimal.parse('1.08'),
        },
        fetchedAt: DateTime(2026, 4, 25),
      );
    });

    test('base → base → 原值', () {
      expect(
        rates.convertToBase(Decimal.parse('1000'), 'CNY').toString(),
        '1000',
      );
    });

    test('USD → CNY：100 / 0.1385 ≈ 722.02', () {
      final r = rates.convertToBase(Decimal.parse('100'), 'USD');
      expect(r, isNotNull);
      expect(r!.toDouble(), closeTo(722.02, 0.05));
    });

    test('小写输入也兼容', () {
      expect(rates.convertToBase(Decimal.parse('1'), 'usd'), isNotNull);
    });

    test('未知币种 → null', () {
      expect(rates.convertToBase(Decimal.parse('1'), 'XYZ'), isNull);
    });
  });
}
