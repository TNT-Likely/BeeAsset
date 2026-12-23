// BeeAssets 的根 Widget —— 接入 MaterialApp.router + 主题/语言/路由 +
// AppLifecycleState 观察 给 App Lock 用。

import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/notifications/presentation/notification_coordinator_host.dart';
import '../l10n/app_localizations.dart';
import '../services/applock/applock_providers.dart';
import '../services/snapshot/snapshot_providers.dart';
import '../theme/app_theme.dart';
import '../theme/theme_providers.dart';
import 'router/app_router.dart';

class BeeAssetsApp extends ConsumerStatefulWidget {
  const BeeAssetsApp({super.key});

  @override
  ConsumerState<BeeAssetsApp> createState() => _BeeAssetsAppState();
}

class _BeeAssetsAppState extends ConsumerState<BeeAssetsApp>
    with WidgetsBindingObserver {
  /// app 进入非活跃态时叠一层遮罩，避免 iOS 任务切换器 / Android Recents 拍到
  /// 含金额数字的截图。仅当 App Lock 启用时遮，免得没开锁的用户也看到打扰。
  bool _showPrivacyShield = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // 启动后做一次 daily snapshot 采集（今天没快照就写一条）。
    // fire-and-forget，失败不阻塞 UI；trend chart 在 snapshot 不足时回退伪数据。
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final svc = ref.read(portfolioSnapshotServiceProvider);
      final base = ref.read(baseCurrencyProvider);
      svc.captureIfNeeded(baseCurrency: base);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    // 把生命周期事件转发给 AppLockedNotifier，让它判断后台超时是否重新锁
    ref.read(appLockedProvider.notifier).onLifecycleChange(state);

    // 任务栏隐私遮罩：inactive / paused / hidden 时叠遮罩；resumed 移除。
    //
    // 但是 —— 当用户已经在 LockScreen 上时（isLocked=true）就**不需要**遮罩，
    // LockScreen 自身就是隐私画面（蜜蜂 logo + 模糊金额），叠遮罩反而会
    // 让用户切回时看到一层奇怪的模糊覆盖在 LockScreen 上。
    final lockEnabled = ref.read(appLockEnabledProvider);
    final isLocked = ref.read(appLockedProvider);
    final lifecycleAway = state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden;
    final shouldShield = lockEnabled && lifecycleAway && !isLocked;
    if (shouldShield != _showPrivacyShield) {
      setState(() => _showPrivacyShield = shouldShield);
    }
  }

  /// 把 `language` 设置（`system` / `zh` / `en`）翻成 MaterialApp.locale。
  /// 返 null 让 MaterialApp 自己按系统 locale 解析。
  static Locale? _parseLocale(String raw) {
    switch (raw) {
      case 'zh':
        return const Locale('zh');
      case 'en':
        return const Locale('en');
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = ref.watch(accentPaletteProvider);
    final mode = ref.watch(themeModeProvider);
    final priceScheme = ref.watch(priceColorSchemeProvider);
    final languageRaw = ref.watch(languageProvider);
    final router = ref.watch(appRouterProvider);

    final appLocale = _parseLocale(languageRaw);
    final refLocale =
        appLocale ?? WidgetsBinding.instance.platformDispatcher.locale;
    final redUp = priceScheme.isRedUp(refLocale);

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (ctx) => AppLocalizations.of(ctx).appName,
      theme: buildLightTheme(palette, redUp: redUp),
      darkTheme: buildDarkTheme(palette, redUp: redUp),
      themeMode: mode,
      locale: appLocale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
      builder: (ctx, child) {
        // 通知协调器宿主：监听设置/持仓变化，驱动定时调度 + 波动检测。
        return NotificationCoordinatorHost(
          child: Stack(
            children: [
              child ?? const SizedBox.shrink(),
              if (_showPrivacyShield) const _PrivacyShield(),
            ],
          ),
        );
      },
    );
  }
}

/// 任务栏隐私遮罩 —— inactive 时叠在 app 内容上方，对身后的 dashboard 等
/// 当前画面做高斯模糊。任务切换器拍到的是模糊的画面，读不出金额数字。
///
/// 比纯色覆盖更优雅：用户切走时仍能看到自己 app 的轮廓和颜色，但具体
/// 数字看不清；切回时模糊消失，连贯不突兀。
class _PrivacyShield extends StatelessWidget {
  const _PrivacyShield();

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: ClipRect(
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 30, sigmaY: 30),
          child: Container(
            // 微暗一层让模糊更明显（纯透明会因为 blur 偏暖色不够隐私感）
            color: Colors.black.withValues(alpha: 0.06),
          ),
        ),
      ),
    );
  }
}
