// Dashboard 主页 —— 顶部问候 + 总资产 + 趋势 + 快捷操作 + 配置 + 关注列表。
// W4-5b：整屏 watch `portfolioHoldingsProvider`；loading/error/empty 三态分别处理。
// W4-5c：debug 构建里加 seed / clear 按钮，方便在空库状态下快速灌入示例数据。

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/routes.dart';
import '../../../../core/debug/debug_actions.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/bee_color_tokens.dart';
import '../../../../widgets/widgets.dart';
import '../../../portfolio/models/portfolio_holding.dart';
import '../../providers/dashboard_providers.dart';
import '../widgets/allocation_donut.dart';
import '../widgets/total_asset_card.dart';
import '../widgets/trend_chart.dart';
import '../widgets/watchlist_item.dart';

class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  @override
  void initState() {
    super.initState();
    // 进入 dashboard 后预热 5 个 range 的 trend series cache。
    // postFrameCallback 让首帧用 stage 1 缓存先渲染,然后再启动后台预热,
    // 不阻塞首屏。trendSeriesProvider 已 keepAlive,缓存常驻,切 range 时
    // 100% cached 命中,无 spinner 切换。
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      for (final r in DashboardRange.values) {
        // 只 read 不 watch:触发 future 启动 + Riverpod 内部缓存,UI 不订阅。
        ref.read(trendSeriesProvider(r).future);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;
    final holdings = ref.watch(portfolioHoldingsProvider);

    final hidden = ref.watch(hideAmountsProvider);

    return BeeScaffold(
      appBar: AppBar(
        titleSpacing: BeeSpacing.lg,
        // 左侧：logo + 问候 + 品牌名（对齐设计稿 screens-auth.jsx 105-123）
        title: Row(
          children: [
            const BeeLogoMark(size: BeeIconSize.lg),
            const SizedBox(width: BeeSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 主标题 = 品牌名（大字 ink）；副标题 = 问候语（小字 ink3）。
                  Text(
                    l10n.appName,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: colors.ink,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  Text(
                    l10n.dashboardGreeting,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: colors.ink3,
                          letterSpacing: 0.3,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          // debug 入口已迁到 Settings 页底部(2026-05-04),避免每次截图都要藏。
          _HeaderCircleButton(
            icon: hidden
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
            onTap: () => ref.read(hideAmountsProvider.notifier).state = !hidden,
          ),
          // 通知 icon 暂隐：MVP 不做通知体系（无价格预警 / 无续费提醒），
          // 显示一个无功能的 bell 会误导用户。V1.x 上线 alert 后再加回来。
          const SizedBox(width: BeeSpacing.md),
        ],
      ),
      body: holdings.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => BeeEmptyState(
          icon: Icons.error_outline,
          title: l10n.commonErrorTitle,
          subtitle: l10n.commonErrorSubtitle,
          actionLabel: l10n.commonRetry,
          onAction: () => ref.invalidate(portfolioHoldingsProvider),
        ),
        data: (list) {
          if (list.isEmpty) {
            return BeeEmptyState(
              icon: Icons.add_chart_outlined,
              title: l10n.dashboardEmptyTitle,
              subtitle: l10n.dashboardEmptySubtitle,
              actionLabel: l10n.dashboardAddFirstAsset,
              onAction: () => context.pushNamed(AppRoutes.nAddAsset),
              secondaryActionLabel: kDebugMode ? l10n.debugSeedDemo : null,
              onSecondaryAction: kDebugMode
                  ? () => runDebugAction(context, ref, DebugAction.seed, l10n)
                  : null,
            );
          }
          return _buildBody(context, list, l10n, colors);
        },
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    List<PortfolioHolding> list,
    AppLocalizations l10n,
    BeeColors colors,
  ) {
    // 关注列表只显示前 5 条（dashboard 简洁优先）。
    final watch = list.length > 5 ? list.sublist(0, 5) : list;

    return ListView(
      padding: const EdgeInsets.all(BeeSpacing.lg),
      children: [
        const TotalAssetCard(),
        const SizedBox(height: BeeSpacing.lg),
        const TrendChart(),
        const SizedBox(height: BeeSpacing.lg),
        // 单按钮"买入"（流水回 bottombar tab，dashboard 不再展示流水入口）。
        BeeButton(
          label: l10n.dashboardQuickActionBuy,
          icon: Icons.add,
          fullWidth: true,
          onPressed: () => context.pushNamed(AppRoutes.nAddAsset),
        ),
        const SizedBox(height: BeeSpacing.lg),
        AllocationCard(
          onViewAll: () => context.goNamed(AppRoutes.nAnalytics),
        ),
        const SizedBox(height: BeeSpacing.lg),
        Padding(
          padding: const EdgeInsets.only(bottom: BeeSpacing.sm),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.dashboardWatchlist,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              BeeButton(
                label: l10n.dashboardViewAll,
                variant: BeeButtonVariant.text,
                onPressed: () => context.goNamed(AppRoutes.nHoldings),
              ),
            ],
          ),
        ),
        BeeCard(
          padding: const EdgeInsets.symmetric(horizontal: BeeSpacing.lg),
          child: Column(
            children: [
              for (var i = 0; i < watch.length; i++) ...[
                WatchlistItem(
                  holding: watch[i],
                  onTap: () => context.pushNamed(
                    AppRoutes.nAssetDetail,
                    pathParameters: {'id': watch[i].symbol},
                  ),
                ),
                if (i < watch.length - 1)
                  Divider(
                    height: BeeStroke.hairline,
                    color: colors.hairline,
                  ),
              ],
            ],
          ),
        ),
        // ─── 底部行情免责声明（金融类 App 审核合规要求显著位置展示）───
        const SizedBox(height: BeeSpacing.xl),
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: BeeSpacing.md),
            child: Text(
              l10n.detailDisclaimer,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                color: colors.ink4,
                height: 1.5,
              ),
            ),
          ),
        ),
        const SizedBox(height: BeeSpacing.md),
      ],
    );
  }
}

/// Dashboard header 右侧的 38x38 圆形图标按钮，surface2 底。
class _HeaderCircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _HeaderCircleButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.beeColors;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: colors.surface2,
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Icon(icon, size: BeeIconSize.md, color: colors.ink2),
      ),
    );
  }
}

