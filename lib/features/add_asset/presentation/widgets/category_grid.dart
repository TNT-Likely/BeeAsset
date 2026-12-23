// AddAsset 第 1 步：大斜体标题 + 副标题 + 7 类资产 grid。
//
// 设计稿：screens-more.jsx step=='pick' 分支
//   - 大号斜体 "添加 / 资产" 标题（34pt italic）
//   - 副标题（13pt ink3）
//   - 2 列 grid，每卡带 icon + 类别名 + sub-description
// W6+ 会加回"智能导入"hero 卡；MVP 阶段不做。

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/enums/asset_category.dart';
import '../../../../core/utils/asset_category_label.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/bee_color_tokens.dart';
import '../../providers/add_asset_provider.dart';

class CategoryGrid extends ConsumerWidget {
  const CategoryGrid({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;

    // (category, icon, tint) —— 顺序和设计稿一致。
    final tiles = <(AssetCategory, IconData, Color)>[
      (AssetCategory.stock, Icons.trending_up, colors.honey),
      (AssetCategory.crypto, Icons.currency_bitcoin, colors.violet),
      (AssetCategory.etf, Icons.pie_chart_outline, colors.blue),
      (AssetCategory.fund, Icons.account_balance_outlined, colors.honeySoft),
      (AssetCategory.commodity, Icons.diamond_outlined, colors.honeyDeep),
      (AssetCategory.cash, Icons.savings_outlined, colors.green),
      (AssetCategory.other, Icons.more_horiz, colors.ink3),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        BeeSpacing.lg,
        BeeSpacing.md,
        BeeSpacing.lg,
        BeeSpacing.xxl,
      ),
      children: [
        // ── 大号斜体标题 ──
        Text(
          l10n.addAssetStepCategoryTitle,
          style: Theme.of(context).textTheme.displayLarge?.copyWith(
                color: colors.ink,
                fontStyle: FontStyle.italic,
                fontWeight: FontWeight.w400,
                letterSpacing: -1,
                height: 1.1,
              ),
        ),
        const SizedBox(height: BeeSpacing.sm),
        // ── 副标题 ──
        Text(
          l10n.addAssetStepCategorySubtitle,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colors.ink3,
                height: 1.5,
              ),
        ),
        const SizedBox(height: BeeSpacing.xl),

        // ── 7 类 grid ──
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: BeeSpacing.sm,
          crossAxisSpacing: BeeSpacing.sm,
          // 130 height / 宽度 ~170（屏宽 - 两边 padding - 中间 gap 再除 2），比例约 1.31
          childAspectRatio: 1.3,
          children: [
            for (final (cat, icon, tint) in tiles)
              _CategoryTile(
                category: cat,
                icon: icon,
                tint: tint,
                label: assetCategoryLabel(cat, l10n),
                sub: assetCategorySubLabel(cat, l10n),
                onTap: () =>
                    ref.read(addAssetProvider.notifier).selectCategory(cat),
              ),
          ],
        ),
      ],
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final AssetCategory category;
  final IconData icon;
  final Color tint;
  final String label;
  final String sub;
  final VoidCallback onTap;

  const _CategoryTile({
    required this.category,
    required this.icon,
    required this.tint,
    required this.label,
    required this.sub,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.beeColors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(BeeRadius.r3),
      child: Container(
        padding: const EdgeInsets.all(BeeSpacing.md),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(BeeRadius.r3),
          border: Border.all(color: colors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: BeeIconSize.glyph,
              height: BeeIconSize.glyph,
              decoration: BoxDecoration(
                color: tint.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(BeeRadius.r2),
              ),
              child: Icon(icon, size: BeeIconSize.md, color: tint),
            ),
            const Spacer(),
            Text(
              label,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: colors.ink,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: BeeSpacing.xxs),
            Text(
              sub,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.ink3,
                    height: 1.4,
                  ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
