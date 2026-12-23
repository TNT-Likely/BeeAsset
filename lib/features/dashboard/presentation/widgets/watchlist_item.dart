// Dashboard 关注资产行：symbol + 名称 + (预留 sparkline 位) + 市值 + 涨跌。
// W4-5b：切到 PortfolioHolding。sparkline 的历史数据 W5+ 才接入，先给 0 宽度占位。

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/enums/asset_category.dart';
import '../../../../core/finance/fx_converter.dart';
import '../../../../core/finance/types.dart';
import '../../../../core/utils/asset_tint.dart';
import '../../../../core/utils/currency_symbol.dart';
import '../../../../core/utils/number_format.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../services/price/price_history_provider.dart';
import '../../../../services/price/price_models.dart';
import '../../../../services/price/price_providers.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/bee_color_tokens.dart';
import '../../../../theme/theme_providers.dart';
import '../../../../widgets/widgets.dart';
import '../../../portfolio/models/portfolio_holding.dart';
import '../../providers/dashboard_providers.dart';

class WatchlistItem extends ConsumerWidget {
  final PortfolioHolding holding;
  final VoidCallback? onTap;
  const WatchlistItem({super.key, required this.holding, this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;
    final hidden = ref.watch(hideAmountsProvider);
    final baseCcy = ref.watch(baseCurrencyProvider);
    final baseSym = currencySymbol(baseCcy);
    final originalSym = currencySymbol(holding.currency);
    final fx = FxConverter(
      rates: ref.watch(fxRatesProvider).valueOrNull,
      baseCurrency: baseCcy,
    );
    final showFxCopy = fx.requiresFx(holding.currency);
    final convertedValue = showFxCopy
        ? fx.toBase(Money(holding.marketValueOrCost, holding.currency)).amount
        : holding.marketValueOrCost;
    final changePct = holding.dayChangePercent;
    final up = holding.isUp;
    final changeColor = up ? colors.gain : colors.loss;
    final glyphTint = assetCategoryTint(holding.category, colors);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: BeeSpacing.md),
        child: Row(
          children: [
            AssetGlyph(symbol: holding.symbol, tint: glyphTint),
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
                    holding.displayName,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colors.ink3,
                        ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            // cash + 非主货币 → fx 走势（USD/CNY 之类）；其他类走 ticker 历史
            _WatchlistSparkline(
              symbol: holding.symbol,
              category: holding.category,
              currency: holding.currency,
              tint: changeColor,
            ),
            const SizedBox(width: BeeSpacing.md),
            SizedBox(
              width: 96,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    hidden
                        ? '•••'
                        : '$originalSym${formatCompactAmount(holding.marketValueOrCost.toDouble(), l10n)}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  if (!hidden && showFxCopy)
                    Text(
                      '≈ $baseSym${formatCompactAmount(convertedValue.toDouble(), l10n)}',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: colors.ink4,
                          ),
                    ),
                  const SizedBox(height: BeeSpacing.xxs),
                  Text(
                    changePct == null
                        ? '--'
                        : '${up ? '+' : ''}${changePct.toStringAsFixed(2)}%',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: changePct == null ? colors.ink3 : changeColor,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WatchlistSparkline extends ConsumerWidget {
  final String symbol;
  final AssetCategory category;
  final String currency;
  final Color tint;
  const _WatchlistSparkline({
    required this.symbol,
    required this.category,
    required this.currency,
    required this.tint,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.beeColors;
    final baseCcy = ref.watch(baseCurrencyProvider);
    final isFxChart = category == AssetCategory.cash &&
        currency.toUpperCase() != baseCcy.toUpperCase();
    final async = isFxChart
        ? ref.watch(
            fxHistoryProvider(
              FxHistoryKey(
                currency.toUpperCase(),
                baseCcy,
                HistoryRange.m1,
              ),
            ),
          )
        : ref.watch(
            historyProvider(HistoryKey(symbol, category, HistoryRange.m1)),
          );
    final data = async.valueOrNull ?? const <HistoryPoint>[];
    if (data.length < 2) {
      return SizedBox(
        width: 60,
        height: 24,
        child: Center(
          child: Container(
            height: BeeStroke.hairline,
            color: colors.hairline,
          ),
        ),
      );
    }
    return BeeSparkline(
      data: data.map((p) => p.close).toList(),
      width: 60,
      height: 24,
      color: tint,
    );
  }
}
