// 交易流水 feature 的 provider 层。
// 数据源：TransactionRepository.watchAll() + 按类型 / 按日期过滤。

import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/enums/transaction_type.dart';
import '../../../core/finance/fx_converter.dart';
import '../../../core/finance/types.dart';
import '../../../data/database.dart';
import '../../../data/providers.dart';
import '../../../services/price/price_providers.dart';
import '../../../theme/theme_providers.dart';
import '../../dashboard/providers/dashboard_providers.dart';

/// 原始交易流（最新在前）。
final transactionsStreamProvider = StreamProvider<List<Transaction>>((ref) {
  return ref.watch(transactionRepositoryProvider).watchAll();
});

/// 当前类型筛选 chip。null = 全部。
final transactionTypeFilterProvider =
    StateProvider<TransactionType?>((_) => null);

/// 过滤后的流水列表。
final filteredTransactionsProvider =
    Provider<AsyncValue<List<Transaction>>>((ref) {
  final async = ref.watch(transactionsStreamProvider);
  final filter = ref.watch(transactionTypeFilterProvider);
  return async.whenData((list) {
    if (filter == null) return list;
    return list.where((t) => t.type == filter).toList();
  });
});

/// 按日期分组（yyyy-MM-dd 到 `List&lt;Transaction&gt;`）。
/// 保持时间降序。
final groupedTransactionsProvider =
    Provider<AsyncValue<List<TransactionGroup>>>((ref) {
  return ref.watch(filteredTransactionsProvider).whenData((list) {
    final groups = <String, List<Transaction>>{};
    for (final t in list) {
      final key = '${t.date.year.toString().padLeft(4, '0')}-'
          '${t.date.month.toString().padLeft(2, '0')}-'
          '${t.date.day.toString().padLeft(2, '0')}';
      (groups[key] ??= []).add(t);
    }
    final result = <TransactionGroup>[];
    // 保持 key 的降序（字符串排序即日期降序）
    final keys = groups.keys.toList()..sort((a, b) => b.compareTo(a));
    for (final k in keys) {
      final items = groups[k]!;
      final date = items.first.date;
      result.add(
        TransactionGroup(
          date: DateTime(date.year, date.month, date.day),
          items: items,
        ),
      );
    }
    return result;
  });
});

/// 本月净流入:income(sell/dividend/deposit)- outflow(buy/withdraw),折当前主货币。
/// 走 FxConverter 统一处理多币种 + null fallback。
final monthlyNetFlowProvider = Provider<AsyncValue<Decimal>>((ref) {
  final txAsync = ref.watch(transactionsStreamProvider);
  final fx = FxConverter(
    rates: ref.watch(fxRatesProvider).valueOrNull,
    baseCurrency: ref.watch(baseCurrencyProvider),
  );
  final holdings = ref.watch(portfolioHoldingsProvider).valueOrNull ?? const [];
  final ccyById = {for (final h in holdings) h.id: h.currency};

  return txAsync.whenData((list) {
    final now = DateTime.now();
    var net = Decimal.zero;
    for (final t in list) {
      if (t.date.year != now.year || t.date.month != now.month) continue;
      final amt = Decimal.tryParse(t.amount) ?? Decimal.zero;
      final ccy = ccyById[t.assetId] ?? fx.baseCurrency;
      final amtBase = fx.toBase(Money(amt, ccy)).amount;
      final isInflow = t.type == TransactionType.sell ||
          t.type == TransactionType.dividend ||
          t.type == TransactionType.deposit;
      net += isInflow ? amtBase : -amtBase;
    }
    return net;
  });
});

/// 同一天的多条交易成组后的 view-model。
class TransactionGroup {
  final DateTime date;
  final List<Transaction> items;
  const TransactionGroup({required this.date, required this.items});
}
