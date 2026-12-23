// 资产详情 · 历史周期筛选 chip 行：1M / 3M / 6M / 1Y / Max。
// 对齐设计稿 step='detail' 的 range toggle row。
//
// 绑定 HistoryRange 枚举；1D / 1W 现网关不支持（Yahoo chart 要 intraday interval），
// 留到后期接 quote 聚合再加。

import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../services/price/price_models.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/bee_color_tokens.dart';

class RangeSelector extends StatelessWidget {
  final HistoryRange selected;
  final Color accent;
  final ValueChanged<HistoryRange> onChanged;

  /// MVP 默认 5 档。Yahoo 支持到 max；1D/1W 要 intraday，后期加。
  static const _ranges = <HistoryRange>[
    HistoryRange.m1,
    HistoryRange.m3,
    HistoryRange.m6,
    HistoryRange.y1,
    HistoryRange.all,
  ];

  const RangeSelector({
    super.key,
    required this.selected,
    required this.accent,
    required this.onChanged,
  });

  String _labelFor(HistoryRange r, AppLocalizations l10n) {
    return switch (r) {
      HistoryRange.m1 => l10n.range1M,
      HistoryRange.m3 => l10n.range3M,
      HistoryRange.m6 => l10n.range6M,
      HistoryRange.y1 => l10n.range1Y,
      HistoryRange.y2 => l10n.range2Y,
      HistoryRange.y5 => l10n.range5Y,
      HistoryRange.all => l10n.rangeAll,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;
    return Row(
      children: [
        for (final r in _ranges) ...[
          Expanded(
            child: GestureDetector(
              onTap: () => onChanged(r),
              child: AnimatedContainer(
                duration: BeeMotion.fast,
                padding:
                    const EdgeInsets.symmetric(vertical: BeeSpacing.xs + 2),
                decoration: BoxDecoration(
                  color: selected == r
                      ? accent.withValues(alpha: 0.14)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(BeeRadius.r5),
                ),
                alignment: Alignment.center,
                child: Text(
                  _labelFor(r, l10n),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: selected == r ? accent : colors.ink3,
                        fontWeight: selected == r
                            ? FontWeight.w700
                            : FontWeight.w500,
                        letterSpacing: 0.4,
                      ),
                ),
              ),
            ),
          ),
          if (r != _ranges.last) const SizedBox(width: BeeSpacing.xs),
        ],
      ],
    );
  }
}
