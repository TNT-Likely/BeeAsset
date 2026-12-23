// AddAsset 填金额/数量+成本页。像素级对齐设计稿：
//   设计稿 screens-more.jsx · step='amount'（可交互还原稿见仓库根目录 design/）
//
// 两种模式（按 isSingleAmountCategory 分流）：
//
//   单金额模式（cash / other）——"我总共持有多少钱"
//     金额 · CNY                              ← fontSize 12, ink3
//     ¥100,000 |                              ← ¥ 28pt / 100,000 64pt / 光标 2x56 pulsing
//     [1k] [10k] [50k] [100k]                 ← 快捷金额 chip
//
//   数量+成本模式（stock/etf/crypto/fund/commodity）
//     [glyph36] NVDA     现价  ¥400.00        ← asset header strip (accent 10% bg)
//               NVIDIA
//
//     ┌────────┬────────┐
//     │ 数量   │ 成本价  │  ← label 10.5pt uppercase, value 24pt w700
//     │ 10股  │ ¥400.00│
//     │        │ ＝现价  │  ← hint 10.5pt ink4
//     └────────┴────────┘
//     [⊙ 按现价填充] [10股][100股][1000股]    ← 7/12 padding, pill
//
//     ┌──────────────────────────────┐
//     │ 买入总额               ¥4,000 │  ← 填齐时 accent 14% 底
//     │ 10 × ¥400                    │  ← 未填时 surface2 + "输入数量与成本价"
//     └──────────────────────────────┘
//
// 底部 BeeNumpad + 继续按钮；未填齐时按钮灰色 disabled。

import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/enums/asset_category.dart';
import '../../../../core/enums/transaction_type.dart';
import '../../../../core/utils/number_format.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/bee_color_tokens.dart';
import '../../../../widgets/widgets.dart';
import '../../data/category_catalog.dart';
import '../../providers/add_asset_provider.dart';
import '_category_accent.dart';

enum _ActiveField { amount, quantity, cost }

/// 快捷金额预设（单金额模式）。cash 用户习惯整百整千。
const _quickAmountPresets = [1000, 10000, 50000, 100000];

/// 快捷数量预设（数量模式）。
const _quickQtyPresets = [10, 100, 1000];

class AmountScreen extends ConsumerStatefulWidget {
  const AmountScreen({super.key});

  @override
  ConsumerState<AmountScreen> createState() => _AmountScreenState();
}

class _AmountScreenState extends ConsumerState<AmountScreen> {
  _ActiveField? _active;

