// 我的持仓卡：市值 + 成本 + 数量 + 累计收益。
// 普通资产 / cash 跨币种 / quote 缺失三路径都收口到 HoldingMetrics。

import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/finance/fx_converter.dart';
import '../../../../core/finance/holding_metrics.dart';
import '../../../../core/finance/range_mapping.dart';
import '../../../../core/finance/types.dart';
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
import '../../../dashboard/providers/dashboard_providers.dart';
import '../../../portfolio/models/portfolio_holding.dart';

class PositionCard extends ConsumerWidget {
  final PortfolioHolding holding;
  const PositionCard({super.key, required this.holding});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;
    final hidden = ref.watch(hideAmountsProvider);

    final baseCcy = ref.watch(baseCurrencyProvider);
    final baseSym = currencySymbol(baseCcy);
    final originalSym = currencySymbol(holding.currency);
    final showFxCopy = holding.currency.toUpperCase() != baseCcy.toUpperCase();
    final fxRates = ref.watch(fxRatesProvider).valueOrNull;
    final fx = FxConverter(rates: fxRates, baseCurrency: baseCcy);
    final metrics = HoldingMetrics(holding, fx);
    final convertedValue = showFxCopy
        ? fx.toBase(Money(holding.marketValueOrCost, holding.currency)).amount
        : holding.marketValueOrCost;

    // cash 跨币种需要 fxStartRate;其他路径不需要(metrics 内部处理)。
    Decimal? fxStartRate;
    if (metrics.fxRoute == FxRouteKind.cashCrossCurrency) {
      final daysHeld =
          DateTime.now().difference(holding.asset.createdAt).inDays;
      final fxHistRange = historyRangeForHoldingDays(daysHeld);
      final fxKey = FxHistoryKey(
        holding.currency.toUpperCase(),
        baseCcy,
        fxHistRange,
      );
      final fxHist =
          ref.watch(fxHistoryProvider(fxKey)).valueOrNull ??
              const <HistoryPoint>[];
      final clamped = fxHist
          .where((p) => !p.time.isBefore(holding.asset.createdAt))
          .toList();
      final usable = clamped.length >= 2 ? clamped : fxHist;
      if (usable.length >= 2 && usable.first.close > 0) {
        fxStartRate = Decimal.parse(usable.first.close.toStringAsFixed(8));
      }
    }
    final profitMoney = metrics.profitInBase(fxStartRate: fxStartRate);
    final profitPct = metrics.returnPercentInBase(fxStartRate: fxStartRate);
    final profit = profitMoney?.amount.toDouble();
    final profitSym = profitMoney == null
        ? originalSym
        : currencySymbol(profitMoney.currency);
    final hasProfit = profit != null && profitPct != null;
    final up = (profit ?? 0) >= 0;
    final accent = up ? colors.gain : colors.loss;

    return BeeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.detailMyPosition,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: colors.honey,
                  letterSpacing: 0.6,
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: BeeSpacing.sm),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hidden
                          ? '•••'
                          : '$originalSym${formatCompactAmount(holding.marketValueOrCost.toDouble(), l10n)}',
                      style:
                          Theme.of(context).textTheme.displayMedium?.copyWith(
                                color: colors.ink,
                                height: 1.0,
                              ),
                    ),
                    if (!hidden && showFxCopy) ...[
                      const SizedBox(height: BeeSpacing.xxs),
                      Text(
                        '≈ $baseSym${formatCompactAmount(convertedValue.toDouble(), l10n)}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: colors.ink3,
                            ),
                      ),
                    ],
                    const SizedBox(height: BeeSpacing.xxs),
                    Text(
                      '${_fmtQty(holding.quantity.toDouble())} · '
                      '${l10n.detailCost} $originalSym${holding.costPrice.toDouble().toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: colors.ink3,
                          ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    hidden
                        ? '•••'
                        : hasProfit
                            ? '${up ? '+' : '-'}$profitSym${formatCompactAmount(profit.abs(), l10n)}'
                            : '--',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: hasProfit ? accent : colors.ink3,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: BeeSpacing.xxs),
                  Text(
                    hasProfit
                        ? '${up ? '+' : ''}${profitPct.toStringAsFixed(2)}% ${l10n.detailCumulative}'
                        : l10n.detailCumulative,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: hasProfit ? accent : colors.ink3,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

String _fmtQty(double v) {
  if (v == v.truncateToDouble()) return v.toStringAsFixed(0);
  return v.toStringAsFixed(4);
}

