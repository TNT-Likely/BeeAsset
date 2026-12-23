// 调试操作集合 —— 把 dashboard / settings 共用的 debug 菜单 action enum +
// 执行逻辑抽到 core/debug,避免散落在 UI feature 里。
//
// 仅 kDebugMode 才在 UI 暴露入口;runDebugAction 本身没 kDebugMode 守卫,
// 调用方自己 gate。

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/routes.dart';
import '../../l10n/app_localizations.dart';
import '../../features/notifications/notification_content.dart';
import '../../services/notifications/notification_providers.dart';
import '../../services/notifications/notification_service.dart';
import '../../widgets/widgets.dart';
import '../constants/notification_kinds.dart';
import 'debug_providers.dart';

enum DebugAction {
  seed,
  clear,
  testNotifDaily,
  testNotifWeekly,
  testNotifMove,
  cacheInspector,
}

Future<void> runDebugAction(
  BuildContext context,
  WidgetRef ref,
  DebugAction action,
  AppLocalizations l10n,
) async {
  final seeder = ref.read(debugSeederProvider);
  try {
    switch (action) {
      case DebugAction.seed:
        await seeder.seed();
        if (context.mounted) {
          BeeToast.success(context, l10n.debugSeedDone);
        }
      case DebugAction.clear:
        await seeder.clearAll();
        if (context.mounted) {
          BeeToast.success(context, l10n.debugClearDone);
        }
      case DebugAction.testNotifDaily:
        final daily = buildDailyContent(ref, l10n);
        await _fireTestNotification(
          ref,
          kind: NotificationKind.dailySummary,
          id: NotificationId.dailySummary,
          title: daily.title,
          body: daily.body,
        );
        if (context.mounted) {
          BeeToast.success(context, '每日汇总测试通知已触发');
        }
      case DebugAction.testNotifWeekly:
        final weekly = await buildWeeklyContent(ref, l10n);
        await _fireTestNotification(
          ref,
          kind: NotificationKind.weeklyReport,
          id: NotificationId.weeklyReport,
          title: weekly.title,
          body: weekly.body,
        );
        if (context.mounted) {
          BeeToast.success(context, '周报测试通知已触发');
        }
      case DebugAction.testNotifMove:
        await _fireTestNotification(
          ref,
          kind: NotificationKind.moveAlert,
          id: NotificationId.moveAlertBase,
          title: l10n.notifMoveTitle,
          body: l10n.notifMoveBody('BTC', '+9.9%'),
        );
        if (context.mounted) {
          BeeToast.success(context, '波动提醒测试通知已触发');
        }
      case DebugAction.cacheInspector:
        if (context.mounted) {
          context.pushNamed(AppRoutes.nDebugCacheInspector);
        }
    }
  } catch (e) {
    if (context.mounted) {
      BeeToast.error(context, '${l10n.debugActionFailed}: $e');
    }
  }
}

/// Debug：立即弹一条测试通知（先确保权限，未授予会弹系统框）。
Future<void> _fireTestNotification(
  WidgetRef ref, {
  required String kind,
  required int id,
  required String title,
  required String body,
}) async {
  final svc = ref.read(notificationServiceProvider);
  await svc.requestPermission();
  await svc.showNow(id: id, kind: kind, title: title, body: body);
}