  _ActiveField _initialActiveFor(AssetCategory? c) {
    if (c == null) return _ActiveField.amount;
    return isSingleAmountCategory(c)
        ? _ActiveField.amount
        : _ActiveField.quantity;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;
    final state = ref.watch(addAssetProvider);
    final notifier = ref.read(addAssetProvider.notifier);
    final category = state.category;
    if (category == null) return const SizedBox.shrink();
    final accent = categoryAccent(category, colors);
    final singleMode = isSingleAmountCategory(category);

    final active = _active ?? _initialActiveFor(category);
    final activeValue = switch (active) {
      _ActiveField.amount => state.amountRaw,
      _ActiveField.quantity => state.quantityRaw,
      _ActiveField.cost => state.costRaw,
    };

    final derived = state.derivedQtyCost();
    final canProceed = derived.qty != null && derived.cost != null;

    return Column(
      children: [
        // 顶部副标题：用户进屏第一眼就知道在录什么。按 single/holding 分文案。
        Padding(
          padding: const EdgeInsets.fromLTRB(
            BeeSpacing.lg,
            BeeSpacing.sm,
            BeeSpacing.lg,
            0,
          ),
          child: Text(
            singleMode
                ? l10n.addAssetAmountSubtitleSingle
                : l10n.addAssetAmountSubtitleHolding,
            style: TextStyle(fontSize: 12, color: colors.ink3),
          ),
        ),
        Expanded(
          // LayoutBuilder + minHeight: 让单金额模式能正常 center 对齐（Column
          // 的 mainAxisAlignment:center 需要 bounded height）；同时当 keyboard
          // 从上一屏 search 过来未及时 dismiss、可用高度短暂极小时，内层
          // SingleChildScrollView 兜底，不会炸 RenderFlex overflow。
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  singleMode ? 24 : 18,
                  4,
                  singleMode ? 24 : 18,
                  8,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - 12, // 减去 padding
                  ),
                  child: singleMode
                      ? _SingleAmountBlock(
                          amountRaw: state.amountRaw,
                          currency: state.currency,
                          accent: accent,
                          onQuickTap: (v) {
                            notifier.setAmount(v.toString());
                            setState(() => _active = _ActiveField.amount);
                          },
                        )
                      : _QtyCostBlock(
                          state: state,
                          category: category,
                          active: active,
                          accent: accent,
                          onTap: (f) => setState(() => _active = f),
                          onQuickQty: (v) {
                            notifier.setQuantity(v.toString());
                            setState(
                              () => _active = _ActiveField.quantity,
                            );
                          },
                          onFillAtMarket: () {
                            final p = state.currentPrice;
                            if (p == null) return;
                            notifier.setCost(p.toString());
                            setState(() => _active = _ActiveField.cost);
                          },
                        ),
                ),
              );
            },
          ),
        ),
        if (state.error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: BeeSpacing.sm),
            child: Text(
              _errorLabel(state.error!, l10n),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.red,
                  ),
              textAlign: TextAlign.center,
            ),
          ),

        // 底部：numpad + 继续
        Container(
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border(top: BorderSide(color: colors.hairline)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: BeeSpacing.xs),
                  child: BeeNumpad(
                    value: activeValue,
                    onChanged: (v) {
                      switch (active) {
                        case _ActiveField.amount:
                          notifier.setAmount(v);
                        case _ActiveField.quantity:
                          notifier.setQuantity(v);
                        case _ActiveField.cost:
                          notifier.setCost(v);
                      }
                    },
                    // 单金额（cash/other）2 位足够（法币最多 2 位）
                    // 数量字段 6 位（crypto 也覆盖）
                    // 成本价 4 位（与"现价填充"的 Decimal.toString() 行为对齐）
                    maxDecimals: switch (active) {
                      _ActiveField.amount => 2,
                      _ActiveField.quantity => 6,
                      _ActiveField.cost => 4,
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    BeeSpacing.lg,
                    BeeSpacing.xs,
                    BeeSpacing.lg,
                    BeeSpacing.sm,
                  ),
                  child: BeeButton(
                    label: l10n.addAssetContinue,
                    fullWidth: true,
                    onPressed: canProceed ? notifier.goToConfirm : null,
                  ),
                ),
              ],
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
}

// ─── 单金额模式 ──────────────────────────────────────────────

class _SingleAmountBlock extends StatelessWidget {
  final String amountRaw;
  final String currency;
  final Color accent;
  final ValueChanged<int> onQuickTap;
  const _SingleAmountBlock({
    required this.amountRaw,
    required this.currency,
    required this.accent,
    required this.onQuickTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;
    final sym = _currencySymbol(currency);
    final shown = amountRaw.isEmpty ? '0' : amountRaw;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          l10n.addAssetAmountLabel(currency),
          style: TextStyle(
            fontSize: 12,
            color: colors.ink3,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              sym,
              style: TextStyle(
                fontSize: 28,
                color: accent,
                height: 1,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 4),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  shown,
                  style: TextStyle(
                    fontSize: 64,
                    color: colors.ink,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -2,
                    height: 1,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 4),
            _BlinkingCursor(accent: accent),
          ],
        ),
        const SizedBox(height: 24),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final q in _quickAmountPresets)
              _QuickChip(
                label: '$sym${formatCompactAmount(q.toDouble(), l10n)}',
                onTap: () => onQuickTap(q),
              ),
          ],
        ),
      ],
    );
  }
}

/// 大号金额右边的脉冲光标（2x56 竖线 fadeIn/fadeOut）。
class _BlinkingCursor extends StatefulWidget {
  final Color accent;
  const _BlinkingCursor({required this.accent});

  @override
  State<_BlinkingCursor> createState() => _BlinkingCursorState();
}

