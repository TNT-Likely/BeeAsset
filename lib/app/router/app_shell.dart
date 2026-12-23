// AppShell —— 底部 5 tab：总览 / 持仓 / 流水 / 分析 / 我的
//
// 主理人迭代后再次确定：流水是高频查询动作，回到 bottombar；首页只留单按钮
// "买入"作为主 CTA。

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';
import '../../theme/bee_color_tokens.dart';

class AppShell extends StatelessWidget {
  final StatefulNavigationShell shell;
  const AppShell({super.key, required this.shell});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;

    return Scaffold(
      body: shell,
      extendBody: true,
      bottomNavigationBar: _BeeTabBar(
        currentIndex: shell.currentIndex,
        onTap: (i) =>
            shell.goBranch(i, initialLocation: i == shell.currentIndex),
        tabs: [
          (Icons.home_outlined, Icons.home, l10n.navDashboard),
          (Icons.pie_chart_outline, Icons.pie_chart, l10n.navHoldings),
          (Icons.swap_horiz_outlined, Icons.swap_horiz, l10n.navTransactions),
          (Icons.analytics_outlined, Icons.analytics, l10n.navAnalytics),
          (Icons.person_outline, Icons.person, l10n.navSettings),
        ],
        accent: colors.honey,
      ),
    );
  }
}

class _BeeTabBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<(IconData, IconData, String)> tabs;
  final Color accent;

  const _BeeTabBar({
    required this.currentIndex,
    required this.onTap,
    required this.tabs,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    assert(tabs.length == 5, 'TabBar 设计固定 5 个 tab');
    final colors = context.beeColors;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            colors.bg.withValues(alpha: 0),
            colors.bg.withValues(alpha: 0.9),
            colors.bg,
          ],
          stops: const [0, 0.35, 1],
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              for (var i = 0; i < tabs.length; i++)
                Expanded(
                  child: _NavTab(
                    inactiveIcon: tabs[i].$1,
                    activeIcon: tabs[i].$2,
                    label: tabs[i].$3,
                    active: currentIndex == i,
                    onTap: () => onTap(i),
                    accent: accent,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavTab extends StatelessWidget {
  final IconData inactiveIcon;
  final IconData activeIcon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  final Color accent;

  const _NavTab({
    required this.inactiveIcon,
    required this.activeIcon,
    required this.label,
    required this.active,
    required this.onTap,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.beeColors;
    final color = active ? accent : colors.ink3;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(BeeRadius.r2),
      child: SizedBox(
        height: double.infinity,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              active ? activeIcon : inactiveIcon,
              size: BeeIconSize.md,
              color: color,
            ),
            const SizedBox(height: BeeSpacing.xxs),
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: color,
                    fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
