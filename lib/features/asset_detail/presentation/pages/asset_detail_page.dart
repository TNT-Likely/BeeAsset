// Asset Detail 主页：back + 标题 + 价格 hero + 折线图 + 周期筛选 + 持仓卡 + 交易记录。
// W5-9: 趋势图加 1M/3M/6M/1Y/All 周期选择（对齐设计稿）。

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/enums/asset_category.dart';
// database.dart 暴露 Drift 生成的 Transaction 数据类(_buildMarkers 用)。
import '../../../../data/database.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../services/price/price_history_provider.dart';
import '../../../../services/price/price_models.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/theme_providers.dart';
import '../../../../theme/bee_color_tokens.dart';
import '../../../../widgets/widgets.dart';
import '../../../transactions/presentation/widgets/add_transaction_sheet.dart';
import '../../providers/asset_detail_providers.dart';
import '../widgets/position_card.dart';
import '../widgets/price_chart.dart';
import '../widgets/price_hero.dart';
import '../widgets/range_selector.dart';
import '../widgets/transactions_section.dart';

class AssetDetailPage extends ConsumerStatefulWidget {
  final String symbol;
  const AssetDetailPage({super.key, required this.symbol});

  @override
  ConsumerState<AssetDetailPage> createState() => _AssetDetailPageState();
}

class _AssetDetailPageState extends ConsumerState<AssetDetailPage> {
  HistoryRange _range = HistoryRange.m1;
  // 上一次拿到的有效历史数据。切周期 / 重进页面时，新数据还没到就先用这个
  // 垫着画，避免短暂的"持有一段时间..."占位闪烁。
  List<HistoryPoint>? _lastHistoryData;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;
    final async = ref.watch(assetHoldingProvider(widget.symbol));
    final holding = async.valueOrNull;

    if (holding == null) {
      return BeeScaffold(
        appBar: AppBar(title: Text(widget.symbol)),
        body: async.isLoading
            ? const Center(child: CircularProgressIndicator())
            : BeeEmptyState(
                icon: Icons.search_off,
                title: l10n.detailNotFoundTitle,
                subtitle: l10n.detailNotFoundSubtitle,
              ),
      );
    }

    // chart 线 / 渐变 / range selector 选中态统一用主题色 honey,跟 dashboard
    // 趋势图保持一致;涨跌信号留给 chip 和 buy/sell dot 表达。
    final accent = colors.honey;

    final txAsync = ref.watch(assetTransactionsStreamProvider(holding.id));
    final txList = txAsync.valueOrNull ?? const [];

    // cash 类资产：symbol 就是币种。如果跟基准不同，走 FX 历史
    // （base=holding.currency, target=baseCurrency），走势反映"1 USD = X CNY"。
    // 相同 或 非 cash 类目走普通价格历史。
    final baseCurrency = ref.watch(baseCurrencyProvider);
    final isFxChart = holding.category == AssetCategory.cash &&
        holding.currency.toUpperCase() != baseCurrency.toUpperCase();
    final AsyncValue<List<HistoryPoint>> historyAsync = isFxChart
        ? ref.watch(
            fxHistoryProvider(
              FxHistoryKey(
                holding.currency.toUpperCase(),
                baseCurrency,
                _range,
              ),
            ),
          )
        : ref.watch(
            historyProvider(
              HistoryKey(holding.symbol, holding.category, _range),
            ),
          );
    // 数据回退策略:
    //   - 拿到非空 latest → 用 latest 并更新缓存
    //   - 该 range 真的空(latest = [], 非 loading) → 直接显示空,触发 chart
    //     empty state(避免一直用旧数据掩盖)
    //   - 切 range 加载中(latest = null) → 用上次缓存垫底,避免闪烁
    final latest = historyAsync.valueOrNull;
    if (latest != null && latest.isNotEmpty) _lastHistoryData = latest;
    final List<HistoryPoint> historyData;
    if (latest != null && latest.isNotEmpty) {
      historyData = latest;
    } else if (historyAsync.isLoading && _lastHistoryData != null) {
      historyData = _lastHistoryData!;
    } else {
      historyData = const <HistoryPoint>[];
    }

    // ── 把 transactions 聚合成 chart 上的 buy/sell 标记点 ──
    // 同一周内多笔合并为 1 个 marker(主导类型 = 该周金额最大那笔的 type)
    final markers = _buildMarkers(historyData, txList);

