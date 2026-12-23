// recomputeHolding —— 从一个 asset 的全部交易流水重算"当前净持仓"。
//
// 背景:Asset.quantity / costPrice 是"当前持仓状态"的冗余快照。交易发生后
// (buy/sell/dividend/deposit/withdraw)必须重算这两个字段并回写,否则持仓
// 永远停留在建仓那一刻。回写由 TransactionRepository.insert/delete 收口触发。
//
// 纯函数、不依赖 Drift/Riverpod/Flutter,吃轻量 HoldingLeg,便于密集单测。

import 'package:decimal/decimal.dart';

import '../enums/transaction_type.dart';

/// 重算所需的单笔交易最小输入(从 Drift `Transaction` 行映射而来)。
class HoldingLeg {
  final TransactionType type;
  final Decimal quantity;
  final Decimal price;
  final Decimal amount;

  /// 业务日期,决定买卖结算先后(加权平均对顺序敏感)。
  final DateTime date;

  /// 同日稳定排序键(通常用 Transactions.id,保证录入顺序确定)。
  final int seq;

  const HoldingLeg({
    required this.type,
    required this.quantity,
    required this.price,
    required this.amount,
    required this.date,
    this.seq = 0,
  });
}

/// 重算结果:净持仓数量 + 加权平均成本单价。
class HoldingPosition {
  final Decimal quantity;
  final Decimal costPrice;
  const HoldingPosition(this.quantity, this.costPrice);
}

/// Decimal 除法:`/` 返回 Rational,截断到 20 位小数转回 Decimal。
Decimal _div(Decimal a, Decimal b) =>
    (a / b).toDecimal(scaleOnInfinitePrecision: 20);

/// 从全部流水重算净持仓 + 加权平均成本。
///
/// 持有型(isSingleAmount=false,stock/etf/fund/crypto/commodity):
///   - buy:      加仓;总成本 += qty×price,均价加权摊薄
///   - sell:     减仓;按"当前均价"结转成本(剩余均价不变);卖光则归零重置,
///               再次买入按新价重新计均价(不含已清仓历史)
///   - dividend: 现金分红,不影响持仓数量/成本(纯流水,给现金流统计用)
///   ⚠️ 手续费(fee)暂不计入成本,与建仓 costPrice 口径保持一致。
///
/// 单金额型(isSingleAmount=true,cash/other):quantity 恒 1,costPrice = 净余额
///   - deposit / dividend(利息收入): 余额 += amount
///   - withdraw:                     余额 -= amount
HoldingPosition recomputeHolding(
  List<HoldingLeg> legs, {
  required bool isSingleAmount,
}) {
  final sorted = [...legs]..sort((a, b) {
      final byDate = a.date.compareTo(b.date);
      return byDate != 0 ? byDate : a.seq.compareTo(b.seq);
    });

  if (isSingleAmount) {
    var net = Decimal.zero;
    for (final l in sorted) {
      switch (l.type) {
        case TransactionType.deposit:
        case TransactionType.dividend:
          net += l.amount;
        case TransactionType.withdraw:
          net -= l.amount;
        case TransactionType.buy:
        case TransactionType.sell:
          break; // 单金额类不该出现,忽略
      }
    }
    return HoldingPosition(Decimal.one, net);
  }

  var qty = Decimal.zero;
  var cost = Decimal.zero; // 当前持仓总成本
  for (final l in sorted) {
    switch (l.type) {
      case TransactionType.buy:
        qty += l.quantity;
        cost += l.quantity * l.price;
      case TransactionType.sell:
        if (qty > Decimal.zero) {
          final avg = _div(cost, qty);
          qty -= l.quantity;
          if (qty <= Decimal.zero) {
            qty = Decimal.zero;
            cost = Decimal.zero;
          } else {
            cost -= avg * l.quantity;
          }
        } else {
          // 无持仓却卖出 → 净持仓变负(数据异常,如实反映不掩盖)
          qty -= l.quantity;
        }
      case TransactionType.dividend:
        break; // 现金分红不动持仓
      case TransactionType.deposit:
      case TransactionType.withdraw:
        break; // 持有型不该出现,忽略
    }
  }

  final costPrice = qty > Decimal.zero ? _div(cost, qty) : Decimal.zero;
  return HoldingPosition(qty, costPrice);
}
