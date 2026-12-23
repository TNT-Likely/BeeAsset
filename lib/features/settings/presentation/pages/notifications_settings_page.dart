// 通知设置页：每日汇总 / 周报 / 波动提醒 三类开关 + 定时时间选择。
// 全部本地推送、零上传。开关变化由 NotificationCoordinatorHost 自动重排调度。

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/notification_kinds.dart';
import '../../../../data/providers.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../services/notifications/notification_providers.dart';
import '../../../../services/notifications/notification_settings_model.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/bee_color_tokens.dart';
import '../../../../widgets/widgets.dart';
import '../widgets/settings_tile.dart';

class NotificationsSettingsPage extends ConsumerWidget {
  const NotificationsSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;
    final s = ref.watch(notificationSettingsProvider).valueOrNull ??
        NotificationSettings.defaults();

    Future<void> setEnabled(String kind, bool v) async {
      if (v) {
        // 打开某类时确保系统权限（拒绝也照样存开关，OS 静默丢弃）。
        await ref.read(notificationServiceProvider).requestPermission();
      }
      await ref.read(notificationRepositoryProvider).upsert(kind, enabled: v);
    }

    Future<void> pickTime(String kind, String current) async {
      final t = parseHhmm(current);
      final picked = await showTimePicker(
        context: context,
        initialTime: TimeOfDay(hour: t.hour, minute: t.minute),
      );
      if (picked == null) return;
      final hhmm = '${picked.hour.toString().padLeft(2, '0')}:'
          '${picked.minute.toString().padLeft(2, '0')}';
      await ref
          .read(notificationRepositoryProvider)
          .upsert(kind, timeOfDay: hhmm);
    }

    return BeeScaffold(
      appBar: AppBar(
        title: Text(
          l10n.settingsNotifications,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.only(top: BeeSpacing.md, bottom: BeeSpacing.xl),
        children: [
          Padding(
            // 与 SettingsSection 自带的 20px 横向 padding 对齐（别再套外层）。
            padding: const EdgeInsets.fromLTRB(20, 0, 20, BeeSpacing.md),
            child: Text(
              l10n.notifSettingsHeaderHint,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: colors.ink3),
            ),
          ),
          SettingsSection(
            title: l10n.settingsNotifications,
            children: [
              SettingsRow(
                icon: Icons.today_outlined,
                iconTint: colors.honey,
                title: l10n.notifSettingsDailyTitle,
                subtitle: l10n.notifSettingsDailyHint,
                toggle: s.dailyEnabled,
                onToggle: (v) => setEnabled(NotificationKind.dailySummary, v),
              ),
              if (s.dailyEnabled)
                SettingsRow(
                  icon: Icons.schedule_outlined,
                  iconTint: colors.blue,
                  title: l10n.notifSettingsTime,
                  detail: s.dailyTime,
                  onTap: () =>
                      pickTime(NotificationKind.dailySummary, s.dailyTime),
                ),
              SettingsRow(
                icon: Icons.calendar_view_week_outlined,
                iconTint: colors.violet,
                title: l10n.notifSettingsWeeklyTitle,
                subtitle: l10n.notifSettingsWeeklyHint,
                toggle: s.weeklyEnabled,
                onToggle: (v) => setEnabled(NotificationKind.weeklyReport, v),
              ),
              if (s.weeklyEnabled)
                SettingsRow(
                  icon: Icons.schedule_outlined,
                  iconTint: colors.blue,
                  title: l10n.notifSettingsTime,
                  detail: s.weeklyTime,
                  onTap: () =>
                      pickTime(NotificationKind.weeklyReport, s.weeklyTime),
                ),
              SettingsRow(
                icon: Icons.trending_up_outlined,
                iconTint: colors.pink,
                title: l10n.notifSettingsMoveTitle,
                subtitle: l10n.notifSettingsMoveHint,
                toggle: s.moveEnabled,
                onToggle: (v) => setEnabled(NotificationKind.moveAlert, v),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
