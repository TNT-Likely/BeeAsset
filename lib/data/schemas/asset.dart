// Drift 表：资产（持仓）。
// 金额类字段用 text（Decimal 字符串），避免 double 精度损失。

import 'package:drift/drift.dart';

import '../../core/enums/asset_category.dart';

class Assets extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get symbol => text()(); // 'NVDA' / 'BTC-USDT' / '浦东房产'
  TextColumn get displayName => text()();

  TextColumn get category => textEnum<AssetCategory>()();

  TextColumn get quantity => text()(); // Decimal → String
  TextColumn get costPrice => text()(); // Decimal → String（每单位成本）
  TextColumn get manualPrice => text().nullable()(); // 仅 category = other 使用

  TextColumn get currency =>
      text().withLength(min: 3, max: 8)(); // 'CNY' / 'USD' 等
  TextColumn get notes => text().nullable()();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  /// 同一 symbol × category 组合只能有一条（避免重复持仓）。
  @override
  List<Set<Column>> get uniqueKeys => [
        {symbol, category},
      ];
}
