// 单条交易行（左色块 + symbol + 名称 · 类型 + 右侧金额）。
// 和 AssetDetail 里的 _TxRow 类似但会额外展示 asset 名字（流水列表没有资产上下文）。
// W8 polish：金额按 asset 原币显示，原币 != 主货币时副行 ≈ 主货币换算（fxRates）。

import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/enums/transaction_type.dart';
import '../../../../core/finance/fx_converter.dart';
import '../../../../core/finance/types.dart';
import '../../../../core/utils/currency_symbol.dart';
import '../../../../core/utils/number_format.dart';
import '../../../../data/database.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../services/price/price_providers.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/bee_color_tokens.dart';
import '../../../../theme/theme_providers.dart';

class TransactionRow extends ConsumerWidget {
  final Transaction tx;
  final String assetName;
  final String assetSymbol;
  final String assetCurrency;
  const TransactionRow({
    super.key,
    required this.tx,
    required this.assetName,
    required this.assetSymbol,
    required this.assetCurrency,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;
    final baseCcy = ref.watch(baseCurrencyProvider);
    final baseSym = currencySymbol(baseCcy);
    final originalSym = currencySymbol(assetCurrency);
    final fx = FxConverter(
      rates: ref.watch(fxRatesProvider).valueOrNull,
      baseCurrency: baseCcy,
    );
    final showFxCopy = fx.requiresFx(assetCurrency);

    final (typeLabel, tint, inflow) = switch (tx.type) {
      TransactionType.buy => (l10n.txTypeBuy, colors.red, false),
      TransactionType.sell => (l10n.txTypeSell, colors.green, true),
      TransactionType.dividend => (l10n.txTypeDividend, colors.honey, true),
      TransactionType.deposit => (l10n.txTypeDeposit, colors.green, true),
      TransactionType.withdraw => (l10n.txTypeWithdraw, colors.red, false),
    };

    final amountDec = Decimal.tryParse(tx.amount) ?? Decimal.zero;
    final amount = amountDec.toDouble();
    final prefix = inflow ? '+' : '-';
    // 主货币换算(仅在原币 != 主货币时展示副行)
    final convertedAmount = showFxCopy
        ? fx.toBase(Money(amountDec, assetCurrency)).amount.toDouble()
        : 0.0;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: BeeSpacing.lg,
        vertical: BeeSpacing.md,
      ),
      child: Row(
        children: [
          Container(
            width: BeeSpacing.sm,
            height: BeeSpacing.sm,
            decoration: BoxDecoration(
              color: tint,
              borderRadius: BorderRadius.circular(BeeRadius.xs),
            ),
          ),
          const SizedBox(width: BeeSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        assetSymbol,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: colors.ink,
                              fontWeight: FontWeight.w600,
                            ),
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
                        color: tint.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(BeeRadius.r0),
                      ),
                      child: Text(
                        typeLabel,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: tint,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: BeeSpacing.xxs),
                Text(
                  '$assetName · ${DateFormat('HH:mm').format(tx.date)}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.ink3,
                      ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$prefix$originalSym${formatCompactAmount(amount, l10n)}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: inflow ? colors.green : colors.ink,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              if (showFxCopy)
                Text(
                  '≈ $baseSym${formatCompactAmount(convertedAmount, l10n)}',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: colors.ink4,
                      ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
