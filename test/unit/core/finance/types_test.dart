// Money / ReturnRate 值对象的基础行为测试。

import 'package:beeassets/core/finance/types.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Money', () {
    test('zero 工厂', () {
      final m = Money.zero('USD');
      expect(m.amount, Decimal.zero);
      expect(m.currency, 'USD');
      expect(m.isZero, true);
    });

    test('同币种相加', () {
      final a = Money(Decimal.parse('100'), 'USD');
      final b = Money(Decimal.parse('50'), 'USD');
      expect((a + b).amount, Decimal.parse('150'));
      expect((a + b).currency, 'USD');
    });

    test('同币种相减', () {
      final a = Money(Decimal.parse('100'), 'USD');
      final b = Money(Decimal.parse('30'), 'USD');
      expect((a - b).amount, Decimal.parse('70'));
    });

    test('跨币种相加抛异常', () {
      final usd = Money(Decimal.parse('100'), 'USD');
      final cny = Money(Decimal.parse('700'), 'CNY');
      expect(() => usd + cny, throwsA(isA<ArgumentError>()));
    });

    test('isZero / isNegative / isPositive', () {
      expect(Money(Decimal.zero, 'USD').isZero, true);
      expect(Money(Decimal.parse('-10'), 'USD').isNegative, true);
      expect(Money(Decimal.parse('10'), 'USD').isPositive, true);
    });

    test('abs() 取绝对值', () {
      expect(
        Money(Decimal.parse('-50'), 'USD').abs().amount,
        Decimal.parse('50'),
      );
      expect(
        Money(Decimal.parse('50'), 'USD').abs().amount,
        Decimal.parse('50'),
      );
    });

    test('==(大小写不敏感)', () {
      expect(
        Money(Decimal.parse('100'), 'USD'),
        Money(Decimal.parse('100'), 'usd'),
      );
    });
  });

  group('ReturnRate', () {
    test('isUp / isDown 按 percent 判断', () {
      final up = ReturnRate(
        delta: Money(Decimal.parse('10'), 'USD'),
        percent: 5.0,
      );
      expect(up.isUp, true);
      expect(up.isDown, false);

      final down = ReturnRate(
        delta: Money(Decimal.parse('-5'), 'USD'),
        percent: -2.5,
      );
      expect(down.isUp, false);
      expect(down.isDown, true);

      // 0% 算"涨"(平)
      final flat = ReturnRate(
        delta: Money(Decimal.zero, 'USD'),
        percent: 0,
      );
      expect(flat.isUp, true);
    });
  });
}
