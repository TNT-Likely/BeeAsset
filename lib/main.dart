// BeeAssets · 蜜蜂家当 —— 入口
// 启动顺序：Binding → StatusBar → Drift → 读初始 Settings → runApp
//
// 注意：本项目不接入任何崩溃上报 / 埋点 SDK（零遥测）。未捕获的异常走
// Flutter 默认处理（debug 下打印到控制台）。

import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/bootstrap.dart';
import 'data/database_initializer.dart';
import 'data/providers.dart';
import 'data/repositories/settings_repository.dart';
import 'services/notifications/local_notification_service.dart';
import 'services/notifications/notification_background.dart';
import 'services/notifications/notification_providers.dart';
import 'services/notifications/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);

  // 1. 打开加密数据库（W4-2 已升级为 SQLCipher）
  final db = await DatabaseInitializer().open();

  // 2. 一次性读 Settings 单例，作为所有派生 Notifier 的同步初始值
  //    避免首帧闪烁 system → 用户选择的主题 / accent
  final settingsRepo = SettingsRepository(db);
  final bootstrapSettings = await settingsRepo.read();

  // 3. 本地通知服务：init 时区/插件。失败降级 Noop。
  NotificationService notificationService = LocalNotificationService();
  try {
    await notificationService.init();
  } catch (e) {
    if (kDebugMode) debugPrint('[main] notification init failed: $e');
    notificationService = const NoopNotificationService();
  }

  // 4. 后台波动检测的 workmanager（仅移动端；实际注册由波动提醒开关驱动）。
  if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
    try {
      await NotificationBackground.initialize();
    } catch (e) {
      if (kDebugMode) debugPrint('[main] bg notification init failed: $e');
    }
  }

  runApp(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        bootstrapSettingsProvider.overrideWithValue(bootstrapSettings),
        notificationServiceProvider.overrideWithValue(notificationService),
      ],
      child: const BeeAssetsApp(),
    ),
  );
}
