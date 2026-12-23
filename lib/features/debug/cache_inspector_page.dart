// Cache Inspector(kDebugMode-only)—— 一站式查看 4 张 cache 表 + 持仓清单
// 当前状态。用于排查"冷启动空白"、"切周期还在 spinner"等情况下哪些数据
// 没命中 cache。release build 不打包这个文件(路由也只在 kDebugMode 注册)。

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../../theme/app_colors.dart';
import '../../theme/bee_color_tokens.dart';
import '../../widgets/widgets.dart';

class CacheInspectorPage extends ConsumerStatefulWidget {
  const CacheInspectorPage({super.key});

  @override
  ConsumerState<CacheInspectorPage> createState() => _CacheInspectorPageState();
}

class _CacheInspectorPageState extends ConsumerState<CacheInspectorPage> {
  Future<_CacheReport>? _future;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  void _refresh() {
    setState(() {
      _future = _loadAll(ref);
    });
  }

  Future<void> _clearAll() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('清空所有 cache?'),
        content: const Text(
          '会清掉 quote / history / fxRates / fxHistory 4 张 cache 表;'
          '下次进首页全部从网络重建。',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('清空'),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    await Future.wait([
      ref.read(priceCacheRepositoryProvider).clear(),
      ref.read(historyCacheRepositoryProvider).clearAll(),
      ref.read(fxHistoryCacheRepositoryProvider).clearAll(),
      ref.read(fxRatesCacheRepositoryProvider).clearAll(),
      ref.read(trendSeriesCacheRepositoryProvider).clearAll(),
    ]);
    if (!mounted) return;
    BeeToast.success(context, '已清空所有 cache');
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    if (!kDebugMode) {
      return const BeeScaffold(
        body: Center(child: Text('Debug only')),
      );
    }
    return BeeScaffold(
      appBar: AppBar(
        title: const Text('Cache Inspector'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: '刷新',
            onPressed: _refresh,
          ),
        ],
      ),
      body: FutureBuilder<_CacheReport>(
        future: _future,
        builder: (ctx, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(child: Text('加载失败: ${snap.error}'));
          }
          final r = snap.data!;
          return ListView(
            padding: const EdgeInsets.all(BeeSpacing.lg),
            children: [
              _SectionCard(
                title: '持仓 (${r.assets.length})',
                children: [
                  if (r.assets.isEmpty)
                    const _MutedText('暂无持仓')
                  else
                    for (final a in r.assets)
                      _KvRow(
                        k: '${a.symbol} · ${a.category.name}',
                        v: 'qty=${a.quantity} · ccy=${a.currency} · cost=${a.costPrice}',
                      ),
                ],
              ),
              const SizedBox(height: BeeSpacing.md),
              _SectionCard(
                title: 'Quote cache (${r.quotes.length})',
                children: [
                  if (r.quotes.isEmpty)
                    const _MutedText('未命中任何报价 cache')
                  else
                    for (final q in r.quotes)
                      _KvRow(
                        k: '${q.symbol} · ${q.category.name}',
                        v: '${q.price} ${q.currency} · ${_age(q.fetchedAt)} · ${q.source.name}'
                            '${q.dayChangePercent == null ? '' : ' · day ${q.dayChangePercent}%'}',
                      ),
                ],
              ),
              const SizedBox(height: BeeSpacing.md),
              _SectionCard(
                title: 'History cache (${r.history.length})',
                children: [
                  if (r.history.isEmpty)
                    const _MutedText('未命中任何历史 K 线 cache')
                  else
                    for (final h in r.history)
                      _KvRow(
                        k: '${h.symbol} · ${h.category.name} · ${h.range}',
                        v: '${_pointCount(h.payload)} 点 · ${_age(h.fetchedAt)}',
                      ),
                ],
              ),
              const SizedBox(height: BeeSpacing.md),
              _SectionCard(
                title: 'FX rates cache (${r.fxRates.length})',
                children: [
                  if (r.fxRates.isEmpty)
                    const _MutedText('未命中任何汇率表 cache')
                  else
                    for (final f in r.fxRates)
                      _KvRow(
                        k: 'base=${f.base}',
                        v: '${_rateCount(f.payload)} 币种 · ${_age(f.fetchedAt)}',
                      ),
                ],
              ),
              const SizedBox(height: BeeSpacing.md),
              _SectionCard(
                title: 'Trend series cache (${r.trends.length})',
                children: [
                  if (r.trends.isEmpty)
                    const _MutedText('未命中任何趋势曲线 cache')
                  else
                    for (final t in r.trends)
                      _KvRow(
                        k: '${t.range} · base=${t.baseCurrency}',
                        v: '${_pointsInList(t.payload)} 点 · ${_age(t.fetchedAt)}',
                      ),
                ],
              ),
              const SizedBox(height: BeeSpacing.md),
              _SectionCard(
                title: 'FX history cache (${r.fxHistory.length})',
                children: [
                  if (r.fxHistory.isEmpty)
                    const _MutedText('未命中任何汇率历史 cache')
                  else
                    for (final h in r.fxHistory)
                      _KvRow(
                        k: '${h.base}→${h.target} · ${h.range}',
                        v: '${_pointCount(h.payload)} 点 · ${_age(h.fetchedAt)}',
                      ),
                ],
              ),
              const SizedBox(height: BeeSpacing.lg),
              BeeButton(
                label: '清空所有 cache',
                icon: Icons.delete_sweep_outlined,
                fullWidth: true,
                variant: BeeButtonVariant.secondary,
                onPressed: _clearAll,
              ),
              const SizedBox(height: BeeSpacing.xl),
            ],
          );
        },
      ),
    );
  }
}

