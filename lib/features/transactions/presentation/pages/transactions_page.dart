// 交易流水主页 —— 本月净流入 summary + 类型筛选 chips + 按日期分组列表。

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
import '../../../../theme/theme_providers.dart';
import '../../../../widgets/widgets.dart';
import '../../providers/transactions_providers.dart';
import '../widgets/add_transaction_sheet.dart';
import '../widgets/pick_asset_sheet.dart';
import '../widgets/transaction_row.dart';

class TransactionsPage extends ConsumerWidget {
  const TransactionsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final groupsAsync = ref.watch(groupedTransactionsProvider);
    final netAsync = ref.watch(monthlyNetFlowProvider);

    return BeeScaffold(
      appBar: AppBar(
        titleSpacing: BeeSpacing.lg,
        // 流水现在是 bottombar tab，无需 back leading
        automaticallyImplyLeading: false,
        title: Text(
          l10n.screenTransactions,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        actions: [
          // FAB 之前会被 AppShell 自定义 bottombar 遮住,改成 AppBar 右上 +
          // 按钮(跟资产详情页风格一致)。
          IconButton(
            icon: Icon(
              Icons.add,
              size: BeeIconSize.lg,
              color: context.beeColors.ink2,
            ),
            tooltip: l10n.addTxTitle,
            onPressed: () async {
              final picked = await showPickAssetSheet(context);
              if (picked != null && context.mounted) {
                await showAddTransactionSheet(
                  context,
                  assetId: picked.id,
                  category: picked.category,
                );
              }
            },
          ),
          const SizedBox(width: BeeSpacing.xs),
        ],
      ),
      body: Column(
        children: [
          // 本月净流入 summary
          Padding(
            padding: const EdgeInsets.fromLTRB(
              BeeSpacing.lg,
              BeeSpacing.md,
              BeeSpacing.lg,
              BeeSpacing.sm,
            ),
            child: _NetFlowCard(netAsync: netAsync, l10n: l10n),
          ),
          // 类型筛选 chips
          _TypeFilterRow(),
          const SizedBox(height: BeeSpacing.sm),
          // 列表
          Expanded(
            child: groupsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => BeeEmptyState(
                icon: Icons.error_outline,
                title: l10n.commonErrorTitle,
                subtitle: l10n.commonErrorSubtitle,
              ),
              data: (groups) {
                if (groups.isEmpty) {
                  return BeeEmptyState(
                    icon: Icons.swap_horiz_outlined,
                    title: l10n.transactionsEmptyTitle,
                    subtitle: l10n.transactionsEmptySubtitle,
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.only(bottom: BeeSpacing.xl),
                  itemCount: groups.length,
                  itemBuilder: (ctx, i) {
                    final g = groups[i];
                    return _GroupSection(group: g);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _NetFlowCard extends ConsumerWidget {
  final AsyncValue<Decimal> netAsync;
  final AppLocalizations l10n;
  const _NetFlowCard({required this.netAsync, required this.l10n});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.beeColors;
    final net = netAsync.valueOrNull ?? Decimal.zero;
    final up = net >= Decimal.zero;
    final tint = up ? colors.gain : colors.loss;
    final label =
        up ? l10n.transactionsMonthlyNet : l10n.transactionsMonthlyOut;
    final baseSym = currencySymbol(ref.watch(baseCurrencyProvider));

    return BeeCard(
      child: Row(
        children: [
          Container(
            width: BeeIconSize.glyph,
            height: BeeIconSize.glyph,
            decoration: BoxDecoration(
              color: tint.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(BeeRadius.r2),
            ),
            child: Icon(
              up ? Icons.trending_up : Icons.trending_down,
              color: tint,
              size: BeeIconSize.md,
            ),
          ),
          const SizedBox(width: BeeSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: colors.ink3,
                        letterSpacing: 0.4,
                      ),
                ),
                const SizedBox(height: BeeSpacing.xxs),
                Text(
                  '${up ? '+' : '-'}$baseSym${formatCompactAmount(net.abs().toDouble(), l10n)}',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: tint,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TypeFilterRow extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;
    final selected = ref.watch(transactionTypeFilterProvider);

    final entries = <(TransactionType?, String)>[
      (null, l10n.txTypeAll),
      (TransactionType.buy, l10n.txTypeBuy),
      (TransactionType.sell, l10n.txTypeSell),
      (TransactionType.dividend, l10n.txTypeDividend),
      (TransactionType.deposit, l10n.txTypeDeposit),
      (TransactionType.withdraw, l10n.txTypeWithdraw),
    ];
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: BeeSpacing.lg),
        itemCount: entries.length,
        separatorBuilder: (_, __) => const SizedBox(width: BeeSpacing.sm),
        itemBuilder: (_, i) {
          final (t, label) = entries[i];
          final active = selected == t;
          return GestureDetector(
            onTap: () =>
                ref.read(transactionTypeFilterProvider.notifier).state = t,
            child: AnimatedContainer(
              duration: BeeMotion.fast,
              padding: const EdgeInsets.symmetric(
                horizontal: BeeSpacing.md,
                vertical: BeeSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: active ? colors.honey : colors.surface2,
                borderRadius: BorderRadius.circular(BeeRadius.r5),
                border: Border.all(
                  color: active ? colors.honey : colors.border,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: active ? colors.honeyInk : colors.ink2,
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

class _GroupSection extends ConsumerWidget {
  final TransactionGroup group;
  const _GroupSection({required this.group});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.beeColors;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final dateLabel = DateFormat.yMMMMd(locale).format(group.date);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: BeeSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(
              top: BeeSpacing.md,
              bottom: BeeSpacing.sm,
              left: BeeSpacing.xs,
            ),
            child: Text(
              dateLabel,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: colors.ink3,
                    letterSpacing: 0.4,
                  ),
            ),
          ),
          BeeCard(
            padding: EdgeInsets.zero,
            child: _AssetAwareList(items: group.items),
          ),
        ],
      ),
    );
  }
}

/// 渲染同一天的多条交易，中间加 divider；资产名通过 assetId 反查。
class _AssetAwareList extends ConsumerWidget {
  final List<Transaction> items;
  const _AssetAwareList({required this.items});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.beeColors;
    return Column(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          _AssetRow(tx: items[i]),
          if (i < items.length - 1)
            Divider(
              height: BeeStroke.hairline,
              color: colors.hairline,
              indent: BeeSpacing.lg,
              endIndent: BeeSpacing.lg,
            ),
        ],
      ],
    );
  }
}

class _AssetRow extends ConsumerWidget {
  final Transaction tx;
  const _AssetRow({required this.tx});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;
    // 包 Dismissible 支持 swipe-to-delete（向左滑）；删除前弹确认对话框
    return Dismissible(
      key: ValueKey('tx-${tx.id}'),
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
      child: FutureBuilder<Asset?>(
        future: ref.read(assetRepositoryProvider).findById(tx.assetId),
        builder: (ctx, snap) {
          final assetName =
              snap.data?.displayName ?? l10n.transactionsAssetUnknown;
          final assetSymbol = snap.data?.symbol ?? '?';
          final assetCurrency = snap.data?.currency ?? 'CNY';
          return TransactionRow(
            tx: tx,
            assetName: assetName,
            assetSymbol: assetSymbol,
            assetCurrency: assetCurrency,
          );
        },
      ),
    );
  }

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
}
