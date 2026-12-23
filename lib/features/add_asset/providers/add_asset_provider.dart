// AddAssetNotifier —— 添加资产流程的表单状态。
//
// W5-3b 起改用设计稿的单金额输入模型：
//   - 用户只填"总金额"（amountRaw）+ 币种
//   - 搜索结果选中后异步拉 currentPrice（best-effort）
//   - 落库时推导：qty = amount / price（price 已知）；或 qty=1, cost=amount（price 未知）
//
// 持仓数量不设上限。曾经的「免费版 5 条 + Pro 解锁无限」门禁已随项目
// 转为免费开源一并移除（AddAssetError.paywallRequired 同步删除）。

import 'dart:async';

import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/enums/asset_category.dart';
import '../../../core/enums/transaction_type.dart';
import '../../../core/utils/stock_market.dart';
import '../../../data/providers.dart';
import '../../../services/price/price_providers.dart';
import '../../../services/snapshot/snapshot_providers.dart';
import '../../../theme/theme_providers.dart';

enum AddAssetStep { category, search, form, confirm }

enum AddAssetError {
  symbolEmpty,
  displayNameEmpty,
  amountInvalid, // cash/other 单金额无效
  quantityInvalid, // 数量无效
  costInvalid, // 单位成本无效
  duplicate,
  unknown,
}

class AddAssetState {
  final AddAssetStep step;
  final AssetCategory? category;
  final String symbol;
  final String displayName;

  // ─── 双模式输入 ───
  // cash/other 用 amountRaw；其他类用 quantityRaw + costRaw
  final String amountRaw;
  final String quantityRaw;
  final String costRaw;

  final String currency;
  final Decimal? currentPrice; // 选中后异步拉来；null 表示未知或还在加载

  /// 购入日期。默认 `now`；用户可在 ConfirmScreen 改成历史日期补录持仓。
  /// 落库时用作初始 buy 交易的 executedAt（Transactions.date）。
  final DateTime purchasedAt;

  final bool priceLoading;
  final bool submitting;
  final AddAssetError? error;

  AddAssetState({
    this.step = AddAssetStep.category,
    this.category,
    this.symbol = '',
    this.displayName = '',
    this.amountRaw = '',
    this.quantityRaw = '',
    this.costRaw = '',
    this.currency = 'CNY',
    this.currentPrice,
    DateTime? purchasedAt,
    this.priceLoading = false,
    this.submitting = false,
    this.error,
  }) : purchasedAt = purchasedAt ?? DateTime.now();

  AddAssetState copyWith({
    AddAssetStep? step,
    AssetCategory? category,
    String? symbol,
    String? displayName,
    String? amountRaw,
    String? quantityRaw,
    String? costRaw,
    String? currency,
    Decimal? currentPrice,
    bool clearCurrentPrice = false,
    DateTime? purchasedAt,
    bool? priceLoading,
    bool? submitting,
    AddAssetError? error,
    bool clearError = false,
  }) {
    return AddAssetState(
      step: step ?? this.step,
      category: category ?? this.category,
      symbol: symbol ?? this.symbol,
      displayName: displayName ?? this.displayName,
      amountRaw: amountRaw ?? this.amountRaw,
      quantityRaw: quantityRaw ?? this.quantityRaw,
      costRaw: costRaw ?? this.costRaw,
      currency: currency ?? this.currency,
      currentPrice:
          clearCurrentPrice ? null : (currentPrice ?? this.currentPrice),
      purchasedAt: purchasedAt ?? this.purchasedAt,
      priceLoading: priceLoading ?? this.priceLoading,
      submitting: submitting ?? this.submitting,
      error: clearError ? null : (error ?? this.error),
    );
  }

  /// 推导落库用 (qty, cost)。按类目分流：
  /// - 单金额类（cash/other）：qty=1, cost=amount（总估值）
  /// - 其他：qty=quantityRaw, cost=costRaw（用户输入的真实买入价）
  ({Decimal? qty, Decimal? cost}) derivedQtyCost() {
    if (category == null) return (qty: null, cost: null);
    if (isSingleAmountCategory(category!)) {
      final amount = Decimal.tryParse(amountRaw.trim());
      if (amount == null || amount <= Decimal.zero) {
        return (qty: null, cost: null);
      }
      return (qty: Decimal.one, cost: amount);
    }
    final qty = Decimal.tryParse(quantityRaw.trim());
    final cost = Decimal.tryParse(costRaw.trim());
    if (qty == null || qty <= Decimal.zero) return (qty: null, cost: null);
    if (cost == null || cost < Decimal.zero) return (qty: null, cost: null);
    return (qty: qty, cost: cost);
  }

  /// 总成本（显示用）。两种模式各自推导出总额。
  Decimal? get totalCost {
    final d = derivedQtyCost();
    if (d.qty == null || d.cost == null) return null;
    return d.qty! * d.cost!;
  }
}

class AddAssetNotifier extends Notifier<AddAssetState> {
  @override
  AddAssetState build() => AddAssetState();

