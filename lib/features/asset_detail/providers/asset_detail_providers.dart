// Asset Detail 的 provider —— 按 symbol 取 PortfolioHolding + 交易流水。

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/database.dart';
import '../../../data/providers.dart';
import '../../dashboard/providers/dashboard_providers.dart';
import '../../portfolio/models/portfolio_holding.dart';

/// 按 symbol 查 PortfolioHolding（忽略 category —— 当前一个 symbol 只会出现一次）。
final assetHoldingProvider =
    Provider.family<AsyncValue<PortfolioHolding?>, String>((ref, symbol) {
  return ref.watch(portfolioHoldingsProvider).whenData((list) {
    for (final h in list) {
      if (h.symbol == symbol) return h;
    }
    return null;
  });
});

/// 按 assetId 订阅交易流水。page 先读 holding 拿到 assetId 再订阅。
final assetTransactionsStreamProvider =
    StreamProvider.family<List<Transaction>, int>((ref, assetId) {
  return ref.watch(transactionRepositoryProvider).watchByAsset(assetId);
});
