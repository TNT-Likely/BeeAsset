// AddAsset 第 3 步：确认。
//
// 设计稿：screens-more.jsx step=='confirm' 分支
//   - 顶部 AssetGlyph（size 60）+ symbol 20pt bold + "name · cat" 12pt ink3
//   - 汇总卡：订单类型 / 金额 / 数量 / 现价 / 手续费 / 结算账户 等
//   - 类目专属 info banner（accent 14% 底色）
//   - 底部 [修改 1:2 确认]
//
// 我们的字段和设计稿略有差异 —— 设计稿按交易场景（有手续费 / 结算账户），
// 我们按"追踪已持仓"场景，所以只展示：类别 / 数量 / 成本价 / 总成本 / 计价。

import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/enums/asset_category.dart';
import '../../../../core/enums/transaction_type.dart';
import '../../../../core/utils/asset_category_label.dart';
import '../../../../core/utils/currency_picker.dart';
import '../../../../core/utils/number_format.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/bee_color_tokens.dart';
import '../../../../widgets/widgets.dart';
import '../../data/category_catalog.dart';
import '../../providers/add_asset_provider.dart';
import '_category_accent.dart';

class ConfirmScreen extends ConsumerWidget {
  final VoidCallback onSubmitted;
  const ConfirmScreen({super.key, required this.onSubmitted});

