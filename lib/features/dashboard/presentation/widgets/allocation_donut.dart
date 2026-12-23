// Dashboard 资产配置环 —— 复用 BeeDonut + 右侧图例。
// W4-5b 起：消费 `portfolioAllocationProvider` 的 AsyncValue；loading / error /
// 空结果都不显示卡片，避免给用户"空壳饼图"这种 UI 伪象。

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/enums/asset_category.dart';
import '../../../../core/utils/asset_category_label.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/bee_color_tokens.dart';
import '../../../../widgets/widgets.dart';
import '../../providers/dashboard_providers.dart';

class AllocationCard extends ConsumerWidget {
  final VoidCallback? onViewAll;
  const AllocationCard({super.key, this.onViewAll});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;
    final allocation =
        ref.watch(portfolioAllocationProvider).valueOrNull ?? const [];

    if (allocation.isEmpty) return const SizedBox.shrink();

    final categoryColor = <AssetCategory, Color>{
      AssetCategory.stock: colors.honey,
      AssetCategory.crypto: colors.violet,
      AssetCategory.etf: colors.blue,
      AssetCategory.fund: colors.honeySoft,
      AssetCategory.commodity: colors.honeyDeep,
      AssetCategory.cash: colors.green,
      AssetCategory.other: colors.ink3,
    };

    return BeeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.dashboardAllocation,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              if (onViewAll != null)
                BeeButton(
                  label: l10n.dashboardViewAnalysis,
                  variant: BeeButtonVariant.text,
                  onPressed: onViewAll,
                ),
            ],
          ),
          const SizedBox(height: BeeSpacing.md),
          Row(
            children: [
              BeeDonut(
                size: 90,
                stroke: 12,
                segments: [
                  for (final seg in allocation)
                    BeeDonutSegment(
                      value: seg.percent,
                      color: categoryColor[seg.category] ?? colors.ink3,
                    ),
                ],
              ),
              const SizedBox(width: 14),
              // 2 列 Wrap：对齐设计稿 grid-cols 1fr 1fr / gap 6px 12px / dot 8x8
              Expanded(
                child: LayoutBuilder(
                  builder: (ctx, c) {
                    final col = (c.maxWidth - 12) / 2;
                    return Wrap(
                      spacing: 12,
                      runSpacing: 6,
                      children: [
                        for (final seg in allocation)
                          SizedBox(
                            width: col,
                            child: Row(
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: categoryColor[seg.category] ??
                                        colors.ink3,
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    assetCategoryLabel(seg.category, l10n),
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: colors.ink2,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Text(
                                  '${seg.percent.toInt()}%',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: colors.ink,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
