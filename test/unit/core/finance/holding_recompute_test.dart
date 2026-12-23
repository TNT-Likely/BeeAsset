// recomputeHolding 纯函数单测:从交易流水重算净持仓 + 加权平均成本。
//
// 覆盖 bug 复现(买100卖100清零)+ 加仓摊薄 + 部分卖出 + 卖光重置 +
// 现金分红不动持仓 + 空流水 + 乱序录入 + cash 存取。

import 'package:beeassets/core/enums/transaction_type.dart';
import 'package:beeassets/core/finance/holding_recompute.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Decimal d(String s) => Decimal.parse(s);

  HoldingLeg leg(
    TransactionType type, {
    String qty = '0',
    String price = '0',
    String? amount,
    int day = 1,
  }) {
    final q = d(qty);
    final p = d(price);
    return HoldingLeg(
      type: type,
      quantity: q,
      price: p,
      amount: amount != null ? d(amount) : q * p,
      date: DateTime(2026, 1, day),
      seq: day,
    );
  }

  group('持有型(stock/etf/fund/crypto/commodity)', () {
    test('bug 复现:买100股 + 卖100股 → 持仓和成本都清零', () {
      final pos = recomputeHolding(
        [
          leg(TransactionType.buy, qty: '100', price: '1700', day: 1),
          leg(TransactionType.sell, qty: '100', price: '1800', day: 2),
        ],
        isSingleAmount: false,
      );
      expect(pos.quantity, d('0'));
      expect(pos.costPrice, d('0'));
    });

    test('加仓 → 加权平均成本摊薄', () {
      // 100@10 + 100@20 → 200 股, 均价 15
      final pos = recomputeHolding(
        [
          leg(TransactionType.buy, qty: '100', price: '10', day: 1),
          leg(TransactionType.buy, qty: '100', price: '20', day: 2),
        ],
        isSingleAmount: false,
      );
      expect(pos.quantity, d('200'));
      expect(pos.costPrice, d('15'));
    });

    test('部分卖出 → 剩余数量减少,均价不变', () {
      // 100@10 卖 50 → 剩 50 股, 均价还是 10
      final pos = recomputeHolding(
        [
          leg(TransactionType.buy, qty: '100', price: '10', day: 1),
          leg(TransactionType.sell, qty: '50', price: '99', day: 2),
        ],
        isSingleAmount: false,
      );
      expect(pos.quantity, d('50'));
      expect(pos.costPrice, d('10'));
    });

    test('卖光再买 → 成本按新买入重置(不含已清仓的历史)', () {
      // 100@10 卖100(清仓) 再买100@20 → 100 股, 均价 20
      final pos = recomputeHolding(
        [
          leg(TransactionType.buy, qty: '100', price: '10', day: 1),
          leg(TransactionType.sell, qty: '100', price: '15', day: 2),
          leg(TransactionType.buy, qty: '100', price: '20', day: 3),
        ],
        isSingleAmount: false,
      );
      expect(pos.quantity, d('100'));
      expect(pos.costPrice, d('20'));
    });

    test('现金分红不改变持仓数量与成本', () {
      final pos = recomputeHolding(
        [
          leg(TransactionType.buy, qty: '100', price: '10', day: 1),
          leg(TransactionType.dividend, amount: '50', day: 2),
        ],
        isSingleAmount: false,
      );
      expect(pos.quantity, d('100'));
      expect(pos.costPrice, d('10'));
    });

    test('空流水 → 零持仓', () {
      final pos = recomputeHolding([], isSingleAmount: false);
      expect(pos.quantity, d('0'));
      expect(pos.costPrice, d('0'));
    });

    test('乱序录入按日期结算(list 里 sell 在前也应先结买入)', () {
      final pos = recomputeHolding(
        [
          leg(TransactionType.sell, qty: '100', price: '15', day: 2),
          leg(TransactionType.buy, qty: '100', price: '10', day: 1),
        ],
        isSingleAmount: false,
      );
      expect(pos.quantity, d('0'));
      expect(pos.costPrice, d('0'));
    });
  });

  group('单金额型(cash/other)', () {
    test('存入 + 取出 → 余额 = 净额,数量恒 1', () {
      // deposit 1000, withdraw 300 → 余额 700
      final pos = recomputeHolding(
        [
          leg(TransactionType.deposit, amount: '1000', day: 1),
          leg(TransactionType.withdraw, amount: '300', day: 2),
        ],
        isSingleAmount: true,
      );
      expect(pos.quantity, d('1'));
      expect(pos.costPrice, d('700'));
    });

    test('利息收入(dividend)计入余额', () {
      final pos = recomputeHolding(
        [
          leg(TransactionType.deposit, amount: '1000', day: 1),
          leg(TransactionType.dividend, amount: '50', day: 2),
        ],
        isSingleAmount: true,
      );
      expect(pos.quantity, d('1'));
      expect(pos.costPrice, d('1050'));
    });
  });
}
