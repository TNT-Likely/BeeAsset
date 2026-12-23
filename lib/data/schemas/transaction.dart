// Drift 表：交易流水。assetId 外键指向 Assets。

import 'package:drift/drift.dart';

import '../../core/enums/transaction_type.dart';
import 'asset.dart';

class Transactions extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// 外键 Assets.id。Asset 被删除时级联删除所有关联 transaction。
  IntColumn get assetId =>
      integer().references(Assets, #id, onDelete: KeyAction.cascade)();

  TextColumn get type => textEnum<TransactionType>()();

  TextColumn get quantity => text()(); // Decimal
  TextColumn get price => text()(); // Decimal（每单位成交价）
  TextColumn get amount => text()(); // Decimal，冗余 = quantity × price（便于聚合查询）
  TextColumn get fee => text().withDefault(const Constant('0'))();

  DateTimeColumn get date => dateTime()(); // 业务日期（用户录入）
  DateTimeColumn get createdAt => dateTime()(); // 写入数据库的时间

  TextColumn get notes => text().nullable()();
}
