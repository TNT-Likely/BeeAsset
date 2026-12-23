// NotificationService 的 flutter_local_notifications 实装。
//
// 时区：未引入 flutter_timezone，故用「本地 wall-clock → UTC 绝对时刻」调度，
// 配 matchDateTimeComponents 做每日/每周重复。对固定偏移时区（如国内 UTC+8）
// 正确；DST 时区一年两次 ±1h 漂移属已知局限，列 P1。

import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../l10n/app_localizations.dart';
import 'notification_service.dart';

class LocalNotificationService implements NotificationService {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _inited = false;

  /// Android 渠道名 / 描述的 l10n。这两条显示在**系统**通知设置页，所以跟
  /// 系统语言（而非 app 内语言设置）。bg isolate 无 context → 同 background
  /// 走 delegate.load。渠道一旦创建，系统缓存其名称，改名需换 channel id。
  AppLocalizations? _channelL10n;

  static const _channelSummary = 'bee_summary';
  static const _channelMove = 'bee_move_alert';

  @override
  Future<void> init() async {
    if (_inited) return;
    tzdata.initializeTimeZones();
    _channelL10n ??= await AppLocalizations.delegate.load(_channelLocale());

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      // 权限在 onboarding 内主动请求，init 不弹。
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    // 不挂点击回调：点通知只是把 App 带到前台，App 内不做跳转 / 归因
    // （归因用的 launchKind 已随埋点 SDK 一并移除）。
    await _plugin.initialize(
      const InitializationSettings(android: android, iOS: ios),
    );
    _inited = true;
  }

  @override
  Future<bool> requestPermission() async {
    await init();
    final ios = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    if (ios != null) {
      final granted =
          await ios.requestPermissions(alert: true, badge: true, sound: true);
      return granted ?? false;
    }
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      final granted = await android.requestNotificationsPermission();
      return granted ?? false;
    }
    return false;
  }

  @override
  Future<NotificationPermission> permissionStatus() async {
    await init();
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      final enabled = await android.areNotificationsEnabled();
      return (enabled ?? false)
          ? NotificationPermission.granted
          : NotificationPermission.denied;
    }
    final ios = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    if (ios != null) {
      final s = await ios.checkPermissions();
      return (s?.isEnabled ?? false)
          ? NotificationPermission.granted
          : NotificationPermission.notDetermined;
    }
    return NotificationPermission.notDetermined;
  }

  @override
  Future<void> showNow({
    required int id,
    required String kind,
    required String title,
    required String body,
    String? ref,
  }) async {
    await init();
    await _plugin.show(id, title, body, _detailsFor(kind), payload: kind);
  }

  @override
  Future<void> scheduleDaily({
    required int id,
    required String kind,
    required int hour,
    required int minute,
    required String title,
    required String body,
  }) async {
    await init();
    await _plugin.zonedSchedule(
      id,
      title,
      body,
      _nextInstant(hour, minute),
      _detailsFor(kind),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: kind,
    );
  }

  @override
  Future<void> scheduleWeekly({
    required int id,
    required String kind,
    required int weekday,
    required int hour,
    required int minute,
    required String title,
    required String body,
  }) async {
    await init();
    await _plugin.zonedSchedule(
      id,
      title,
      body,
      _nextInstant(hour, minute, weekday: weekday),
      _detailsFor(kind),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      payload: kind,
    );
  }

  @override
  Future<void> cancel(int id) => _plugin.cancel(id);

  @override
  Future<void> cancelAll() => _plugin.cancelAll();

  // ── 内部 ──

  /// 渠道文案的 locale：系统 locale 受支持就原样用（zh_TW 等），否则 zh/en 兜底。
  static Locale _channelLocale() {
    final sys = PlatformDispatcher.instance.locale;
    if (AppLocalizations.delegate.isSupported(sys)) return sys;
    return sys.languageCode == 'zh' ? const Locale('zh') : const Locale('en');
  }

  NotificationDetails _detailsFor(String kind) {
    final isMove = kind.contains('move');
    final l10n = _channelL10n;
    return NotificationDetails(
      android: AndroidNotificationDetails(
        isMove ? _channelMove : _channelSummary,
        isMove
            ? (l10n?.notifChannelMoveName ?? 'Big moves')
            : (l10n?.notifChannelSummaryName ?? 'Net worth summary'),
        channelDescription:
            isMove ? l10n?.notifChannelMoveDesc : l10n?.notifChannelSummaryDesc,
        importance: isMove ? Importance.high : Importance.defaultImportance,
        priority: isMove ? Priority.high : Priority.defaultPriority,
      ),
      // present* = true 让 app 在前台时也弹 banner（否则 iOS 前台只进通知中心）。
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );
  }

  /// 下一个「本地 wall-clock hour:minute（可选 weekday）」对应的 UTC 绝对时刻。
  tz.TZDateTime _nextInstant(int hour, int minute, {int? weekday}) {
    final now = DateTime.now();
    var dt = DateTime(now.year, now.month, now.day, hour, minute);
    if (weekday != null) {
      while (dt.weekday != weekday || !dt.isAfter(now)) {
        final next = dt.add(const Duration(days: 1));
        dt = DateTime(next.year, next.month, next.day, hour, minute);
      }
    } else if (!dt.isAfter(now)) {
      final next = dt.add(const Duration(days: 1));
      dt = DateTime(next.year, next.month, next.day, hour, minute);
    }
    return tz.TZDateTime.from(dt.toUtc(), tz.UTC);
  }
}
