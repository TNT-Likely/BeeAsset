import 'package:drift/drift.dart';

/// 已排定 / 已发出的通知记录：用于**去重、冷却、"较昨日"快照对比**。
///
/// - [kind]：`NotificationKind` 常量。
/// - [ref]：关联对象（波动提醒的资产 symbol / 里程碑数值），无则 null。
/// - [payloadSnapshot]：触发时的净值等快照 JSON，供下次对比。
@DataClassName('NotificationLogRow')
class NotificationLogTable extends Table {
  @override
  String get tableName => 'notification_log';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get kind => text()();
  TextColumn get ref => text().nullable()();
  DateTimeColumn get firedAt => dateTime()();
  TextColumn get payloadSnapshot => text().nullable()();
}
