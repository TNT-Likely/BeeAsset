// 新增交易 —— 表单状态 + 校验 + 落库。
//
// 从 AssetDetail 页的 "+" 唤起 AddTransactionSheet；已经有 asset 上下文，
// 所以不需要在这个 feature 里再做资产选择。

import 'dart:async';

import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/enums/transaction_type.dart';
import '../../../data/providers.dart';
import '../../../services/snapshot/snapshot_providers.dart';
import '../../../theme/theme_providers.dart';

enum AddTxError {
  quantityInvalid,
  priceInvalid,
  amountInvalid, // single-mode (cash/other) 金额无效
  dateInFuture,
  unknown,
}

class AddTxState {
  final int? assetId;
  final TransactionType type;
  // 持有型字段
  final String quantityRaw;
  final String priceRaw;
  // 单金额型字段（cash/other 用）
  final String amountRaw;
  final DateTime date;
  final String notes;
  final bool submitting;
  final AddTxError? error;

  /// 是否单金额模式：cash/other 类资产走这条路径，只填 amountRaw。
  /// AddTransactionSheet 在 init 时根据 widget.category 调 setSingleMode 切换。
  final bool isSingleMode;

  const AddTxState({
    this.assetId,
    this.type = TransactionType.buy,
    this.quantityRaw = '',
    this.priceRaw = '',
    this.amountRaw = '',
    required this.date,
    this.notes = '',
    this.submitting = false,
    this.error,
    this.isSingleMode = false,
  });

  AddTxState copyWith({
    int? assetId,
    TransactionType? type,
    String? quantityRaw,
    String? priceRaw,
    String? amountRaw,
    DateTime? date,
    String? notes,
    bool? submitting,
    AddTxError? error,
    bool clearError = false,
    bool? isSingleMode,
  }) {
    return AddTxState(
      assetId: assetId ?? this.assetId,
      type: type ?? this.type,
      quantityRaw: quantityRaw ?? this.quantityRaw,
      priceRaw: priceRaw ?? this.priceRaw,
      amountRaw: amountRaw ?? this.amountRaw,
      date: date ?? this.date,
      notes: notes ?? this.notes,
      submitting: submitting ?? this.submitting,
      error: clearError ? null : (error ?? this.error),
      isSingleMode: isSingleMode ?? this.isSingleMode,
    );
  }
}

class AddTxNotifier extends FamilyNotifier<AddTxState, int> {
  /// family argument = assetId；初始化时带进去 + 默认类型 buy + 今天日期。
  @override
  AddTxState build(int assetId) {
    return AddTxState(
      assetId: assetId,
      date: DateTime.now(),
    );
  }

  void setType(TransactionType t) =>
      state = state.copyWith(type: t, clearError: true);
  void setQuantity(String v) =>
      state = state.copyWith(quantityRaw: v, clearError: true);
  void setPrice(String v) =>
      state = state.copyWith(priceRaw: v, clearError: true);
  void setAmount(String v) =>
      state = state.copyWith(amountRaw: v, clearError: true);
  void setDate(DateTime d) => state = state.copyWith(date: d, clearError: true);
  void setNotes(String v) => state = state.copyWith(notes: v);

  /// 由 AddTransactionSheet 根据资产类别在 initState 调用一次。
  /// cash/other → true（只填 amount 单字段）；其他 → false（数量+单价）。
  void setSingleMode(bool m) {
    if (state.isSingleMode == m) return;
    state = state.copyWith(isSingleMode: m, clearError: true);
  }

  /// 提交 —— 校验 + 落库；成功返回 tx id，失败 null。
  /// 按 isSingleMode 走两条不同的校验 / 落库分支。
  Future<int?> submit() async {
    final s = state;
    if (s.date.isAfter(DateTime.now().add(const Duration(days: 1)))) {
      state = s.copyWith(error: AddTxError.dateInFuture);
      return null;
    }

    final Decimal qty;
    final Decimal price;
    final Decimal amount;
    if (s.isSingleMode) {
      // cash/other：用户只填 amount，落库时 qty=1, price=amount, amount=amount
      // 与 AddAsset.submit() 单金额模式落初始 deposit 的写法保持一致
      // (见 add_asset_provider.dart submit() 实现)。
      final a = Decimal.tryParse(s.amountRaw.trim());
      if (a == null || a <= Decimal.zero) {
        state = s.copyWith(error: AddTxError.amountInvalid);
        return null;
      }
      qty = Decimal.one;
      price = a;
      amount = a;
    } else {
      // 持有型：qty + price → amount 派生
      final q = Decimal.tryParse(s.quantityRaw.trim());
      if (q == null || q <= Decimal.zero) {
        state = s.copyWith(error: AddTxError.quantityInvalid);
        return null;
      }
      final p = Decimal.tryParse(s.priceRaw.trim());
      if (p == null || p < Decimal.zero) {
        state = s.copyWith(error: AddTxError.priceInvalid);
        return null;
      }
      qty = q;
      price = p;
      amount = q * p;
    }

    state = s.copyWith(submitting: true, clearError: true);
    try {
      final id = await ref.read(transactionRepositoryProvider).insert(
            assetId: s.assetId!,
            type: s.type,
            quantity: qty.toString(),
            price: price.toString(),
            amount: amount.toString(),
            date: s.date,
            notes: s.notes.trim().isEmpty ? null : s.notes.trim(),
          );
      // 持仓变动 → 重写当天 snapshot（trend chart 立刻反映）
      // best-effort，任何失败（缺 provider / FX 拉不到）都吞掉不阻塞业务
      try {
        unawaited(
          ref.read(portfolioSnapshotServiceProvider).captureNow(
                baseCurrency: ref.read(baseCurrencyProvider),
              ),
        );
      } catch (_) {}

      // 重置但保留 assetId + type + isSingleMode（方便连续录入）
      state = AddTxState(
        assetId: s.assetId,
        type: s.type,
        date: DateTime.now(),
        isSingleMode: s.isSingleMode,
      );
      return id;
    } catch (e) {
      state = state.copyWith(submitting: false, error: AddTxError.unknown);
      return null;
    }
  }
}

final addTxProvider = NotifierProvider.family<AddTxNotifier, AddTxState, int>(
  AddTxNotifier.new,
);
