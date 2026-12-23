// Asset Detail 顶部：大价格 + 单 chip(选中周期内资产的波动率 + 单价波动)。
//
// 简化产品模型(主理人定):
//   - chip 仅显示**资产视角**: pct% + 单价绝对差(原币),无"/单位"后缀
//   - 资产视角与持仓无关:今天买入也展示市场走势 chip
//   - 无历史 / 无 quote → chip 隐藏
//   - label "近 1 月" / "近 1 年" / "Max" 等

import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/enums/asset_category.dart';
import '../../../../core/finance/fx_converter.dart';
import '../../../../core/finance/range_mapping.dart';
import '../../../../core/finance/types.dart';
import '../../../../core/utils/asset_category_label.dart';
import '../../../../core/utils/currency_symbol.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../services/price/price_models.dart';
import '../../../../services/price/price_providers.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/bee_color_tokens.dart';
import '../../../../theme/theme_providers.dart';
import '../../../portfolio/models/portfolio_holding.dart';

class PriceHero extends ConsumerWidget {
  final PortfolioHolding holding;
  final HistoryRange? range;
  /// 历史价格序列,chip 起点价格用此查找。
  final List<HistoryPoint>? fullHistory;

  const PriceHero({
    super.key,
    required this.holding,
    this.range,
    this.fullHistory,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;

    final baseCcy = ref.watch(baseCurrencyProvider);
    final baseSym = currencySymbol(baseCcy);
    final originalSym = currencySymbol(holding.currency);
    final fx = FxConverter(
      rates: ref.watch(fxRatesProvider).valueOrNull,
      baseCurrency: baseCcy,
    );
    final showFxCopy = fx.requiresFx(holding.currency);

    final effectivePrice = holding.currentPrice ??
        (holding.category == AssetCategory.cash ? Decimal.one : null);

    final priceText = effectivePrice == null
        ? '--'
        : '$originalSym${effectivePrice.toDouble().toStringAsFixed(2)}';

    final convertedPriceText = (showFxCopy && effectivePrice != null)
        ? () {
            final converted =
                fx.toBase(Money(effectivePrice, holding.currency));
            return '≈ $baseSym${converted.amount.toDouble().toStringAsFixed(2)}';
          }()
        : null;

    final chip = _computeChip(l10n, fx, originalSym, baseSym, baseCcy);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${holding.displayName} · ${assetCategoryLabel(holding.category, l10n)}',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colors.ink3,
              ),
        ),
        const SizedBox(height: BeeSpacing.sm),
        Text(
          priceText,
          style: Theme.of(context).textTheme.displayLarge?.copyWith(
                color: colors.ink,
                height: 1.0,
              ),
        ),
        if (convertedPriceText != null) ...[
          const SizedBox(height: BeeSpacing.xxs),
          Text(
            convertedPriceText,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.ink3,
                ),
          ),
        ],
        if (chip != null) ...[
          const SizedBox(height: BeeSpacing.sm),
          _ChangeChipRow(
            label: chip.label,
            pct: chip.pct,
            valueText: chip.valueText,
            colors: colors,
          ),
        ],
      ],
    );
  }

  /// 计算单 chip:选中周期内资产价格的波动率 + 单价绝对差。
  /// 普通资产用 quote.price 作 todayPrice,单位 = 原币;
  /// cash 跨币种用 fxRates 当下 rate(USD→base)作 todayPrice,单位 = base 币;
  /// cash 同币种 / 无 quote / 无历史 → 隐藏。
  _ChipData? _computeChip(
    AppLocalizations l10n,
    FxConverter fx,
    String originalSym,
    String baseSym,
    String baseCcy,
  ) {
    final hist = fullHistory;
    final r = range;
    if (hist == null || hist.length < 2 || r == null) return null;

    final isCashCrossCcy = holding.category == AssetCategory.cash &&
        fx.requiresFx(holding.currency);

    final double? todayPriceD;
    final String chipUnitSym;
    if (isCashCrossCcy) {
      todayPriceD = fx.rateNow(holding.currency)?.toDouble();
      chipUnitSym = baseSym;
    } else {
      todayPriceD = holding.currentPrice?.toDouble();
      chipUnitSym = originalSym;
    }
    if (todayPriceD == null) return null;

    // Max range:用历史序列最早一个点作为起点(等价于"市场最大窗口")。
    // 其他 range:按 duration 反推 rangeStart。
    final priceAtStart = r == HistoryRange.all
        ? hist.first.close
        : _priceAtOrAfter(hist, DateTime.now().subtract(r.duration));
    if (priceAtStart == null || priceAtStart <= 0) return null;

    final pct = (todayPriceD - priceAtStart) / priceAtStart * 100;
    final delta = todayPriceD - priceAtStart;
    return _ChipData(
      label: _periodLabel(l10n, r),
      pct: pct,
      valueText: '$chipUnitSym${delta.abs().toStringAsFixed(2)}',
    );
  }

  double? _priceAtOrAfter(List<HistoryPoint> sorted, DateTime target) {
    if (sorted.isEmpty) return null;
    for (final p in sorted) {
      if (!p.time.isBefore(target)) return p.close;
    }
    return sorted.last.close;
  }

  String _periodLabel(AppLocalizations l10n, HistoryRange r) {
    return switch (r) {
      HistoryRange.m1 => l10n.chartPeriodPast1M,
      HistoryRange.m3 => l10n.chartPeriodPast3M,
      HistoryRange.m6 => l10n.chartPeriodPast6M,
      HistoryRange.y1 => l10n.chartPeriodPast1Y,
      HistoryRange.y2 => l10n.chartPeriodPast2Y,
      HistoryRange.y5 => l10n.chartPeriodPast5Y,
      HistoryRange.all => l10n.chartPeriodAll,
    };
  }
}

// _durationOf 已删除,改用 lib/core/finance/range_mapping.dart 的
// HistoryRangeMapping.duration extension(直接 r.duration)。

class _ChipData {
  final String label;
  final double pct;
  final String valueText;
  const _ChipData({
    required this.label,
    required this.pct,
    required this.valueText,
  });
}

class _ChangeChipRow extends StatelessWidget {
  final String label;
  final double pct;
  final String valueText;
  final BeeColors colors;
  const _ChangeChipRow({
    required this.label,
    required this.pct,
    required this.valueText,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    final up = pct >= 0;
    final accent = up ? colors.gain : colors.loss;
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: BeeSpacing.md,
            vertical: BeeSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(BeeRadius.r5),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                up ? Icons.arrow_upward : Icons.arrow_downward,
                size: BeeIconSize.xs,
                color: accent,
              ),
              const SizedBox(width: BeeSpacing.xs),
              Text(
                '${pct.toStringAsFixed(2)}% · $valueText',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: accent,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
        ),
        const SizedBox(width: BeeSpacing.sm),
        Flexible(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.ink4,
                ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