  void selectCategory(AssetCategory c) {
    // 默认货币按类目特性 + 用户主货币挑选:
    //   - crypto    → USDT (Binance / CoinGecko 报价口径)
    //   - commodity → USD  (Yahoo GC=F / SI=F / CL=F 全球结算)
    //   - cash / stock / etf / fund / other → 主货币(用户在搜索 / catalog 里
    //     选具体后,会被搜索结果或推断逻辑覆盖)
    final base = ref.read(baseCurrencyProvider);
    final defaultCurrency = switch (c) {
      AssetCategory.crypto => 'USDT',
      AssetCategory.commodity => 'USD',
      _ => base,
    };
    state = state.copyWith(
      step: AddAssetStep.search,
      category: c,
      currency: defaultCurrency,
      clearError: true,
      clearCurrentPrice: true,
      priceLoading: false,
      amountRaw: '',
    );
  }

  void pickSearchResult({
    required String symbol,
    required String displayName,
    String? currency,
  }) {
    // 三级优先级填 currency:
    //   1) 搜索结果带的 currency (Yahoo / eastmoney 已注明)
    //   2) inferCurrencyFromSymbol(symbol, category) 按 symbol 后缀推断
    //      (如 NVDA → USD, 0700.HK → HKD, 600519.SS → CNY, BTC → USDT)
    //   3) state.currency 兜底 (selectCategory 设置的默认)
    final cat = state.category;
    final inferred =
        cat == null ? null : inferCurrencyFromSymbol(symbol, cat);
    state = state.copyWith(
      step: AddAssetStep.form,
      symbol: symbol,
      displayName: displayName,
      currency: currency ?? inferred ?? state.currency,
      clearError: true,
      amountRaw: '',
      clearCurrentPrice: true,
      priceLoading: false,
    );
    // 异步拉 quote（best-effort，失败保持 null）
    _fetchCurrentPrice();
  }

  void skipSearch() {
    state = state.copyWith(
      step: AddAssetStep.form,
      clearError: true,
      amountRaw: '',
      clearCurrentPrice: true,
    );
  }

  Future<void> _fetchCurrentPrice() async {
    final cat = state.category;
    final sym = state.symbol;
    if (cat == null || sym.isEmpty) return;
    // cash / other 没行情，跳过网络请求
    if (cat == AssetCategory.cash || cat == AssetCategory.other) return;
    state = state.copyWith(priceLoading: true);
    try {
      final q = await ref.read(priceServiceProvider).fetchQuote(
            symbol: sym,
            category: cat,
          );
      // 用户可能已经翻页 / 回了；只有同 symbol 才回写
      if (state.symbol == sym) {
        state = state.copyWith(
          currentPrice: q.price,
          priceLoading: false,
          // 若币种还是默认的 CNY/USDT 但 quote 给了更准的，尊重 quote
          currency: state.currency,
        );
      }
    } catch (_) {
      if (state.symbol == sym) {
        state = state.copyWith(priceLoading: false);
      }
    }
  }

  void back() {
    switch (state.step) {
      case AddAssetStep.category:
        break;
      case AddAssetStep.search:
        state = state.copyWith(step: AddAssetStep.category, clearError: true);
      case AddAssetStep.form:
        state = state.copyWith(step: AddAssetStep.search, clearError: true);
      case AddAssetStep.confirm:
        state = state.copyWith(step: AddAssetStep.form, clearError: true);
    }
  }

  /// 前置校验通过 → 推进到 confirm。
  bool goToConfirm() {
    final s = state;
    if (s.category == null) return false;
    if (s.symbol.trim().isEmpty) {
      state = s.copyWith(error: AddAssetError.symbolEmpty);
      return false;
    }
    if (s.displayName.trim().isEmpty) {
      state = s.copyWith(error: AddAssetError.displayNameEmpty);
      return false;
    }

    if (isSingleAmountCategory(s.category!)) {
      final amount = Decimal.tryParse(s.amountRaw.trim());
      if (amount == null || amount <= Decimal.zero) {
        state = s.copyWith(error: AddAssetError.amountInvalid);
        return false;
      }
    } else {
      // stock/etf/fund/crypto/commodity: 数量 + 单位成本 两校验
      final qty = Decimal.tryParse(s.quantityRaw.trim());
      if (qty == null || qty <= Decimal.zero) {
        state = s.copyWith(error: AddAssetError.quantityInvalid);
        return false;
      }
      final cost = Decimal.tryParse(s.costRaw.trim());
      if (cost == null || cost < Decimal.zero) {
        state = s.copyWith(error: AddAssetError.costInvalid);
        return false;
      }
    }

    state = s.copyWith(step: AddAssetStep.confirm, clearError: true);
    return true;
  }

