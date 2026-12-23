// 通知调度协调器（纯逻辑，无 UI/无 l10n）：
// - syncSchedules：按设置排定 / 取消每日汇总 + 周报（内容由调用方本地化后传入）。
// - detectMoves：波动检测，尊重「每日条数上限 + 单资产冷却」（走 repo log）。
//
// 内容本地化在调用方（NotificationCoordinatorHost widget，有 context/l10n）完成。

import '../../core/constants/notification_kinds.dart';
import '../../core/enums/asset_category.dart';
import '../../data/repositories/notification_repository.dart';
import 'notification_service.dart';
import 'notification_settings_model.dart';

/// 一个待判定的波动候选（调用方从持仓构建）。
class MoveCandidate {
  const MoveCandidate({
    required this.symbol,
    required this.name,
    required this.category,
    required this.changePercent, // 当日涨跌百分数值，如 -6 = 跌 6%
  });

  /// 稳定 key，用于冷却/去重/通知 id。
  final String symbol;

  /// 展示名（通知正文用）。
  final String name;

  final AssetCategory category;
  final double changePercent;
}

class NotificationCoordinator {
  NotificationCoordinator(this._service, this._repo);

  final NotificationService _service;
  final NotificationRepository _repo;

  /// 按设置排定 / 取消定时类。内容已本地化。
  Future<void> syncSchedules({
    required NotificationSettings settings,
    required String dailyTitle,
    required String dailyBody,
    required String weeklyTitle,
    required String weeklyBody,
  }) async {
    if (settings.dailyEnabled) {
      final t = parseHhmm(settings.dailyTime, fallbackHour: 21);
      await _service.scheduleDaily(
        id: NotificationId.dailySummary,
        kind: NotificationKind.dailySummary,
        hour: t.hour,
        minute: t.minute,
        title: dailyTitle,
        body: dailyBody,
      );
    } else {
      await _service.cancel(NotificationId.dailySummary);
    }

    if (settings.weeklyEnabled) {
      final t = parseHhmm(settings.weeklyTime, fallbackHour: 20);
      await _service.scheduleWeekly(
        id: NotificationId.weeklyReport,
        kind: NotificationKind.weeklyReport,
        weekday: DateTime.sunday,
        hour: t.hour,
        minute: t.minute,
        title: weeklyTitle,
        body: weeklyBody,
      );
    } else {
      await _service.cancel(NotificationId.weeklyReport);
    }
  }

  /// 波动检测。[content] 给出每个候选的本地化标题/正文。
  /// 返回实际发出的条数。
  Future<int> detectMoves({
    required NotificationSettings settings,
    required List<MoveCandidate> candidates,
    required ({String title, String body}) Function(MoveCandidate) content,
    DateTime? now,
  }) async {
    if (!settings.moveEnabled) return 0;
    final ts = now ?? DateTime.now();
    final startOfDay = DateTime(ts.year, ts.month, ts.day);

    final firedToday =
        await _repo.countFiredSince(NotificationKind.moveAlert, startOfDay);
    var budget = settings.moveDailyCap - firedToday;
    if (budget <= 0) return 0;

    // 波动大的优先
    final sorted = [...candidates]..sort(
        (a, b) => b.changePercent.abs().compareTo(a.changePercent.abs()),
      );

    var sent = 0;
    for (final c in sorted) {
      if (budget <= 0) break;
      if (c.changePercent.abs() < settings.thresholdFor(c.category)) continue;

      final last =
          await _repo.lastFiredAtFor(NotificationKind.moveAlert, c.symbol);
      if (last != null &&
          ts.difference(last).inHours < settings.moveCooldownHours) {
        continue;
      }

      final text = content(c);
      await _service.showNow(
        id: NotificationId.moveAlertBase + (c.symbol.hashCode & 0xffff),
        kind: NotificationKind.moveAlert,
        title: text.title,
        body: text.body,
        ref: c.symbol,
      );
      await _repo.logFired(kind: NotificationKind.moveAlert, ref: c.symbol);
      budget--;
      sent++;
    }
    return sent;
  }
}
