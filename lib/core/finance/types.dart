// Finance 层共享数据类型。
//
// 这里只放纯值对象 / 枚举,不依赖 Riverpod / Drift / Flutter,可独立单测。
// 按 CLAUDE.md 分层:core 不依赖任何上游(features/services/data),所以
// finance 计算永远是确定函数(给定输入 → 同一输出),适合密集单测覆盖。

import 'package:decimal/decimal.dart';

/// 带币种的金额。跨层传值时强制把 currency 一起带,避免"3 + 5 = 8 但实际是
/// 3 USD + 5 CNY"的语义错误。
///
/// 同币种才能加减,跨币种走 [FxConverter] 折算。
class Money {
  final Decimal amount;
  final String currency;
  const Money(this.amount, this.currency);

  factory Money.zero(String currency) => Money(Decimal.zero, currency);

  Money operator +(Money other) {
    _assertSameCurrency(other);
    return Money(amount + other.amount, currency);
  }

  Money operator -(Money other) {
    _assertSameCurrency(other);
    return Money(amount - other.amount, currency);
  }

  bool get isZero => amount == Decimal.zero;
  bool get isNegative => amount < Decimal.zero;
  bool get isPositive => amount > Decimal.zero;

  Money abs() => isNegative ? Money(-amount, currency) : this;

  void _assertSameCurrency(Money other) {
    if (currency.toUpperCase() != other.currency.toUpperCase()) {
      throw ArgumentError(
        'Money currency mismatch: $currency vs ${other.currency}',
      );
    }
  }

  @override
  bool operator ==(Object other) =>
      other is Money &&
      other.amount == amount &&
      other.currency.toUpperCase() == currency.toUpperCase();

  @override
  int get hashCode => Object.hash(amount, currency.toUpperCase());

  @override
  String toString() => '$amount $currency';
}

/// 收益率结果:绝对金额 + 百分比(可负)。
///
/// 单位由 delta.currency 决定:普通资产是原币(USD profit),cash 跨币种是
/// base 币(¥200 from USDCNY 涨幅)。UI 渲染时直接读 delta.currency 取符号。
class ReturnRate {
  /// 涨跌金额(可负)
  final Money delta;

  /// 涨跌百分比(可负,例:5.23 表示 +5.23%)
  final double percent;

  const ReturnRate({required this.delta, required this.percent});

  bool get isUp => percent >= 0;
  bool get isDown => percent < 0;

  @override
  String toString() =>
      '${percent.toStringAsFixed(2)}% (${delta.toString()})';
}

/// 周期收益的语义来源,影响 UI label 和数值含义。
enum PeriodSemantic {
  /// 走势序列端点差(市场窗口涨跌,假设持仓恒定的市场表现)
  marketWindow,

  /// 真实持有期 P&L(profit / totalCost,基于真实买入成本)
  cumulative,

  /// 实时今日涨跌(quote.dayChange,周期数据缺失时的 fallback)
  todayQuote,
}

/// 单周期完整描述:涨跌率 + 语义。
class PeriodChange {
  final ReturnRate rate;
  final PeriodSemantic semantic;

  const PeriodChange({required this.rate, required this.semantic});
}

/// 单 holding 的 FX 路径分类。决定 [HoldingMetrics] 怎么算 base 视角的收益。
enum FxRouteKind {
  /// currency == base,无需 FX。例:CNY 现金 on CNY base。
  sameCurrency,

  /// 普通资产(stock/etf/crypto/fund/commodity):有 quote.price,
  /// base 视角 profit = profitOriginal × FX。
  normalAsset,

  /// cash + currency != base:无 quote.price,
  /// base 视角 profit = amount × (FX_now - FX_at_buy)。
  cashCrossCurrency,

  /// other 类无报价 + 无 manualPrice:profit 只能从 cost 估,通常返 null。
  unsupported,
}
