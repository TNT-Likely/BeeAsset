// 本地通知类型 key。放 core 层：data(repository) / services / features 都要用，
// 同时作 Drift `notification_settings.kind` 主键和通知 payload。

class NotificationKind {
  NotificationKind._();

  /// 每日净值汇总（定时，收盘后晚间）。
  static const dailySummary = 'daily_summary';

  /// 周报（周日晚，定时）。
  static const weeklyReport = 'weekly_report';

  /// 持仓波动提醒（超按类别阈值时）。
  static const moveAlert = 'move_alert';

  /// MVP 覆盖的全部类型。
  static const all = [dailySummary, weeklyReport, moveAlert];
}
