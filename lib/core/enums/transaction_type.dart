// 交易类型枚举。MVP 支持 5 种。

import 'asset_category.dart';

enum TransactionType {
  buy,
  sell,
  dividend,
  deposit,
  withdraw,
}

extension TransactionTypeKey on TransactionType {
  String get key => name;

  static TransactionType fromKey(String key) {
    for (final t in TransactionType.values) {
      if (t.name == key) return t;
    }
    return TransactionType.buy;
  }
}

/// 按资产类别返回该类别支持的交易类型。UI（AddTransactionSheet 的 type chip 行）
/// 应该按这个清单过滤：
///
/// | 类别 | 支持 type |
/// | --- | --- |
/// | stock / etf / fund | buy / sell / dividend（分红）|
/// | crypto / commodity | buy / sell |
/// | cash | deposit（存入）/ withdraw（取出）/ dividend（利息收入）|
/// | other（房产 / 艺术品 / ...）| deposit（投入估值）/ withdraw（处置）|
///
/// dividend 在 cash 类别下复用为"利息收入"语义，不另立 enum 简化代码。
/// i18n 文案根据 (category, type) 决定显示什么。
List<TransactionType> txTypesForCategory(AssetCategory category) {
  switch (category) {
    case AssetCategory.stock:
    case AssetCategory.etf:
    case AssetCategory.fund:
      return const [
        TransactionType.buy,
        TransactionType.sell,
        TransactionType.dividend,
      ];
    case AssetCategory.crypto:
    case AssetCategory.commodity:
      return const [TransactionType.buy, TransactionType.sell];
    case AssetCategory.cash:
      return const [
        TransactionType.deposit,
        TransactionType.withdraw,
        TransactionType.dividend,
      ];
    case AssetCategory.other:
      return const [TransactionType.deposit, TransactionType.withdraw];
  }
}

/// 默认 type for 这个类别（add_transaction sheet 第一次打开时选中）。
/// 跟 add_asset 创建初始交易的逻辑保持一致：单金额类目（cash/other）→ deposit；
/// 其他 → buy。
TransactionType defaultTxTypeFor(AssetCategory category) {
  switch (category) {
    case AssetCategory.cash:
    case AssetCategory.other:
      return TransactionType.deposit;
    default:
      return TransactionType.buy;
  }
}

/// 判断一个类目是"单金额"输入（cash/other）还是"数量 + 单价"输入（其他）。
/// AmountScreen / ConfirmScreen / AddTransactionSheet 都按这个分流字段：
/// - 现金 "1000 USD" 就是总金额；不需要单价
/// - 其他（房产/艺术品/...）是"总估值"，同样单金额
/// - 股票/ETF/基金/加密/商品 要用户真实买入时的 单价×数量（准确的成本基础）
bool isSingleAmountCategory(AssetCategory c) {
  return c == AssetCategory.cash || c == AssetCategory.other;
}
