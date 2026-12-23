// Holdings 列表的单行：AssetGlyph + symbol + 类别标签 + 市值 + 涨跌。

import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/enums/asset_category.dart';
import '../../../../core/finance/fx_converter.dart';
import '../../../../core/finance/holding_metrics.dart';
import '../../../../core/finance/range_mapping.dart';
import '../../../../core/finance/types.dart';
import '../../../../core/utils/asset_category_label.dart';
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
import '../../../dashboard/providers/dashboard_providers.dart';
import '../../../portfolio/models/portfolio_holding.dart';

class HoldingTile extends ConsumerWidget {
  final PortfolioHolding holding;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  const HoldingTile({
    super.key,
    required this.holding,
    this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;
    final hidden = ref.watch(hideAmountsProvider);
    final baseCcy = ref.watch(baseCurrencyProvider);
    final baseSym = currencySymbol(baseCcy);
    // 原币显示：主区永远是资产原币（如 NVDA 用 USD）；只有原币 != 主货币时
    // 副行展示主货币换算（≈ ¥...）。FX 服务在主货币切换时会自动重新拉。
    final originalSym = currencySymbol(holding.currency);
    final showFxCopy = holding.currency.toUpperCase() != baseCcy.toUpperCase();
    final fxRates = ref.watch(fxRatesProvider).valueOrNull;
    final fx = FxConverter(rates: fxRates, baseCurrency: baseCcy);
    final metrics = HoldingMetrics(holding, fx);
    final convertedValue = showFxCopy
        ? fx.toBase(Money(holding.marketValueOrCost, holding.currency)).amount
        : holding.marketValueOrCost;
    // 累计收益率:HoldingMetrics 统一处理普通资产 vs cash 跨币种两路径。
    // cash 跨币种需要 fxStartRate(从 fxHistoryProvider 拿 createdAt 当天的
    // close),widget 端 watch + 提供。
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
        fxStartRate =
            Decimal.parse(usable.first.close.toStringAsFixed(8));
      }
    }
    final changePct = metrics.returnPercentInBase(fxStartRate: fxStartRate);
    final up = (changePct ?? 0) >= 0;
    final changeColor = up ? colors.gain : colors.loss;
    final glyphTint = assetCategoryTint(holding.category, colors);

    final categoryLabel = assetCategoryLabel(holding.category, l10n);

    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: BeeSpacing.lg,
          vertical: BeeSpacing.md,
        ),
        child: Row(
          children: [
            AssetGlyph(symbol: holding.symbol, tint: glyphTint),
            const SizedBox(width: BeeSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          holding.symbol,
                          style: Theme.of(context).textTheme.titleMedium,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: BeeSpacing.sm),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: BeeSpacing.sm,
                          vertical: BeeSpacing.xxs,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surface2,
                          borderRadius: BorderRadius.circular(BeeRadius.r0),
                        ),
                        child: Text(
                          categoryLabel,
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: colors.ink3,
                                    fontWeight: FontWeight.w500,
                                  ),
                        ),
                      ),
                    ],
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
            // 小趋势图(累计持有期收盘曲线)。range 按持有天数自适应,clamp
            // 到 asset.createdAt 之后,反映"自买入起"的市场轨迹。
            _MiniSparkline(
              holding: holding,
              tint: changeColor,
            ),
            const SizedBox(width: BeeSpacing.md),
            SizedBox(
              width: 96,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // 主区：原币市值（资产追踪语义，不被汇率波动扭曲）
                  Text(
                    hidden
                        ? '•••'
                        : '$originalSym${formatCompactAmount(holding.marketValueOrCost.toDouble(), l10n)}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  // 副区：原币 != 主货币时显示主货币换算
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

/// 小尺寸 sparkline(持仓行右侧)。range 按持有天数自适应,数据按
/// asset.createdAt 切片,显示"自买入起"的累计走势。Yahoo 不支持 symbol
/// (cash / other)时占位一条暗色线。
class _MiniSparkline extends ConsumerWidget {
  final PortfolioHolding holding;
  final Color tint;
  const _MiniSparkline({required this.holding, required this.tint});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.beeColors;
    final baseCcy = ref.watch(baseCurrencyProvider);
    final createdAt = holding.asset.createdAt;
    final daysHeld = DateTime.now().difference(createdAt).inDays;
    final range = historyRangeForHoldingDays(daysHeld);
    final isFxChart = holding.category == AssetCategory.cash &&
        holding.currency.toUpperCase() != baseCcy.toUpperCase();
    final async = isFxChart
        ? ref.watch(
            fxHistoryProvider(
              FxHistoryKey(
                holding.currency.toUpperCase(),
                baseCcy,
                range,
              ),
            ),
          )
        : ref.watch(
            historyProvider(
              HistoryKey(holding.symbol, holding.category, range),
            ),
          );
    final raw = async.valueOrNull ?? const <HistoryPoint>[];
    // 切到 createdAt 之后,只展示用户实际持有期的走势。
    final clamped =
        raw.where((p) => !p.time.isBefore(createdAt)).toList();
    final data = clamped.length >= 2 ? clamped : raw;
    if (data.length < 2) {
      return SizedBox(
        width: 50,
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
      width: 50,
      height: 24,
      color: tint,
    );
  }
}