    return BeeScaffold(
      appBar: AppBar(
        title: Text(
          holding.symbol,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.add,
              size: BeeIconSize.lg,
              color: colors.ink2,
            ),
            tooltip: l10n.addTxTitle,
            onPressed: () => showAddTransactionSheet(
              context,
              assetId: holding.id,
              category: holding.category,
            ),
          ),
          // 详情页不再放 overflow 删除（重复）。删除走持仓列表 swipe-to-delete
          // 与流水删除的交互一致。
          const SizedBox(width: BeeSpacing.xs),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(BeeSpacing.lg),
        children: [
          PriceHero(
            holding: holding,
            range: _range,
            fullHistory: historyData,
          ),
          // 只要"曾经有过数据"或正在加载,就一直显示 chart + range selector;
          // chart 自己负责处理空 range 的 empty state(让用户能切回有数据的
          // range)。完全没有 quote 源的资产(eg. other 类、cash 同币种)
          // 会保持 _lastHistoryData == null,自然不显示。
          if (_lastHistoryData != null || historyAsync.isLoading) ...[
            const SizedBox(height: BeeSpacing.md),
            PriceChart(
              data: historyData.map((p) => p.close).toList(),
              accent: accent,
              range: _range,
              startTime: historyData.isNotEmpty
                  ? historyData.first.time
                  : null,
              markers: markers,
              loading: historyAsync.isLoading,
            ),
            const SizedBox(height: BeeSpacing.sm),
            RangeSelector(
              selected: _range,
              accent: accent,
              onChanged: (r) => setState(() => _range = r),
            ),
          ],
          const SizedBox(height: BeeSpacing.lg),
          PositionCard(holding: holding),
          const SizedBox(height: BeeSpacing.lg),
          Padding(
            padding: const EdgeInsets.only(
              left: BeeSpacing.xs,
              bottom: BeeSpacing.sm,
            ),
            child: Text(
              l10n.detailTransactionsTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          TransactionsSection(
            transactions: txList,
            currency: holding.currency,
          ),
          const SizedBox(height: BeeSpacing.xxl),
          // 行情免责声明：Dashboard 底部已经有，这里不重复（避免提示噪音）。
        ],
      ),
    );
  }
}

/// 把 txList 按周聚合成 chart 上的 buy/sell/dividend 标记。同一周多笔合并
/// 为 1 个 marker(主导类型 = 该周金额最大的那笔 type)。
/// chart 数据每条对应 1 天 close,所以找最近的 history index 当 chartIndex。
List<TxMarker> _buildMarkers(
  List<HistoryPoint> history,
  List<Transaction> txs,
) {
  if (history.isEmpty || txs.isEmpty) return const [];

  // 1. 周一切桶
  DateTime weekStart(DateTime d) {
    final day = DateTime(d.year, d.month, d.day);
    return day.subtract(Duration(days: day.weekday - 1));
  }

  final byWeek = <DateTime, List<Transaction>>{};
  for (final t in txs) {
    final ws = weekStart(t.date);
    byWeek.putIfAbsent(ws, () => []).add(t);
  }

  // 2. 每周取主导(amount 最大)的 type
  final markers = <TxMarker>[];
  for (final entry in byWeek.entries) {
    var top = entry.value.first;
    var topAmount = double.tryParse(top.amount) ?? 0;
    for (final t in entry.value.skip(1)) {
      final a = double.tryParse(t.amount) ?? 0;
      if (a > topAmount) {
        top = t;
        topAmount = a;
      }
    }
    // 3. 找最近的 history index(线性扫描足够,history 通常 < 1000 点)
    final target = entry.key.add(const Duration(days: 3)); // mid-week
    int closest = -1;
    var minDiff = const Duration(days: 365 * 100).inMilliseconds;
    for (var i = 0; i < history.length; i++) {
      final diff = history[i].time.difference(target).inMilliseconds.abs();
      if (diff < minDiff) {
        minDiff = diff;
        closest = i;
      }
    }
    // 距离 chart 数据 > 14 天就不打点(tx 在 chart 窗口外)
    if (closest < 0 || minDiff > const Duration(days: 14).inMilliseconds) {
      continue;
    }
    markers.add(TxMarker(chartIndex: closest, type: top.type));
  }
  return markers;
}

