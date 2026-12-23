import '../../core/constants/notification_kinds.dart';
import '../../core/enums/asset_category.dart';
import '../../data/database.dart' show NotificationSettingRow;
import 'notification_constants.dart';

/// 通知设置的**聚合快照**（3 类合一），供 UI 读写、引擎调度使用。
/// 由 Repository 从 3 行 `notification_settings` + 代码默认值构建。
class NotificationSettings {
  const NotificationSettings({
    required this.dailyEnabled,
    required this.dailyTime,
    required this.weeklyEnabled,
    required this.weeklyTime,
    required this.moveEnabled,
    required this.moveThresholds,
    required this.moveDailyCap,
    required this.moveCooldownHours,
  });

  /// 每日净值汇总。
  final bool dailyEnabled;
  final String dailyTime; // "HH:mm"

  /// 周报。
  final bool weeklyEnabled;
  final String weeklyTime; // "HH:mm"

  /// 持仓波动提醒。
  final bool moveEnabled;
  final Map<AssetCategory, double> moveThresholds; // 分类别阈值（绝对涨跌）
  final int moveDailyCap; // 每日条数上限
  final int moveCooldownHours; // 单资产冷却

  bool get anyEnabled => dailyEnabled || weeklyEnabled || moveEnabled;

  /// 从 Drift 每类行构建（缺失字段回退默认）。provider 与后台 isolate 共用。
  static NotificationSettings fromRows(List<NotificationSettingRow> rows) {
    final byKind = {for (final r in rows) r.kind: r};
    final daily = byKind[NotificationKind.dailySummary];
    final weekly = byKind[NotificationKind.weeklyReport];
    final move = byKind[NotificationKind.moveAlert];
    return defaults().copyWith(
      dailyEnabled: daily?.enabled,
      dailyTime: daily?.timeOfDay,
      weeklyEnabled: weekly?.enabled,
      weeklyTime: weekly?.timeOfDay,
      moveEnabled: move?.enabled,
    );
  }

  static NotificationSettings defaults() => const NotificationSettings(
        dailyEnabled: false,
        dailyTime: NotificationDefaults.dailySummaryTime,
        weeklyEnabled: false,
        weeklyTime: NotificationDefaults.weeklyReportTime,
        moveEnabled: false,
        moveThresholds: NotificationDefaults.moveThresholdByCategory,
        moveDailyCap: NotificationDefaults.moveAlertDailyCap,
        moveCooldownHours: NotificationDefaults.moveAlertCooldownHours,
      );

  NotificationSettings copyWith({
    bool? dailyEnabled,
    String? dailyTime,
    bool? weeklyEnabled,
    String? weeklyTime,
    bool? moveEnabled,
    Map<AssetCategory, double>? moveThresholds,
    int? moveDailyCap,
    int? moveCooldownHours,
  }) =>
      NotificationSettings(
        dailyEnabled: dailyEnabled ?? this.dailyEnabled,
        dailyTime: dailyTime ?? this.dailyTime,
        weeklyEnabled: weeklyEnabled ?? this.weeklyEnabled,
        weeklyTime: weeklyTime ?? this.weeklyTime,
        moveEnabled: moveEnabled ?? this.moveEnabled,
        moveThresholds: moveThresholds ?? this.moveThresholds,
        moveDailyCap: moveDailyCap ?? this.moveDailyCap,
        moveCooldownHours: moveCooldownHours ?? this.moveCooldownHours,
      );

  double thresholdFor(AssetCategory c) =>
      moveThresholds[c] ?? NotificationDefaults.thresholdFor(c);
}

/// 解析 `"HH:mm"` → (hour, minute)，非法时回退默认。
({int hour, int minute}) parseHhmm(String s, {int fallbackHour = 21}) {
  final parts = s.split(':');
  final h = parts.isNotEmpty ? int.tryParse(parts[0]) : null;
  final m = parts.length > 1 ? int.tryParse(parts[1]) : null;
  return (
    hour: (h != null && h >= 0 && h < 24) ? h : fallbackHour,
    minute: (m != null && m >= 0 && m < 60) ? m : 0,
  );
}
