// 横向分类 chips：全部 + 7 种资产类别。选中态用 honey 填充。
// W4-5b：key 类型从 String 改为 AssetCategory。

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/enums/asset_category.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/bee_color_tokens.dart';
import '../../providers/holdings_providers.dart';

class HoldingsCategoryChips extends ConsumerWidget {
  const HoldingsCategoryChips({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;
    final selected = ref.watch(holdingsCategoryProvider);

    // null = 全部；其余顺序对齐设计稿。
    final entries = <(AssetCategory?, String)>[
      (null, l10n.categoryAll),
      (AssetCategory.stock, l10n.categoryStock),
      (AssetCategory.crypto, l10n.categoryCrypto),
      (AssetCategory.etf, l10n.categoryEtf),
      (AssetCategory.fund, l10n.categoryFund),
      (AssetCategory.commodity, l10n.categoryCommodity),
      (AssetCategory.cash, l10n.categoryCash),
      (AssetCategory.other, l10n.categoryOther),
    ];

    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: BeeSpacing.lg),
        itemCount: entries.length,
        separatorBuilder: (_, __) => const SizedBox(width: BeeSpacing.sm),
        itemBuilder: (_, i) {
          final (key, label) = entries[i];
          final isSelected = selected == key;
          return GestureDetector(
            onTap: () =>
                ref.read(holdingsCategoryProvider.notifier).state = key,
            child: AnimatedContainer(
              duration: BeeMotion.fast,
              padding: const EdgeInsets.symmetric(
                horizontal: BeeSpacing.md,
                vertical: BeeSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: isSelected ? colors.honey : colors.surface2,
                borderRadius: BorderRadius.circular(BeeRadius.r5),
                border: Border.all(
                  color: isSelected ? colors.honey : colors.border,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: isSelected ? colors.honeyInk : colors.ink2,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
          );
        },
      ),
    );
  }
}
