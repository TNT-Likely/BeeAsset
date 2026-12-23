// 后台持仓波动检测 —— workmanager 周期任务，在**独立 isolate** 里运行。
//
// 关键约束：bg isolate 拿不到 Riverpod / BuildContext / 已初始化的服务，
// 一切从头重建：DB（DatabaseInitializer 本就支持后台 isolate）、价格服务、
// 仓库、l10n（AppLocalizations.delegate.load，无需 context）。cooldown/cap
// 走同一 DB 的 notification_log，与前台去重一致。复用 NotificationCoordinator。
//
// 可靠性：Android WorkManager 周期任务可靠（最短 15 min）；iOS BGAppRefreshTask
// 由系统机会性调度，尽力而为。

import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:workmanager/workmanager.dart';

import '../../core/constants/env.dart';
import '../../core/enums/asset_category.dart';
import '../../core/utils/gateway_url.dart';
import '../../data/database.dart';
import '../../data/database_initializer.dart';
import '../../data/repositories/asset_repository.dart';
import '../../data/repositories/notification_repository.dart';
import '../../data/repositories/price_cache_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../l10n/app_localizations.dart';
import '../price/price_service_impl.dart';
import 'local_notification_service.dart';
import 'notification_coordinator.dart';
import 'notification_settings_model.dart';

const _kMoveCheckUnique = 'com.tntlikely.beeassets.moveCheck';
const _kMoveCheckTask = 'beeMoveCheck';

/// workmanager 后台入口。必须是顶层 + vm:entry-point（跨 isolate 传递）。
@pragma('vm:entry-point')
void notificationCallbackDispatcher() {
  Workmanager().executeTask((taskName, inputData) async {
    try {
      await _runMoveCheck();
    } catch (e) {
      if (kDebugMode) debugPrint('[bgMove] task error: $e');
    }
    return true; // 恒 true，避免 WorkManager 重试风暴
  });
}

/// 后台调度管理（主 isolate 调用）。
class NotificationBackground {
  NotificationBackground._();

  static bool _initialized = false;

  /// main.dart 启动时调用（仅移动端）。幂等。
  static Future<void> initialize() async {
    if (_initialized) return;
    await Workmanager().initialize(
      notificationCallbackDispatcher,
      isInDebugMode: kDebugMode,
    );
    _initialized = true;
  }

  /// 按「波动提醒是否开启」注册 / 取消 15 分钟周期任务。
  static Future<void> setMoveCheckEnabled(bool enabled) async {
    if (!_initialized) return; // 非移动端 / 未 init 直接跳过
    if (enabled) {
      await Workmanager().registerPeriodicTask(
        _kMoveCheckUnique,
        _kMoveCheckTask,
        frequency: const Duration(minutes: 15),
        existingWorkPolicy: ExistingWorkPolicy.keep,
        constraints: Constraints(networkType: NetworkType.connected),
      );
    } else {
      await Workmanager().cancelByUniqueName(_kMoveCheckUnique);
    }
  }
}

/// 后台一次检测：拉行情 → 波动候选 → detectMoves（含阈值/上限/冷却）。
Future<void> _runMoveCheck() async {
  final db = await DatabaseInitializer().open();
  try {
    final appSettings = await SettingsRepository(db).read();
    final notifRepo = NotificationRepository(db);
    final settings =
        NotificationSettings.fromRows(await notifRepo.readSettings());
    if (!settings.moveEnabled) return;

    // cash/other 无市场日内波动，跳过（省网络）。
    final assets = (await AssetRepository(db).readAll())
        .where(
          (a) =>
              a.category != AssetCategory.cash &&
              a.category != AssetCategory.other,
        )
        .toList();
    if (assets.isEmpty) return;

    // 网关地址和前台走同一套规则：用户设了自建网关就用自建的，后台检测
    // 才不会绕过设置去打官方网关。bg isolate 没有 Riverpod，直接读 settings。
    final price = PriceServiceImpl(
      dio: Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 20),
          receiveTimeout: const Duration(seconds: 30),
        ),
      ),
      cache: PriceCacheRepository(db),
      gatewayBaseUrl: effectiveGatewayUrl(
        appSettings.quoteGatewayUrl,
        fallback: Env.quoteGatewayBaseUrl,
        allowInsecure: kDebugMode,
      ),
    );

    final candidates = <MoveCandidate>[];
    for (final a in assets) {
      try {
        final q = await price.fetchQuote(
          symbol: a.symbol,
          category: a.category,
          forceRefresh: true,
        );
        final pct = q.dayChangePercent?.toDouble();
        if (pct != null) {
          candidates.add(
            MoveCandidate(
              symbol: a.symbol,
              name: a.displayName,
              category: a.category,
              changePercent: pct,
            ),
          );
        }
      } catch (_) {
        // 单个资产拉取失败不影响其他
      }
    }
    if (candidates.isEmpty) return;

    final l10n = await _loadL10n(appSettings);

    final svc = LocalNotificationService();
    await svc.init();
    final coord = NotificationCoordinator(svc, notifRepo);
    await coord.detectMoves(
      settings: settings,
      candidates: candidates,
      content: (c) => (
        title: l10n.notifMoveTitle,
        body: l10n.notifMoveBody(c.name, _pct(c.changePercent)),
      ),
    );
  } finally {
    await db.close();
  }
}

/// bg isolate 无 context → 用 delegate 直接 load 对应 locale 的 l10n。
Future<AppLocalizations> _loadL10n(AppSettingsTableData s) {
  final locale = switch (s.language) {
    'zh' => const Locale('zh'),
    'en' => const Locale('en'),
    // 'system' → 按设备语言粗解析（只有 zh / en 两种）
    _ => PlatformDispatcher.instance.locale.languageCode == 'zh'
        ? const Locale('zh')
        : const Locale('en'),
  };
  return AppLocalizations.delegate.load(locale);
}

String _pct(double p) => '${p >= 0 ? '+' : ''}${p.toStringAsFixed(1)}%';