class _CacheReport {
  final List<Asset> assets;
  final List<PriceCache> quotes;
  final List<HistoryCache> history;
  final List<FxRatesCache> fxRates;
  final List<FxHistoryCache> fxHistory;
  final List<TrendSeriesCache> trends;
  const _CacheReport({
    required this.assets,
    required this.quotes,
    required this.history,
    required this.fxRates,
    required this.fxHistory,
    required this.trends,
  });
}

Future<_CacheReport> _loadAll(WidgetRef ref) async {
  final db = ref.read(appDatabaseProvider);
  final assets = await db.select(db.assets).get();
  final quotes = await db.select(db.priceCaches).get();
  final history = await ref.read(historyCacheRepositoryProvider).readAll();
  final fxRates = await ref.read(fxRatesCacheRepositoryProvider).readAll();
  final fxHistory = await ref.read(fxHistoryCacheRepositoryProvider).readAll();
  final trends = await ref.read(trendSeriesCacheRepositoryProvider).readAll();
  return _CacheReport(
    assets: assets,
    quotes: quotes,
    history: history,
    fxRates: fxRates,
    fxHistory: fxHistory,
    trends: trends,
  );
}

String _age(DateTime t) {
  final d = DateTime.now().difference(t);
  if (d.inSeconds < 60) return '${d.inSeconds}s 前';
  if (d.inMinutes < 60) return '${d.inMinutes}m 前';
  if (d.inHours < 24) return '${d.inHours}h 前';
  return '${d.inDays}d 前';
}

int _pointCount(String payload) {
  final raw = jsonDecode(payload);
  return raw is List ? raw.length : 0;
}

int _rateCount(String payload) {
  final raw = jsonDecode(payload);
  return raw is Map ? raw.length : 0;
}

int _pointsInList(String payload) {
  final raw = jsonDecode(payload);
  return raw is List ? raw.length : 0;
}

class _SectionCard extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _SectionCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    final colors = context.beeColors;
    return BeeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: BeeSpacing.sm),
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: colors.ink,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
          ...children,
        ],
      ),
    );
  }
}

class _KvRow extends StatelessWidget {
  final String k;
  final String v;
  const _KvRow({required this.k, required this.v});

  @override
  Widget build(BuildContext context) {
    final colors = context.beeColors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            k,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colors.ink,
                  fontFamily: 'monospace',
                ),
          ),
          Text(
            v,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.ink3,
                  fontFamily: 'monospace',
                ),
          ),
        ],
      ),
    );
  }
}

class _MutedText extends StatelessWidget {
  final String text;
  const _MutedText(this.text);
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: context.beeColors.ink4,
              fontStyle: FontStyle.italic,
            ),
      ),
    );
  }
}
