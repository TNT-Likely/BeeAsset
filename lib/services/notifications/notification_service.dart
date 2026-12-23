// 本地通知服务抽象接口：可 mock、可 noop，
// 业务/UI 层只依赖此接口，实装（flutter_local_notifications）藏在胶水层。

/// 通知权限状态。
enum NotificationPermission { granted, denied, notDetermined }

abstract class NotificationService {
  /// app 启动时初始化（时区、插件、channel、点击回调）。幂等。
  Future<void> init();

  /// 请求系统通知权限（onboarding 引导内调用）。返回是否授予。
  Future<bool> requestPermission();

  /// 当前权限状态。
  Future<NotificationPermission> permissionStatus();

  /// 立即弹一条（波动提醒）。[kind] 进 payload 作通知类型标识。
  Future<void> showNow({
    required int id,
    required String kind,
    required String title,
    required String body,
    String? ref,
  });

  /// 排定每日定时通知（每日汇总）。到点重复。
  Future<void> scheduleDaily({
    required int id,
    required String kind,
    required int hour,
    required int minute,
    required String title,
    required String body,
  });

  /// 排定每周定时通知（周报）。[weekday] 1=周一…7=周日。
  Future<void> scheduleWeekly({
    required int id,
    required String kind,
    required int weekday,
    required int hour,
    required int minute,
    required String title,
    required String body,
  });

  /// 取消指定 id 的排定 / 已发通知。
  Future<void> cancel(int id);

  /// 取消全部。
  Future<void> cancelAll();
}

/// 固定通知 id（定时类各占一个；波动提醒用动态 id）。
class NotificationId {
  NotificationId._();
  static const dailySummary = 1001;
  static const weeklyReport = 1002;
  static const moveAlertBase = 2000; // + symbol hash
}

/// 默认 / 测试用空实装：所有调用 noop，权限恒 notDetermined。
class NoopNotificationService implements NotificationService {
  const NoopNotificationService();

  @override
  Future<void> init() async {}
  @override
  Future<bool> requestPermission() async => false;
  @override
  Future<NotificationPermission> permissionStatus() async =>
      NotificationPermission.notDetermined;
  @override
  Future<void> showNow({
    required int id,
    required String kind,
    required String title,
    required String body,
    String? ref,
  }) async {}
  @override
  Future<void> scheduleDaily({
    required int id,
    required String kind,
    required int hour,
    required int minute,
    required String title,
    required String body,
  }) async {}
  @override
  Future<void> scheduleWeekly({
    required int id,
    required String kind,
    required int weekday,
    required int hour,
    required int minute,
    required String title,
    required String body,
  }) async {}
  @override
  Future<void> cancel(int id) async {}
  @override
  Future<void> cancelAll() async {}
}
