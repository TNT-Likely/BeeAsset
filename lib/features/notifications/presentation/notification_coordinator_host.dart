// 无 UI 的粘合 widget：挂在 app 树里（MaterialApp.router builder 下，含 l10n）。
// 监听「通知设置 / 持仓」变化，去抖后本地化内容并驱动：
//   - 排定 / 取消每日汇总 + 周报（内容取当前净值，随每次刷新更新）
//   - 波动检测（尊重条数上限 + 冷却，见 NotificationCoordinator）
//
// 设计取舍：波动检测可能在冷启动 stale 帧触发一次——由 6h 单资产冷却兜底去重，
// 且 stale quote 的当日涨跌本就近似正确，故可接受。

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers.dart';
import '../../../l10n/app_localizations.dart';
import '../../../services/notifications/notification_background.dart';
import '../../../services/notifications/notification_coordinator.dart';
import '../../../services/notifications/notification_providers.dart';
import '../../dashboard/providers/dashboard_providers.dart';
import '../../portfolio/models/portfolio_holding.dart';
import '../notification_content.dart';

class NotificationCoordinatorHost extends ConsumerStatefulWidget {
  const NotificationCoordinatorHost({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<NotificationCoordinatorHost> createState() =>
      _NotificationCoordinatorHostState();
}

class _NotificationCoordinatorHostState
    extends ConsumerState<NotificationCoordinatorHost> {
  Timer? _debounce;

  @override
  Widget build(BuildContext context) {
    // 设置 / 持仓变化都触发一次同步（去抖）。
    ref.listen(notificationSettingsProvider, (_, __) => _scheduleSync());
    ref.listen(portfolioHoldingsProvider, (_, __) => _scheduleSync());
    return widget.child;
  }

  void _scheduleSync() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(seconds: 2), _sync);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _sync() async {
    if (!mounted) return;
    final settings = ref.read(notificationSettingsProvider).valueOrNull;
    if (settings == null) return;

    // 后台波动检测：按开关注册/取消 workmanager 周期任务（移动端）。
    await NotificationBackground.setMoveCheckEnabled(settings.moveEnabled);
    if (!mounted) return;

    final l10n = AppLocalizations.of(context);

    final coord = NotificationCoordinator(
      ref.read(notificationServiceProvider),
      ref.read(notificationRepositoryProvider),
    );

    // ── 定时类内容（吐真实净值 + 变化，共享生成器） ──
    final daily = buildDailyContent(ref, l10n);
    final weekly = await buildWeeklyContent(ref, l10n);
    if (!mounted) return;
    await coord.syncSchedules(
      settings: settings,
      dailyTitle: daily.title,
      dailyBody: daily.body,
      weeklyTitle: weekly.title,
      weeklyBody: weekly.body,
    );

    // ── 波动检测 ──
    final holdings = ref.read(portfolioHoldingsProvider).valueOrNull ??
        const <PortfolioHolding>[];
    final candidates = <MoveCandidate>[
      for (final h in holdings)
        if (h.dayChangePercent != null)
          MoveCandidate(
            symbol: h.symbol,
            name: h.displayName,
            category: h.category,
            changePercent: h.dayChangePercent!,
          ),
    ];
    await coord.detectMoves(
      settings: settings,
      candidates: candidates,
      content: (c) => (
        title: l10n.notifMoveTitle,
        body: l10n.notifMoveBody(c.name, _pctStr(c.changePercent)),
      ),
    );
  }

  String _pctStr(double? pct) {
    final p = pct ?? 0;
    return '${p >= 0 ? '+' : ''}${p.toStringAsFixed(1)}%';
  }
}
