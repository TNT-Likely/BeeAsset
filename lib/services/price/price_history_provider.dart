// 按 (symbol, category, range) 缓存的历史收盘点 provider。
//
// SWR(Stale-While-Revalidate)模式:
//   1. 先查 Drift 持久化 cache(history_cache 表)。命中即立即 yield → 冷启动
//      秒出图,首屏不阻塞网络。
//   2. 命中后**后台 fire-and-forget** 拉新数据,成功则 upsert 回 cache。
//      **不**主动 invalidate provider:避免 chart 反复闪烁;新数据下次冷启动
//      生效。
//   3. 未命中(全新 symbol/range)→ 等网络,成功后写 cache + 返回。
//
// keepAlive:整个 app 会话期间常驻。同一个 (symbol, category, range) 命中即秒出。

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/enums/asset_category.dart';
import '../../data/providers.dart';
import '../../data/repositories/fx_history_cache_repository.dart';
import '../../data/repositories/history_cache_repository.dart';
import 'price_models.dart';
import 'price_providers.dart';
import 'price_service.dart';

class HistoryKey {
  final String symbol;
  final AssetCategory category;
  final HistoryRange range;
  const HistoryKey(this.symbol, this.category, this.range);

  @override
  bool operator ==(Object other) =>
      other is HistoryKey &&
      other.symbol == symbol &&
      other.category == category &&
      other.range == range;

  @override
  int get hashCode => Object.hash(symbol, category, range);
}

final historyProvider =
    FutureProvider.autoDispose.family<List<HistoryPoint>, HistoryKey>(
  (ref, key) async {
    ref.keepAlive();
    final svc = ref.watch(priceServiceProvider);
    final cacheRepo = ref.watch(historyCacheRepositoryProvider);

    // SWR Tier 1: 持久化 cache 命中 → 立即返回 + 后台刷新写回
    final cached = await cacheRepo.find(
      symbol: key.symbol,
      category: key.category,
      range: key.range,
    );
    if (cached != null && cached.isNotEmpty) {
      _refreshHistoryInBackground(svc, cacheRepo, key);
      return cached;
    }

    // SWR Tier 2: 无 cache → 等网络,成功后写 cache
    try {
      final fresh = await svc.fetchHistory(
        symbol: key.symbol,
        category: key.category,
        range: key.range,
      );
      if (fresh.isNotEmpty) {
        await cacheRepo.upsert(
          symbol: key.symbol,
          category: key.category,
          range: key.range,
          points: fresh,
        );
      }
      return fresh;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[history] cold fetch failed ${key.symbol}/${key.range}: $e');
      }
      return const [];
    }
  },
);

void _refreshHistoryInBackground(
  PriceService svc,
  HistoryCacheRepository repo,
  HistoryKey key,
) {
  // fire-and-forget;失败静默,不影响 UI
  Future(() async {
    try {
      final fresh = await svc.fetchHistory(
        symbol: key.symbol,
        category: key.category,
        range: key.range,
      );
      if (fresh.isNotEmpty) {
        await repo.upsert(
          symbol: key.symbol,
          category: key.category,
          range: key.range,
          points: fresh,
        );
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[history] bg refresh failed ${key.symbol}/${key.range}: $e');
      }
    }
  });
}

class FxHistoryKey {
  final String base;
  final String target;
  final HistoryRange range;
  const FxHistoryKey(this.base, this.target, this.range);

  @override
  bool operator ==(Object other) =>
      other is FxHistoryKey &&
      other.base == base &&
      other.target == target &&
      other.range == range;

  @override
  int get hashCode => Object.hash(base, target, range);
}

/// base → target 的历史汇率。同 historyProvider 的 SWR 模型。
final fxHistoryProvider =
    FutureProvider.autoDispose.family<List<HistoryPoint>, FxHistoryKey>(
  (ref, key) async {
    ref.keepAlive();
    final svc = ref.watch(priceServiceProvider);
    final cacheRepo = ref.watch(fxHistoryCacheRepositoryProvider);

    final cached = await cacheRepo.find(
      base: key.base,
      target: key.target,
      range: key.range,
    );
    if (cached != null && cached.isNotEmpty) {
      _refreshFxHistoryInBackground(svc, cacheRepo, key);
      return cached;
    }

    try {
      final fresh = await svc.fetchFxHistory(
        base: key.base,
        target: key.target,
        range: key.range,
      );
      if (fresh.isNotEmpty) {
        await cacheRepo.upsert(
          base: key.base,
          target: key.target,
          range: key.range,
          points: fresh,
        );
      }
      return fresh;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[fxHistory] cold fetch failed ${key.base}/${key.target}/${key.range}: $e');
      }
      return const [];
    }
  },
);

void _refreshFxHistoryInBackground(
  PriceService svc,
  FxHistoryCacheRepository repo,
  FxHistoryKey key,
) {
  Future(() async {
    try {
      final fresh = await svc.fetchFxHistory(
        base: key.base,
        target: key.target,
        range: key.range,
      );
      if (fresh.isNotEmpty) {
        await repo.upsert(
          base: key.base,
          target: key.target,
          range: key.range,
          points: fresh,
        );
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[fxHistory] bg refresh failed ${key.base}/${key.target}: $e');
      }
    }
  });
}
