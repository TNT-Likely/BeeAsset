// Transactions 页 FAB 唤起的资产选择 sheet。
// 用户选一条资产 → pop 返回该 holding → 调用方再开 AddTransactionSheet。

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/asset_category_label.dart';
import '../../../../core/utils/asset_tint.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/bee_color_tokens.dart';
import '../../../../widgets/widgets.dart';
import '../../../dashboard/providers/dashboard_providers.dart';
import '../../../portfolio/models/portfolio_holding.dart';

/// 打开资产选择 sheet；用户选了就返回 holding，取消则 null。
Future<PortfolioHolding?> showPickAssetSheet(BuildContext context) {
  return showModalBottomSheet<PortfolioHolding>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const PickAssetSheet(),
  );
}

class PickAssetSheet extends ConsumerWidget {
  const PickAssetSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;
    final holdings =
        ref.watch(portfolioHoldingsProvider).valueOrNull ?? const [];

    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      maxChildSize: 0.9,
      minChildSize: 0.4,
      expand: false,
      builder: (_, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: colors.bg,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(BeeRadius.r3),
            ),
          ),
          child: Column(
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(top: BeeSpacing.sm),
                decoration: BoxDecoration(
                  color: colors.ink4,
                  borderRadius: BorderRadius.circular(BeeRadius.xs),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  BeeSpacing.lg,
                  BeeSpacing.md,
                  BeeSpacing.lg,
                  BeeSpacing.sm,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.addTxPickAssetTitle,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, color: colors.ink3),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: holdings.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(BeeSpacing.xl),
                          child: Text(
                            l10n.addTxPickAssetEmpty,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: colors.ink3),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    : ListView.separated(
                        controller: scrollController,
                        itemCount: holdings.length,
                        separatorBuilder: (_, __) => Divider(
                          height: BeeStroke.hairline,
                          color: colors.hairline,
                          indent: BeeSpacing.lg,
                          endIndent: BeeSpacing.lg,
                        ),
                        itemBuilder: (_, i) {
                          final h = holdings[i];
                          return _AssetRow(
                            holding: h,
                            onTap: () => Navigator.of(context).pop(h),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AssetRow extends StatelessWidget {
  final PortfolioHolding holding;
  final VoidCallback onTap;
  const _AssetRow({required this.holding, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;
    final tint = assetCategoryTint(holding.category, colors);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: BeeSpacing.lg,
          vertical: BeeSpacing.md,
        ),
        child: Row(
          children: [
            AssetGlyph(symbol: holding.symbol, tint: tint),
            const SizedBox(width: BeeSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    holding.symbol,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: BeeSpacing.xxs),
                  Text(
                    '${holding.displayName} · '
                    '${assetCategoryLabel(holding.category, l10n)}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colors.ink3,
                        ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: BeeIconSize.xs,
              color: colors.ink4,
            ),
          ],
        ),
      ),
    );
  }
}