  String _disclaimer(AssetCategory c, AppLocalizations l10n) {
    return switch (c) {
      AssetCategory.stock => l10n.addAssetDisclaimerStock,
      AssetCategory.etf => l10n.addAssetDisclaimerEtf,
      AssetCategory.crypto => l10n.addAssetDisclaimerCrypto,
      AssetCategory.fund => l10n.addAssetDisclaimerFund,
      AssetCategory.commodity => l10n.addAssetDisclaimerCommodity,
      AssetCategory.cash => l10n.addAssetDisclaimerCash,
      AssetCategory.other => l10n.addAssetDisclaimerOther,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;
    final state = ref.watch(addAssetProvider);
    final notifier = ref.read(addAssetProvider.notifier);
    final category = state.category;
    if (category == null) return const SizedBox.shrink();
    final accent = categoryAccent(category, colors);

    final singleMode = isSingleAmountCategory(category);
    // 两种模式都走 derivedQtyCost；单金额模式下 qty=1、cost=amount，UI 隐藏 qty 行。
    final derived = state.derivedQtyCost();
    final qty = derived.qty ?? Decimal.zero;
    final cost = derived.cost ?? Decimal.zero;
    final total = qty * cost;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              BeeSpacing.lg,
              BeeSpacing.md,
              BeeSpacing.lg,
              BeeSpacing.md,
            ),
            children: [
              // 顶部资产 hero ——
              //   "其他"类目可点编辑 displayName(同时改 symbol);
              //   股票/基金/加密 等市场资产名字由 quote 源决定,read-only。
              Builder(
                builder: (context) {
                  final canEditName = category == AssetCategory.other;
                  final hero = Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: BeeSpacing.sm,
                    ),
                    child: Column(
                      children: [
                        AssetGlyph(
                          symbol: state.symbol.isEmpty ? '?' : state.symbol,
                          tint: accent,
                          size: BeeIconSize.hero,
                        ),
                        const SizedBox(height: BeeSpacing.md),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: Text(
                                state.displayName.isEmpty
                                    ? (state.symbol.isEmpty
                                        ? '—'
                                        : state.symbol)
                                    : state.displayName,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(
                                      color: colors.ink,
                                      fontWeight: FontWeight.w700,
                                    ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (canEditName) ...[
                              const SizedBox(width: 6),
                              Icon(
                                Icons.edit_outlined,
                                size: 16,
                                color: colors.ink4,
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: BeeSpacing.xxs),
                        Text(
                          category == AssetCategory.other
                              ? assetCategoryLabel(category, l10n)
                              : '${state.symbol.isEmpty ? "—" : state.symbol} · '
                                  '${assetCategoryLabel(category, l10n)}',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: colors.ink3),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                  if (!canEditName) return hero;
                  return InkWell(
                    borderRadius: BorderRadius.circular(BeeRadius.r2),
                    onTap: () =>
                        _editDisplayName(context, ref, state, l10n),
                    child: hero,
                  );
                },
              ),

              const SizedBox(height: BeeSpacing.xl),

              // 汇总卡。单金额模式（cash/other）只显示 金额 + 币种；
              // 数量+成本模式另外展示 数量 / 成本价 / 总成本。
              BeeCard(
                child: Column(
                  children: [
                    _Row(
                      label: l10n.addAssetConfirmRowCategory,
                      value: assetCategoryLabel(category, l10n),
                    ),
                    if (!singleMode) ...[
                      _Divider(colors: colors),
                      _Row(
                        label: l10n.addAssetConfirmRowQuantity,
                        value: qty.toString(),
                      ),
                      _Divider(colors: colors),
                      _Row(
                        label: l10n.addAssetConfirmRowCostPrice,
                        value:
                            '${state.currency} ${cost.toStringAsFixed(cost.scale.clamp(0, 4))}',
                      ),
                    ],
                    _Divider(colors: colors),
                    _Row(
                      label: l10n.addAssetConfirmRowTotalCost,
                      value:
                          '${state.currency} ${formatCompactAmount(total.toDouble(), l10n)}',
                      valueColor: accent,
                      valueWeight: FontWeight.w700,
                    ),
                    _Divider(colors: colors),
                    // 货币行:仅"其他"类目可改 —— 股票/基金/加密 等的货币
                    // 由 quote 来源决定(NVDA 永远 USD,0700.HK 永远 HKD),
                    // 用户改了无意义而且会让 FX 折算错。
                    if (category == AssetCategory.other)
                      InkWell(
                        onTap: () => _pickCurrency(
                          context,
                          ref,
                          state.currency,
                        ),
                        child: _Row(
                          label: l10n.addAssetConfirmRowCurrency,
                          value: state.currency,
                          trailingChevron: true,
                        ),
                      )
                    else
                      _Row(
                        label: l10n.addAssetConfirmRowCurrency,
                        value: state.currency,
                      ),
                    _Divider(colors: colors),
                    InkWell(
                      onTap: () async {
                        final now = DateTime.now();
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: state.purchasedAt,
                          // 允许回拨 10 年内补录历史持仓
                          firstDate: DateTime(now.year - 10),
                          lastDate: now,
                        );
                        if (picked != null) {
                          notifier.setPurchasedAt(picked);
                        }
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _Row(
                            label: l10n.addAssetPurchaseDate,
                            value: _formatPurchaseDate(state.purchasedAt, l10n),
                            trailingChevron: true,
                          ),
                          // 起始日期 helper：解释这个日期会被怎么用
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: BeeSpacing.xs,
                            ),
                            child: Text(
                              singleMode
                                  ? l10n.addAssetStartDateHintSingle
                                  : l10n.addAssetStartDateHintHolding,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: colors.ink4,
                                    fontSize: 11,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: BeeSpacing.md),

              // TX preview —— 让用户清楚提交后系统自动建什么交易
              _TxPreviewCard(
                accent: accent,
                singleMode: singleMode,
                category: category,
                symbol: state.symbol,
                qty: qty,
                cost: cost,
                total: total,
                currency: state.currency,
              ),

              const SizedBox(height: BeeSpacing.md),

              // Info banner
              Container(
                padding: const EdgeInsets.all(BeeSpacing.md),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(BeeRadius.r2),
                  border: Border.all(color: accent.withValues(alpha: 0.3)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: BeeIconSize.sm,
                      color: accent,
                    ),
                    const SizedBox(width: BeeSpacing.sm),
                    Expanded(
                      child: Text(
                        _disclaimer(category, l10n),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: colors.ink2,
                              height: 1.5,
                            ),
                      ),
                    ),
                  ],
                ),
              ),

              if (state.error != null) ...[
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
                        _errorLabel(state.error!, l10n),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: colors.red,
                            ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),

        // 底部操作栏：修改 1:2 确认
        Container(
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border(top: BorderSide(color: colors.hairline)),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                BeeSpacing.lg,
                BeeSpacing.md,
                BeeSpacing.lg,
                BeeSpacing.md,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: BeeButton(
                      label: l10n.addAssetConfirmModify,
                      variant: BeeButtonVariant.secondary,
                      onPressed:
                          state.submitting ? null : () => notifier.back(),
                    ),
                  ),
                  const SizedBox(width: BeeSpacing.sm),
                  Expanded(
                    flex: 2,
                    child: BeeButton(
                      label: state.submitting
                          ? l10n.addAssetSubmitting
                          : l10n.addAssetConfirmAction,
                      // 提交失败（重复 / 未知错误）时 error 已回写 state，
                      // 由上方的 inline 错误条展示；这里只在成功时回调。
                      onPressed: state.submitting
                          ? null
                          : () async {
                              final id = await notifier.submit();
                              if (id != null) onSubmitted();
                            },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  String _errorLabel(AddAssetError e, AppLocalizations l10n) {
    return switch (e) {
      AddAssetError.symbolEmpty => l10n.addAssetErrorSymbolEmpty,
      AddAssetError.displayNameEmpty => l10n.addAssetErrorNameEmpty,
      AddAssetError.amountInvalid => l10n.addAssetErrorAmount,
      AddAssetError.quantityInvalid => l10n.addAssetErrorQuantityInvalid,
      AddAssetError.costInvalid => l10n.addAssetErrorCostInvalid,
      AddAssetError.duplicate => l10n.addAssetErrorDuplicate,
      AddAssetError.unknown => l10n.addAssetErrorUnknown,
    };
  }

  Future<void> _editDisplayName(
    BuildContext context,
    WidgetRef ref,
    AddAssetState state,
    AppLocalizations l10n,
  ) async {
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => _NameEditDialog(
        initial:
            state.displayName.isEmpty ? state.symbol : state.displayName,
        title: l10n.addAssetEditNameTitle,
        hint: state.category == AssetCategory.other
            ? l10n.addAssetOtherNameHint
            : l10n.addAssetEditNameHint,
      ),
    );
    if (result != null && result.isNotEmpty) {
      ref.read(addAssetProvider.notifier).setDisplayName(result);
    }
  }

  Future<void> _pickCurrency(
    BuildContext context,
    WidgetRef ref,
    String current,
  ) async {
    final chosen = await pickCurrency(context, current: current);
    if (chosen != null) {
      ref.read(addAssetProvider.notifier).setCurrency(chosen);
    }
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final FontWeight? valueWeight;
  final bool trailingChevron;
  const _Row({
    required this.label,
    required this.value,
    this.valueColor,
    this.valueWeight,
    this.trailingChevron = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.beeColors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: BeeSpacing.sm),
      child: Row(
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.ink3,
                ),
          ),
          const Spacer(),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: valueColor ?? colors.ink,
                  fontWeight: valueWeight ?? FontWeight.w600,
                ),
          ),
          if (trailingChevron) ...[
            const SizedBox(width: 4),
            Icon(Icons.chevron_right, size: 16, color: colors.ink4),
          ],
        ],
      ),
    );
  }
}

/// 把 DateTime 转 "YYYY-MM-DD" 或当天显示"今天 / Today"。
String _formatPurchaseDate(DateTime dt, AppLocalizations l10n) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final picked = DateTime(dt.year, dt.month, dt.day);
  if (picked == today) return l10n.addAssetPurchaseDateToday;
  return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
}

class _Divider extends StatelessWidget {
  final BeeColors colors;
  const _Divider({required this.colors});

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: BeeStroke.hairline,
      color: colors.hairline,
    );
  }
}

