import 'package:drift/drift.dart';

/// 每种本地通知的开关与配置，每类一行（[kind] 见 `NotificationKind` 常量）。
///
/// - [timeOfDay]：定时类（每日汇总 / 周报）的触发时刻，`"HH:mm"`。
/// - [configJson]：类型专属配置的 JSON，如波动提醒的分类别阈值
///   `{"crypto":"0.08","stock":"0.05",...}`、每日条数上限、冷却时长。
///   为空时业务层用代码内默认值（见 `NotificationDefaults`）。
@DataClassName('NotificationSettingRow')
class NotificationSettingsTable extends Table {
  @override
  String get tableName => 'notification_settings';

  TextColumn get kind => text()();
  BoolColumn get enabled => boolean().withDefault(const Constant(false))();
  TextColumn get timeOfDay => text().nullable()();
  TextColumn get configJson => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {kind};
}
