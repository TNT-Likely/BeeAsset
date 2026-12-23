// PriceCacheRepository —— 行情本地缓存，24h TTL。
// PriceService 的底层；UI 不直接调。

import 'package:drift/drift.dart';

import '../../core/enums/asset_category.dart';
import '../../core/enums/price_source.dart';
import '../database.dart';

class PriceCacheRepository {
  PriceCacheRepository(this._db);
  final AppDatabase _db;

  static const Duration ttl = Duration(hours: 24);

  /// 读取指定 symbol × category 的最新缓存（不判断是否过期；判断交给 PriceService）。
  Future<PriceCache?> find(String symbol, AssetCategory category) {
    final q = _db.select(_db.priceCaches)
      ..where(
        (p) => p.symbol.equals(symbol) & p.category.equalsValue(category),
      )
      ..limit(1);
    return q.getSingleOrNull();
  }

  /// 判断一条缓存是否新鲜（fetchedAt 距今 < ttl）。
  bool isFresh(PriceCache cache, {DateTime? now}) {
    final t = now ?? DateTime.now();
    return t.difference(cache.fetchedAt) < ttl;
  }

  /// Upsert：存在则更新，不存在则插入。
  /// symbol × category 组合唯一（见 schema 的 uniqueKeys），Drift 的
  /// `insertOnConflictUpdate` 默认走主键冲突，对 unique key 失效，所以这里显式传
  /// `DoUpdate` + `target`。
  Future<void> upsert({
    required String symbol,
    required AssetCategory category,
    required String price,
    required String currency,
    required PriceSource source,
    String? dayChangePercent,
    DateTime? fetchedAt,
  }) async {
    final now = fetchedAt ?? DateTime.now();
    final companion = PriceCachesCompanion.insert(
      symbol: symbol,
      category: category,
      price: price,
      currency: currency,
      source: source,
      dayChangePercent: Value(dayChangePercent),
      fetchedAt: now,
    );
    await _db.into(_db.priceCaches).insert(
          companion,
          onConflict: DoUpdate(
            (_) => companion,
            target: [_db.priceCaches.symbol, _db.priceCaches.category],
          ),
        );
  }

  /// 清理所有过期缓存。可在 app 启动或下拉刷新时调用。
  Future<int> purgeExpired({DateTime? now}) async {
    final cutoff = (now ?? DateTime.now()).subtract(ttl);
    return (_db.delete(_db.priceCaches)
          ..where((p) => p.fetchedAt.isSmallerThanValue(cutoff)))
        .go();
  }

  /// 清空全部（测试或用户主动重置用）。
  Future<int> clear() => _db.delete(_db.priceCaches).go();

  /// 删某个 (symbol, category) 的 quote cache —— asset 被用户删除后的清理。
  Future<int> deleteForSymbol(String symbol, AssetCategory category) {
    return (_db.delete(_db.priceCaches)
          ..where(
            (p) => p.symbol.equals(symbol) & p.category.equalsValue(category),
          ))
        .go();
  }
}
