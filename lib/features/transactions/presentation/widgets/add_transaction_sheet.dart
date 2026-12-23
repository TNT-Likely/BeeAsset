// 新增交易的 modal bottom sheet。从 AssetDetail "+" 唤起；assetId 由调用方传。
//
// 字段：类型 chip / 数量 / 单价 / 日期 / 备注。用系统数字键盘 —— 交易录入
// 频次低，不值得为它再搭一套自研 numpad（AddAsset 的大金额入口才用）。

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/enums/asset_category.dart';
import '../../../../core/enums/transaction_type.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/bee_color_tokens.dart';
import '../../../../widgets/widgets.dart';
import '../../providers/add_transaction_provider.dart';

/// 打开 sheet 的便捷函数。成功后返回 true；取消返 false。
/// [category] 决定 type chip 行显示哪些选项（W8-B 差异化）。
Future<bool?> showAddTransactionSheet(
  BuildContext context, {
  required int assetId,
  required AssetCategory category,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => AddTransactionSheet(assetId: assetId, category: category),
  );
}

class AddTransactionSheet extends ConsumerStatefulWidget {
  final int assetId;
  final AssetCategory category;
  const AddTransactionSheet({
    super.key,
    required this.assetId,
    required this.category,
  });

  @override
  ConsumerState<AddTransactionSheet> createState() =>
      _AddTransactionSheetState();
}

class _AddTransactionSheetState extends ConsumerState<AddTransactionSheet> {
  late final TextEditingController _qty;
  late final TextEditingController _price;
  late final TextEditingController _amount;
  late final TextEditingController _notes;

