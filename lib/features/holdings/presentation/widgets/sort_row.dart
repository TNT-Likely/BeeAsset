// 排序切换行（按市值 / 按涨跌 / 字母）。放在 chips 下、列表上。

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/bee_color_tokens.dart';
import '../../providers/holdings_providers.dart';

class HoldingsSortRow extends ConsumerWidget {
  const HoldingsSortRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;
    final sort = ref.watch(holdingsSortProvider);

    final options = <(HoldingsSort, String)>[
      (HoldingsSort.marketValue, l10n.holdingsSortByValue),
      (HoldingsSort.changePercent, l10n.holdingsSortByChange),
      (HoldingsSort.alphabetical, l10n.holdingsSortByName),
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          l10n.holdingsSectionTitle,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: colors.ink4,
                letterSpacing: 0.6,
              ),
        ),
        Row(
          children: [
            for (var i = 0; i < options.length; i++) ...[
              if (i > 0) const SizedBox(width: BeeSpacing.md),
              GestureDetector(
                onTap: () => ref.read(holdingsSortProvider.notifier).state =
                    options[i].$1,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      options[i].$2,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: sort == options[i].$1
                                ? colors.honey
                                : colors.ink3,
                            fontWeight: sort == options[i].$1
                                ? FontWeight.w600
                                : FontWeight.w500,
                          ),
                    ),
                    if (sort == options[i].$1)
                      Icon(
                        Icons.keyboard_arrow_down,
                        size: BeeIconSize.xs,
                        color: colors.honey,
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