/// "将自动记录..." 预告卡片。提交后系统会建一笔什么样的交易，提前告诉用户。
/// - holding：买入 N×@¥X = ¥Y
/// - single（cash/other）：初始持仓 ¥Y
class _TxPreviewCard extends StatelessWidget {
  const _TxPreviewCard({
    required this.accent,
    required this.singleMode,
    required this.category,
    required this.symbol,
    required this.qty,
    required this.cost,
    required this.total,
    required this.currency,
  });

  final Color accent;
  final bool singleMode;
  final AssetCategory category;
  final String symbol;
  final Decimal qty;
  final Decimal cost;
  final Decimal total;
  final String currency;

  String _unitFor(AssetCategory c, String symbol, AppLocalizations l10n) {
    return switch (c) {
      AssetCategory.stock => l10n.addAssetUnitShare.trim(),
      AssetCategory.etf => l10n.addAssetUnitPiece.trim(),
      AssetCategory.fund => l10n.addAssetUnitPiece.trim(),
      AssetCategory.crypto => l10n.addAssetUnitCoin.trim(),
      AssetCategory.commodity => commodityUnit(symbol, l10n).trim(),
      _ => '',
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;
    final totalStr = formatCompactAmount(total.toDouble(), l10n);
    final text = singleMode
        ? l10n.addAssetTxPreviewSingle(currency, totalStr)
        : l10n.addAssetTxPreviewHolding(
            qty.toString(),
            _unitFor(category, symbol, l10n),
            currency,
            cost.toStringAsFixed(cost.scale.clamp(0, 4)),
            totalStr,
          );
    return Container(
      padding: const EdgeInsets.all(BeeSpacing.md),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(BeeRadius.r2),
        border: Border.all(color: accent.withValues(alpha: 0.22)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.task_alt, size: BeeIconSize.sm, color: accent),
          const SizedBox(width: BeeSpacing.sm),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.ink2,
                    height: 1.5,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 名字编辑 dialog —— controller 跟 State 同生命周期,dispose 不会和关闭
/// 动画 race(之前直接在 _editDisplayName 里 `await showDialog` 后立刻
/// dispose,触发 'ChangeNotifier used after dispose' 报错)。
class _NameEditDialog extends StatefulWidget {
  final String initial;
  final String title;
  final String hint;
  const _NameEditDialog({
    required this.initial,
    required this.title,
    required this.hint,
  });

  @override
  State<_NameEditDialog> createState() => _NameEditDialogState();
}

class _NameEditDialogState extends State<_NameEditDialog> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.initial);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _submit() => Navigator.of(context).pop(_ctrl.text.trim());

  @override
  Widget build(BuildContext context) {
    final colors = context.beeColors;
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      backgroundColor: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(BeeRadius.r3),
      ),
      title: Text(widget.title),
      content: TextField(
        controller: _ctrl,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(
          hintText: widget.hint,
          border: const OutlineInputBorder(),
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            l10n.commonCancel,
            style: TextStyle(color: colors.ink3),
          ),
        ),
        TextButton(
          onPressed: _submit,
          child: Text(
            l10n.commonOk,
            style: TextStyle(
              color: colors.honey,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