  @override
  void initState() {
    super.initState();
    final s = ref.read(addTxProvider(widget.assetId));
    _qty = TextEditingController(text: s.quantityRaw);
    _price = TextEditingController(text: s.priceRaw);
    _amount = TextEditingController(text: s.amountRaw);
    _notes = TextEditingController(text: s.notes);
    // 按 category 设默认 type（cash/other → deposit；其他 → buy）
    // 仅在用户还没动过 type（仍是默认 buy）时才覆盖，避免抢用户选择
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final notifier = ref.read(addTxProvider(widget.assetId).notifier);
      // cash/other 走单 amount 字段；其他类用 qty + price
      notifier.setSingleMode(isSingleAmountCategory(widget.category));
      final defaultType = defaultTxTypeFor(widget.category);
      final supported = txTypesForCategory(widget.category);
      final cur = ref.read(addTxProvider(widget.assetId)).type;
      if (!supported.contains(cur)) {
        notifier.setType(defaultType);
      }
    });
  }

  @override
  void dispose() {
    _qty.dispose();
    _price.dispose();
    _amount.dispose();
    _notes.dispose();
    super.dispose();
  }

  String? _errLabel(AddTxError? e, AppLocalizations l10n) {
    return switch (e) {
      null => null,
      AddTxError.quantityInvalid => l10n.addTxErrorQuantity,
      AddTxError.priceInvalid => l10n.addTxErrorPrice,
      AddTxError.amountInvalid => l10n.addTxErrorAmount,
      AddTxError.dateInFuture => l10n.addTxErrorFutureDate,
      AddTxError.unknown => l10n.addTxErrorUnknown,
    };
  }

  Future<void> _pickDate() async {
    final notifier = ref.read(addTxProvider(widget.assetId).notifier);
    final current = ref.read(addTxProvider(widget.assetId)).date;
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) notifier.setDate(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;
    final state = ref.watch(addTxProvider(widget.assetId));
    final notifier = ref.read(addTxProvider(widget.assetId).notifier);
    final err = _errLabel(state.error, l10n);

    return DraggableScrollableSheet(
      initialChildSize: 0.82,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      expand: false,
      builder: (_, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: colors.bg,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(BeeRadius.r3),
            ),
          ),
          child: Column(
            children: [
              // Grab handle
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(top: BeeSpacing.sm),
                decoration: BoxDecoration(
                  color: colors.ink4,
                  borderRadius: BorderRadius.circular(BeeRadius.xs),
                ),
              ),
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  BeeSpacing.lg,
                  BeeSpacing.md,
                  BeeSpacing.lg,
                  BeeSpacing.sm,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.addTxTitle,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, color: colors.ink3),
                      onPressed: () => Navigator.of(context).pop(false),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(
                    BeeSpacing.lg,
                    0,
                    BeeSpacing.lg,
                    BeeSpacing.md,
                  ),
                  children: [
                    _TypeChipRow(
                      category: widget.category,
                      selected: state.type,
                      onSelect: notifier.setType,
                    ),
                    const SizedBox(height: BeeSpacing.lg),
                    // cash/other 类只展示金额单字段；其他类保留数量+单价
                    if (state.isSingleMode)
                      _FieldRow(
                        label: l10n.addTxAmountLabel,
                        controller: _amount,
                        onChanged: notifier.setAmount,
                        numeric: true,
                      )
                    else ...[
                      _FieldRow(
                        label: l10n.addTxQuantityLabel,
                        controller: _qty,
                        onChanged: notifier.setQuantity,
                        numeric: true,
                      ),
                      const SizedBox(height: BeeSpacing.md),
                      _FieldRow(
                        label: l10n.addTxPriceLabel,
                        controller: _price,
                        onChanged: notifier.setPrice,
                        numeric: true,
                      ),
                    ],
                    const SizedBox(height: BeeSpacing.md),
                    _DateRow(
                      label: l10n.addTxDateLabel,
                      date: state.date,
                      onTap: _pickDate,
                    ),
                    const SizedBox(height: BeeSpacing.md),
                    _FieldRow(
                      label: l10n.addTxNotesLabel,
                      controller: _notes,
                      onChanged: notifier.setNotes,
                      numeric: false,
                      maxLines: 2,
                    ),
                    if (err != null) ...[
                      const SizedBox(height: BeeSpacing.md),
                      Row(
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: BeeIconSize.sm,
                            color: colors.red,
                          ),
                          const SizedBox(width: BeeSpacing.sm),
                          Expanded(
                            child: Text(
                              err,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: colors.red),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              // Bottom action
              Container(
                decoration: BoxDecoration(
                  color: colors.surface,
                  border: Border(top: BorderSide(color: colors.hairline)),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.all(BeeSpacing.lg),
                    child: BeeButton(
                      label: state.submitting
                          ? l10n.addAssetSubmitting
                          : l10n.addTxSubmit,
                      fullWidth: true,
                      onPressed: state.submitting
                          ? null
                          : () async {
                              final id = await notifier.submit();
                              if (!context.mounted) return;
                              if (id != null) {
                                BeeToast.success(
                                  context,
                                  l10n.addTxSubmitSuccess,
                                );
                                Navigator.of(context).pop(true);
                              }
                            },
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TypeChipRow extends StatelessWidget {
  final AssetCategory category;
  final TransactionType selected;
  final ValueChanged<TransactionType> onSelect;
  const _TypeChipRow({
    required this.category,
    required this.selected,
    required this.onSelect,
  });

  static String _label(
    AssetCategory cat,
    TransactionType t,
    AppLocalizations l10n,
  ) {
    // 按 (category, type) 组合给本地化 label。cash + dividend 复用为"利息"语义
    if (cat == AssetCategory.cash && t == TransactionType.dividend) {
      return l10n.txTypeInterest;
    }
    return switch (t) {
      TransactionType.buy => l10n.txTypeBuy,
      TransactionType.sell => l10n.txTypeSell,
      TransactionType.dividend => l10n.txTypeDividend,
      TransactionType.deposit => l10n.txTypeDeposit,
      TransactionType.withdraw => l10n.txTypeWithdraw,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;
    // 按 category 过滤，每条配语义色
    final filtered = txTypesForCategory(category);
    Color tintFor(TransactionType t) {
      return switch (t) {
        TransactionType.buy || TransactionType.deposit => colors.gain,
        TransactionType.sell || TransactionType.withdraw => colors.loss,
        TransactionType.dividend => colors.honey,
      };
    }

    final types = [
      for (final t in filtered) (t, _label(category, t, l10n), tintFor(t)),
    ];
    return Wrap(
      spacing: BeeSpacing.xs,
      runSpacing: BeeSpacing.xs,
      children: [
        for (final (t, label, tint) in types)
          GestureDetector(
            onTap: () => onSelect(t),
            child: AnimatedContainer(
              duration: BeeMotion.fast,
              padding: const EdgeInsets.symmetric(
                horizontal: BeeSpacing.md,
                vertical: BeeSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: selected == t
                    ? tint.withValues(alpha: 0.16)
                    : colors.surface2,
                borderRadius: BorderRadius.circular(BeeRadius.r5),
                border: Border.all(
                  color: selected == t ? tint : colors.border,
                ),
              ),
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: selected == t ? tint : colors.ink2,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
          ),
      ],
    );
  }
}

class _FieldRow extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final bool numeric;
  final int? maxLines;
  const _FieldRow({
    required this.label,
    required this.controller,
    required this.onChanged,
    required this.numeric,
    this.maxLines,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.beeColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: colors.ink3,
                letterSpacing: 0.4,
              ),
        ),
        const SizedBox(height: BeeSpacing.xs),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: BeeSpacing.md,
            vertical: BeeSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: colors.surface2,
            borderRadius: BorderRadius.circular(BeeRadius.r2),
            border: Border.all(color: colors.border),
          ),
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            keyboardType: numeric
                ? const TextInputType.numberWithOptions(decimal: true)
                : TextInputType.text,
            inputFormatters: numeric
                ? [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))]
                : null,
            maxLines: maxLines ?? 1,
            decoration: const InputDecoration(
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.zero,
            ),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colors.ink,
                ),
          ),
        ),
      ],
    );
  }
}

class _DateRow extends StatelessWidget {
  final String label;
  final DateTime date;
  final VoidCallback onTap;
  const _DateRow({
    required this.label,
    required this.date,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.beeColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: colors.ink3,
                letterSpacing: 0.4,
              ),
        ),
        const SizedBox(height: BeeSpacing.xs),
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: BeeSpacing.md,
              vertical: BeeSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: colors.surface2,
              borderRadius: BorderRadius.circular(BeeRadius.r2),
              border: Border.all(color: colors.border),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  size: BeeIconSize.sm,
                  color: colors.ink3,
                ),
                const SizedBox(width: BeeSpacing.sm),
                Text(
                  DateFormat('yyyy-MM-dd').format(date),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colors.ink,
                      ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
