// Holdings 列表主页：顶部大标题 + 搜索 + 分类 chips + 排序行 + 滚动列表。
// W4-5b：消费 `filteredHoldingsProvider` 的 AsyncValue。

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/routes.dart';
import '../../../../core/utils/currency_symbol.dart';
import '../../../../core/utils/number_format.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/bee_color_tokens.dart';
import '../../../../theme/theme_providers.dart';
import '../../../../widgets/widgets.dart';
import '../../../dashboard/providers/dashboard_providers.dart';
import '../../providers/holdings_providers.dart';
import '../widgets/category_chips.dart';
import '../widgets/delete_asset_dialog.dart';
import '../widgets/holding_tile.dart';
import '../widgets/holdings_search_field.dart';
import '../widgets/sort_row.dart';

class HoldingsPage extends ConsumerWidget {
  const HoldingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;
    final async = ref.watch(filteredHoldingsProvider);
    final totalValue = ref.watch(holdingsTotalValueProvider);
    final list = async.valueOrNull ?? const [];
    final baseCcy = ref.watch(baseCurrencyProvider);
    final sym = currencySymbol(baseCcy);
    // 列表中是否包含跟 base 不同的币种 → 总值是 FX 折算后的近似值,前缀加 ≈
    final hasMultiCcy = list.any(
      (h) => h.currency.toUpperCase() != baseCcy.toUpperCase(),
    );
    final approxPrefix = hasMultiCcy ? '≈ ' : '';

    return BeeScaffold(
      body: Column(
        children: [
          // 顶部大标题 + 添加按钮
          Padding(
            padding: const EdgeInsets.fromLTRB(
              BeeSpacing.lg,
              BeeSpacing.md,
              BeeSpacing.md,
              BeeSpacing.sm,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.screenHoldings,
                        style:
                            Theme.of(context).textTheme.displayMedium?.copyWith(
                                  color: colors.ink,
                                  height: 1.1,
                                ),
                      ),
                      const SizedBox(height: BeeSpacing.xxs),
                      Text(
                        '${list.length} · $approxPrefix$sym${formatCompactAmount(totalValue.toDouble(), l10n)}',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: colors.ink3,
                            ),
                      ),
                    ],
                  ),
                ),
                Material(
                  color: colors.honey,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => context.pushNamed(AppRoutes.nAddAsset),
                    child: Padding(
                      padding: const EdgeInsets.all(BeeSpacing.sm),
                      child: Icon(
                        Icons.add,
                        size: BeeIconSize.lg,
                        color: colors.honeyInk,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: BeeSpacing.lg),
            child: HoldingsSearchField(),
          ),
          const SizedBox(height: BeeSpacing.md),

          const HoldingsCategoryChips(),
          const SizedBox(height: BeeSpacing.md),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: BeeSpacing.lg),
            child: HoldingsSortRow(),
          ),
          const SizedBox(height: BeeSpacing.sm),

          Expanded(
            child: async.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => BeeEmptyState(
                icon: Icons.error_outline,
                title: l10n.commonErrorTitle,
                subtitle: l10n.commonErrorSubtitle,
                actionLabel: l10n.commonRetry,
                onAction: () => ref.invalidate(filteredHoldingsProvider),
              ),
              data: (list) => list.isEmpty
                  ? BeeEmptyState(
                      icon: Icons.search_off,
                      title: l10n.holdingsEmptyTitle,
                      subtitle: l10n.holdingsEmptySubtitle,
                    )
                  : RefreshIndicator(
                      color: colors.honey,
                      onRefresh: () async {
                        // 触发各 provider 重拉；PriceCache 里都是 stale-
                        // while-revalidate 的，所以 invalidate 会强制重走
                        // Stage 2 网络刷新
                        ref.invalidate(portfolioHoldingsProvider);
                        // 等一帧让 provider 重新订阅，不然 indicator 转一下
                        // 就消失用户感觉"没生效"
                        await Future<void>.delayed(
                          const Duration(milliseconds: 400),
                        );
                      },
                      child: ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: list.length,
                        separatorBuilder: (_, __) => Divider(
                          height: BeeStroke.hairline,
                          color: colors.hairline,
                          indent: BeeSpacing.lg,
                          endIndent: BeeSpacing.lg,
                        ),
                        itemBuilder: (_, i) {
                          final h = list[i];
                          // swipe-to-delete 与流水页一致；长按交互废弃
                          return Dismissible(
                            key: ValueKey('asset-${h.id}'),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              color: colors.red.withValues(alpha: 0.16),
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(
                                right: BeeSpacing.lg,
                              ),
                              child: Icon(
                                Icons.delete_outline,
                                color: colors.red,
                                size: BeeIconSize.md,
                              ),
                            ),
                            confirmDismiss: (_) => confirmDeleteAsset(
                              context,
                              ref,
                              assetId: h.id,
                              symbol: h.symbol,
                              category: h.category,
                            ),
                            child: HoldingTile(
                              holding: h,
                              onTap: () => context.pushNamed(
                                AppRoutes.nAssetDetail,
                                pathParameters: {'id': h.symbol},
                              ),
                            ),
                          );
                        },
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