class _BlinkingCursorState extends State<_BlinkingCursor>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctl;

  @override
  void initState() {
    super.initState();
    _ctl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween(begin: 0.3, end: 1.0).animate(
        CurvedAnimation(parent: _ctl, curve: Curves.easeInOut),
      ),
      child: Container(
        width: 2,
        height: 56,
        color: widget.accent,
      ),
    );
  }
}

// ─── 数量+成本模式 ────────────────────────────────────────────

class _QtyCostBlock extends StatelessWidget {
  final AddAssetState state;
  final AssetCategory category;
  final _ActiveField active;
  final Color accent;
  final ValueChanged<_ActiveField> onTap;
  final ValueChanged<int> onQuickQty;
  final VoidCallback onFillAtMarket;
  const _QtyCostBlock({
    required this.state,
    required this.category,
    required this.active,
    required this.accent,
    required this.onTap,
    required this.onQuickQty,
    required this.onFillAtMarket,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final unit = _unitFor(category, state.symbol, l10n);
    final currencySym = _currencySymbol(state.currency);
    final livePrice = state.currentPrice;
    final cost = Decimal.tryParse(state.costRaw.trim());
    final qty = Decimal.tryParse(state.quantityRaw.trim());

    String costHint;
    if (livePrice == null || livePrice <= Decimal.zero) {
      costHint = l10n.addAssetCostTapMarket;
    } else if (cost == null || cost <= Decimal.zero) {
      costHint = l10n.addAssetCostTapMarket;
    } else {
      final pct =
          (cost.toDouble() - livePrice.toDouble()) / livePrice.toDouble() * 100;
      if (pct.abs() < 0.05) {
        costHint = l10n.addAssetCostEqualsMarket;
      } else if (pct > 0) {
        costHint = l10n.addAssetCostAboveMarket(pct.abs().toStringAsFixed(2));
      } else {
        costHint = l10n.addAssetCostBelowMarket(pct.abs().toStringAsFixed(2));
      }
    }

    final subtotal = state.totalCost;
    final subtotalFilled = subtotal != null && subtotal > Decimal.zero;
    final subtotalStr =
        subtotal == null ? '0' : formatCompactAmount(subtotal.toDouble(), l10n);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _AssetHeader(
          symbol: state.symbol,
          displayName: state.displayName,
          accent: accent,
          livePrice: livePrice,
          priceLoading: state.priceLoading,
          currencySym: currencySym,
        ),
        const SizedBox(height: 14),

        // 两字段等高：IntrinsicHeight + crossAxis.stretch。_FieldBox 内部已
        // 去掉 FittedBox，不再触发 !_debugDoingThisLayout 递归。
        // qty 没 hint 时传 '' 占位，保持两边行数一致。
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _FieldBox(
                  label: l10n.addAssetQuantityLabel,
                  value: state.quantityRaw,
                  suffix: unit,
                  hint: '', // 保持和 cost 一样的行高
                  isActive: active == _ActiveField.quantity,
                  accent: accent,
                  onTap: () => onTap(_ActiveField.quantity),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _FieldBox(
                  label: l10n.addAssetCostLabel,
                  value: state.costRaw,
                  prefix: currencySym,
                  hint: costHint,
                  isActive: active == _ActiveField.cost,
                  accent: accent,
                  onTap: () => onTap(_ActiveField.cost),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        _QuickChipRow(
          hasLivePrice: livePrice != null && livePrice > Decimal.zero,
          showQtyPresets: true, // 用户反馈：常显，不等 qty>0
          unit: unit,
          accent: accent,
          onFillAtMarket: onFillAtMarket,
          onQuickQty: onQuickQty,
        ),
        const SizedBox(height: 14),

        _SubtotalCard(
          accent: accent,
          filled: subtotalFilled,
          totalStr: '$currencySym$subtotalStr',
          formula: subtotalFilled && qty != null && cost != null
              ? l10n.addAssetSubtotalFormula(
                  qty.toString(),
                  currencySym,
                  cost.toStringAsFixed(cost.scale.clamp(0, 4)),
                )
              : l10n.addAssetSubtotalHint,
          title: l10n.addAssetTotalBuy,
        ),
      ],
    );
  }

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
}

class _AssetHeader extends ConsumerWidget {
  final String symbol;
  final String displayName;
  final Color accent;
  final Decimal? livePrice;
  final bool priceLoading;
  final String currencySym;
  const _AssetHeader({
    required this.symbol,
    required this.displayName,
    required this.accent,
    required this.livePrice,
    required this.priceLoading,
    required this.currencySym,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;
    final altSymbol = commodityAlternateSymbol(symbol);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.062), // accent + '10' hex
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withValues(alpha: 0.145)), // '25' hex
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              AssetGlyph(
                symbol: symbol.isEmpty ? '?' : symbol,
                tint: accent,
                size: 36,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      symbol.isEmpty ? '—' : symbol,
                      style: TextStyle(
                        fontSize: 13,
                        color: colors.ink,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (displayName.isNotEmpty) ...[
                      const SizedBox(height: 1),
                      Text(
                        displayName,
                        style: TextStyle(
                          fontSize: 10.5,
                          color: colors.ink3,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.addAssetCurrentPrice.toUpperCase(),
                    style: TextStyle(
                      fontSize: 9.5,
                      color: colors.ink4,
                      letterSpacing: 0.4,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  if (priceLoading)
                    SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 1.8,
                        color: accent,
                      ),
                    )
                  else if (livePrice != null)
                    Text(
                      '$currencySym${livePrice!.toDouble().toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 14,
                        color: colors.ink,
                        fontWeight: FontWeight.w700,
                      ),
                    )
                  else
                    Text(
                      '—',
                      style: TextStyle(
                        fontSize: 14,
                        color: colors.ink4,
                      ),
                    ),
                ],
              ),
            ],
          ),
          // 配对口径切换：盎司/USD ⇄ 克/CNY。点击会清掉已填的 qty/cost
          // （单位换了数值含义就变了，避免错算）→ 重新填一次。
          if (altSymbol != null) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: _SwapVariantChip(
                accent: accent,
                altSymbol: altSymbol,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SwapVariantChip extends ConsumerWidget {
  final Color accent;
  final String altSymbol;
  const _SwapVariantChip({
    required this.accent,
    required this.altSymbol,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final altUnit = commodityUnit(altSymbol, l10n).trim();
    final altCurrency = commodityDefaultCurrency(altSymbol);
    final altDisplayName = commodityDisplayName(altSymbol, l10n);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(BeeRadius.r2),
        onTap: () {
          ref.read(addAssetProvider.notifier).swapCommodityVariant(
                symbol: altSymbol,
                displayName: altDisplayName,
                currency: altCurrency,
              );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: BeeSpacing.sm,
            vertical: BeeSpacing.xxs,
          ),
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(BeeRadius.r2),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.swap_horiz, size: 14, color: accent),
              const SizedBox(width: 4),
              Text(
                l10n.addAssetSwapCommodityVariant(altUnit, altCurrency),
                style: TextStyle(
                  fontSize: 11,
                  color: accent,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FieldBox extends StatelessWidget {
  final String label;
  final String value;
  final String? prefix;
  final String? suffix;
  final String? hint;
  final bool isActive;
  final Color accent;
  final VoidCallback onTap;
  const _FieldBox({
    required this.label,
    required this.value,
    required this.isActive,
    required this.accent,
    required this.onTap,
    this.prefix,
    this.suffix,
    this.hint,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.beeColors;
    final shown = value.isEmpty ? '0' : value;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: BeeMotion.fast,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isActive ? colors.surface : colors.surface2,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isActive ? accent : colors.border,
            width: 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // 标签行：uppercase label + 可选脉冲点
            Row(
              children: [
                Expanded(
                  child: Text(
                    label.toUpperCase(),
                    style: TextStyle(
                      fontSize: 10.5,
                      color: isActive ? accent : colors.ink4,
                      letterSpacing: 0.5,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (isActive) _PulseDot(accent: accent),
              ],
            ),
            const SizedBox(height: 4),
            // 值行：prefix + value + suffix，baseline 对齐
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                if (prefix != null) ...[
                  Text(
                    prefix!,
                    style: TextStyle(fontSize: 13, color: colors.ink3),
                  ),
                  const SizedBox(width: 3),
                ],
                Flexible(
                  child: Text(
                    shown,
                    style: TextStyle(
                      fontSize: 24,
                      color: value.isEmpty ? colors.ink4 : colors.ink,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.5,
                      height: 1.1,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (suffix != null && suffix!.isNotEmpty) ...[
                  const SizedBox(width: 2),
                  Text(
                    suffix!,
                    style: TextStyle(fontSize: 11, color: colors.ink3),
                  ),
                ],
              ],
            ),
            if (hint != null) ...[
              const SizedBox(height: 4),
              // 即便空字符串也渲染一个等高 Text，让两个 FieldBox 左右对齐
              Text(
                hint!.isEmpty ? ' ' : hint!,
                style: TextStyle(fontSize: 10.5, color: colors.ink4),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// active 字段右上角的脉冲小点（5x5）。
class _PulseDot extends StatefulWidget {
  final Color accent;
  const _PulseDot({required this.accent});

  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctl;

  @override
  void initState() {
    super.initState();
    _ctl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween(begin: 0.35, end: 1.0).animate(
        CurvedAnimation(parent: _ctl, curve: Curves.easeInOut),
      ),
      child: Container(
        width: 5,
        height: 5,
        decoration: BoxDecoration(
          color: widget.accent,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

class _QuickChipRow extends StatelessWidget {
  final bool hasLivePrice;
  final bool showQtyPresets;
  final String unit;
  final Color accent;
  final VoidCallback onFillAtMarket;
  final ValueChanged<int> onQuickQty;
  const _QuickChipRow({
    required this.hasLivePrice,
    required this.showQtyPresets,
    required this.unit,
    required this.accent,
    required this.onFillAtMarket,
    required this.onQuickQty,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: 5,
      runSpacing: 6,
      children: [
        if (hasLivePrice)
          _QuickChip(
            label: l10n.addAssetFillAtMarket,
            icon: Icons.adjust,
            accent: accent,
            onTap: onFillAtMarket,
          ),
        if (showQtyPresets)
          for (final q in _quickQtyPresets)
            _QuickChip(
              label: l10n.addAssetQuickQty(q.toString(), unit),
              onTap: () => onQuickQty(q),
            ),
      ],
    );
  }
}

class _SubtotalCard extends StatelessWidget {
  final Color accent;
  final bool filled;
  final String title;
  final String formula;
  final String totalStr;
  const _SubtotalCard({
    required this.accent,
    required this.filled,
    required this.title,
    required this.formula,
    required this.totalStr,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.beeColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: filled
            ? accent.withValues(alpha: 0.078)
            : colors.surface2, // '14' hex
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: filled
              ? accent.withValues(alpha: 0.2)
              : colors.border, // '33' hex
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title.toUpperCase(),
                  style: TextStyle(
                    fontSize: 10,
                    color: colors.ink4,
                    letterSpacing: 0.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  formula,
                  style: TextStyle(fontSize: 11, color: colors.ink3),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: BeeSpacing.sm),
          Text(
            totalStr,
            style: TextStyle(
              fontSize: 26,
              color: filled ? accent : colors.ink4,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── 共用小组件 ─────────────────────────────────────────────────

class _QuickChip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Color? accent;
  final VoidCallback onTap;
  const _QuickChip({
    required this.label,
    required this.onTap,
    this.icon,
    this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.beeColors;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: icon != null ? 12 : 11,
          vertical: 7,
        ),
        decoration: BoxDecoration(
          color: colors.surface2,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: colors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 11, color: accent ?? colors.ink3),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                color: icon != null ? colors.ink2 : colors.ink3,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _currencySymbol(String currency) {
  switch (currency.toUpperCase()) {
    case 'CNY':
      return '¥';
    case 'USD':
    case 'USDT':
    case 'USDC':
      return '\$';
    case 'HKD':
      return 'HK\$';
    case 'EUR':
      return '€';
    case 'JPY':
      return '¥';
    case 'GBP':
      return '£';
    default:
      return currency;
  }
}
