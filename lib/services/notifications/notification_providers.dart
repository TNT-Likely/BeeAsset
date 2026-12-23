import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import 'notification_service.dart';
import 'notification_settings_model.dart';

/// 通知服务实例。默认 Noop；main.dart override 成 [LocalNotificationService]。
final notificationServiceProvider = Provider<NotificationService>((ref) {
  return const NoopNotificationService();
});

/// 设置模型（响应式）：从 repo 的每类行构建，缺失字段回退默认。
final notificationSettingsProvider =
    StreamProvider<NotificationSettings>((ref) {
  final repo = ref.watch(notificationRepositoryProvider);
  return repo.watchSettings().map(NotificationSettings.fromRows);
});
