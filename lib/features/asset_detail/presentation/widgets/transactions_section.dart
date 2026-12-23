// Asset Detail 的流水 section：list + type 颜色 + 日期 + 金额 + swipe 删除。
// W4-5b：切 Drift `Transaction` 行；金额字段用 Decimal 字符串 parse。
// W8 polish：金额按 asset 原币显示（详情页 PriceHero 已经有双币显示，这里只
// 用原币就好，不再重复 ≈ 主货币 副行）。
// W8 polish-2：每行包 Dismissible 支持向左滑删除（与流水主页一致）。

import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/enums/transaction_type.dart';
import '../../../../core/utils/currency_symbol.dart';
import '../../../../core/utils/number_format.dart';
import '../../../../data/cleanup/data_cleanup_service.dart';
import '../../../../data/database.dart';
import '../../../../data/providers.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/bee_color_tokens.dart';
import '../../../../widgets/widgets.dart';

class TransactionsSection extends StatelessWidget {
  final List<Transaction> transactions;
  final String currency;
  const TransactionsSection({
    super.key,
    required this.transactions,
    required this.currency,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;

    if (transactions.isEmpty) {
      return BeeCard(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: BeeSpacing.lg),
          child: Center(
            child: Text(
              l10n.detailNoTransactions,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: colors.ink3),
            ),
          ),
        ),
      );
    }

    return BeeCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < transactions.length; i++) ...[
            _TxRow(tx: transactions[i], currency: currency),
            if (i < transactions.length - 1)
              Divider(
                height: BeeStroke.hairline,
                color: colors.hairline,
                indent: BeeSpacing.lg,
                endIndent: BeeSpacing.lg,
              ),
          ],
        ],
      ),
    );
  }
}

class _TxRow extends ConsumerWidget {
  final Transaction tx;
  final String currency;
  const _TxRow({required this.tx, required this.currency});

  Future<bool> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) async {
    final colors = context.beeColors;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.commonDelete),
        content: Text(l10n.transactionDeleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              l10n.commonDelete,
              style: TextStyle(color: colors.red),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return false;
    try {
      await ref.read(transactionRepositoryProvider).delete(tx.id);
      await ref.read(dataCleanupServiceProvider).afterTransactionDeleted();
      if (context.mounted) {
        BeeToast.success(context, l10n.transactionDeleteSuccess);
      }
      return true;
    } catch (_) {
      if (context.mounted) {
        BeeToast.error(context, l10n.transactionDeleteFailed);
      }
      return false;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;
    final sym = currencySymbol(currency);

    final (label, color) = switch (tx.type) {
      TransactionType.buy => (l10n.txTypeBuy, colors.gain),
      TransactionType.sell => (l10n.txTypeSell, colors.loss),
      TransactionType.dividend => (l10n.txTypeDividend, colors.honey),
      TransactionType.deposit => (l10n.txTypeBuy, colors.gain),
      TransactionType.withdraw => (l10n.txTypeSell, colors.loss),
    };

    // sell / dividend / withdraw 视为"流入现金"显示 '+'
    final inflow = tx.type == TransactionType.sell ||
        tx.type == TransactionType.dividend ||
        tx.type == TransactionType.withdraw;
    final prefix = inflow ? '+' : '-';

    final qty = Decimal.tryParse(tx.quantity)?.toDouble() ?? 0;
    final price = Decimal.tryParse(tx.price)?.toDouble() ?? 0;
    final amount = Decimal.tryParse(tx.amount)?.toDouble() ?? 0;

    return Dismissible(
      key: ValueKey('detail-tx-${tx.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        color: colors.red.withValues(alpha: 0.16),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: BeeSpacing.lg),
        child: Icon(
          Icons.delete_outline,
          color: colors.red,
          size: BeeIconSize.md,
        ),
      ),
      confirmDismiss: (_) => _confirmDelete(context, ref, l10n),
      child: Padding(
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
                color: color,
                borderRadius: BorderRadius.circular(BeeRadius.xs),
              ),
            ),
            const SizedBox(width: BeeSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$label · ${_fmtQty(qty)}',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                  const SizedBox(height: BeeSpacing.xxs),
                  Text(
                    '${DateFormat('yyyy-MM-dd').format(tx.date)} · '
                    '$sym${price.toStringAsFixed(2)}',
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: colors.ink3),
                  ),
                ],
              ),
            ),
            Text(
              '$prefix$sym${formatCompactAmount(amount, l10n)}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    // 现金流入按 gain 色（涨色），流出按 ink 中性色
                    color: inflow ? colors.gain : colors.ink,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

String _fmtQty(double v) {
  if (v == v.truncateToDouble()) return v.toStringAsFixed(0);
  return v.toStringAsFixed(4);
}