  /// 商品类目下，把当前 symbol 切换到配对的另一种口径（盎司/USD ⇄ 克/CNY）。
  /// 单位变了，已填的 qty / cost / amount 数值含义也变了，必须清掉重新输入；
  /// 异步重拉行情按新 symbol 走（XAU.CN 派生品种由 PriceServiceImpl 自动换算）。
  void swapCommodityVariant({
    required String symbol,
    required String displayName,
    required String currency,
  }) {
    state = state.copyWith(
      symbol: symbol,
      displayName: displayName,
      currency: currency,
      quantityRaw: '',
      costRaw: '',
      amountRaw: '',
      clearError: true,
      clearCurrentPrice: true,
      priceLoading: false,
    );
    _fetchCurrentPrice();
  }

  void setSymbol(String v) =>
      state = state.copyWith(symbol: v, clearError: true);
  void setDisplayName(String v) =>
      state = state.copyWith(displayName: v, clearError: true);
  void setAmount(String v) =>
      state = state.copyWith(amountRaw: v, clearError: true);
  void setQuantity(String v) =>
      state = state.copyWith(quantityRaw: v, clearError: true);
  void setCost(String v) =>
      state = state.copyWith(costRaw: v, clearError: true);
  void setCurrency(String v) =>
      state = state.copyWith(currency: v, clearError: true);

  void reset() => state = AddAssetState();

  /// 用户在 ConfirmScreen 选了不同的购入日期。
  void setPurchasedAt(DateTime date) {
    // 截断到当天 00:00 本地时间，避免毫秒精度让"同一天但不同时刻"看起来不一致
    final clean = DateTime(date.year, date.month, date.day);
    state = state.copyWith(purchasedAt: clean);
  }

  /// 落库：成功返回 asset id，失败 error 回写 state 返 null。
  /// 持仓数量无上限。
  Future<int?> submit() async {
    final s = state;
    if (s.category == null) return null;
    final derived = s.derivedQtyCost();
    if (derived.qty == null || derived.cost == null) {
      state = s.copyWith(error: AddAssetError.amountInvalid);
      return null;
    }

    final assetRepo = ref.read(assetRepositoryProvider);

    state = s.copyWith(submitting: true, clearError: true);
    try {
      // "其他"类目:symbol 没有市场行情语义,直接用 displayName 当 symbol
      // (用户可在 amount_screen 改 displayName 为"北京朝阳房产"/"LA House"
      // 等具体名字)。这样多套房产/车辆/收藏品可以并存(unique 是 symbol+
      // category)。
      final isOther = s.category == AssetCategory.other;
      final effectiveSymbol = isOther
          ? s.displayName.trim()
          : s.symbol.trim();
      if (effectiveSymbol.isEmpty) {
        state = s.copyWith(
          error: isOther
              ? AddAssetError.displayNameEmpty
              : AddAssetError.symbolEmpty,
          submitting: false,
        );
        return null;
      }
      final id = await assetRepo.insert(
        symbol: effectiveSymbol,
        displayName: s.displayName.trim().isEmpty
            ? effectiveSymbol
            : s.displayName.trim(),
        category: s.category!,
        quantity: derived.qty!.toString(),
        costPrice: derived.cost!.toString(),
        currency: s.currency,
      );

      // 同时插入第一笔买入 transaction —— 让 AssetDetail 的交易列表有内容，
      // 后续 daily snapshot / 历史曲线也能用真实日期做起点。
      // 现金/其他类目（单金额）也记一笔 deposit / buy 当作初始持仓快照。
      final txRepo = ref.read(transactionRepositoryProvider);
      final qty = derived.qty!;
      final cost = derived.cost!;
      final txType = isSingleAmountCategory(s.category!)
          ? TransactionType.deposit
          : TransactionType.buy;
      // amount = qty × cost（cash/other 时 qty=1，amount=cost；其他正常计算）
      final txAmount = (qty * cost).toString();
      await txRepo.insert(
        assetId: id,
        type: txType,
        quantity: qty.toString(),
        price: cost.toString(),
        amount: txAmount,
        date: s.purchasedAt,
      );

      // 持仓变动 → 重写当天 snapshot（trend chart 立刻反映）
      // fire-and-forget；snapshot 任何错误（含测试环境缺 provider override）
      // 都吞掉，不阻塞业务流。
      _captureSnapshotBestEffort(ref);

      state = AddAssetState();
      return id;
    } catch (e) {
      final isUnique = e.toString().toLowerCase().contains('unique');
      state = state.copyWith(
        submitting: false,
        error: isUnique ? AddAssetError.duplicate : AddAssetError.unknown,
      );
      return null;
    }
  }
}

final addAssetProvider =
    NotifierProvider<AddAssetNotifier, AddAssetState>(AddAssetNotifier.new);

/// 持仓变动后调用 —— 触发 snapshot 重写，但任何失败（缺 provider /
/// 网络故障 / FX 表拉不到）都吞掉，不影响业务流。测试环境没 override
/// snapshot 相关 provider 时也不会破坏 add_asset / add_tx submit 流程。
void _captureSnapshotBestEffort(Ref ref) {
  try {
    unawaited(
      ref.read(portfolioSnapshotServiceProvider).captureNow(
            baseCurrency: ref.read(baseCurrencyProvider),
          ),
    );
  } catch (_) {}
}
