// HistoryCacheRepository —— 持久化历史 K 线缓存。
// SWR 模型:Provider 命中即用,后台拉新写回,不主动 invalidate。
//
// payload 编码:JSON 列表 [{"t": <ms>, "c": <close>}, ...]
// fetchedAt 由 Provider 层判断 staleness（默认无硬 TTL，SWR 拉到新数据再覆盖）。

import 'dart:convert';

import 'package:drift/drift.dart';

import '../../core/enums/asset_category.dart';
import '../../services/price/price_models.dart';
import '../database.dart';

class HistoryCacheRepository {
  HistoryCacheRepository(this._db);
  final AppDatabase _db;

  Future<List<HistoryPoint>?> find({
    required String symbol,
    required AssetCategory category,
    required HistoryRange range,
  }) async {
    final q = _db.select(_db.historyCaches)
      ..where(
        (h) =>
            h.symbol.equals(symbol) &
            h.category.equalsValue(category) &
            h.range.equals(range.name),
      )
      ..limit(1);
    final row = await q.getSingleOrNull();
    if (row == null) return null;
    return _decode(row.payload);
  }

  Future<HistoryCache?> findRow({
    required String symbol,
    required AssetCategory category,
    required HistoryRange range,
  }) {
    final q = _db.select(_db.historyCaches)
      ..where(
        (h) =>
            h.symbol.equals(symbol) &
            h.category.equalsValue(category) &
            h.range.equals(range.name),
      )
      ..limit(1);
    return q.getSingleOrNull();
  }

  Future<void> upsert({
    required String symbol,
    required AssetCategory category,
    required HistoryRange range,
    required List<HistoryPoint> points,
    DateTime? fetchedAt,
  }) async {
    final companion = HistoryCachesCompanion.insert(
      symbol: symbol,
      category: category,
      range: range.name,
      payload: _encode(points),
      fetchedAt: fetchedAt ?? DateTime.now(),
    );
    await _db.into(_db.historyCaches).insert(
          companion,
          mode: InsertMode.insertOrReplace,
        );
  }

  Future<List<HistoryCache>> readAll() {
    return (_db.select(_db.historyCaches)
          ..orderBy([(h) => OrderingTerm.desc(h.fetchedAt)]))
        .get();
  }

  Future<int> count() async {
    final c = _db.historyCaches.symbol.count();
    final q = _db.selectOnly(_db.historyCaches)..addColumns([c]);
    final row = await q.getSingle();
    return row.read(c) ?? 0;
  }

  Future<int> clearAll() => _db.delete(_db.historyCaches).go();

  /// 删某个 (symbol, category) 的所有 range 历史 cache —— asset 删除后清理。
  Future<int> deleteForSymbol(String symbol, AssetCategory category) {
    return (_db.delete(_db.historyCaches)
          ..where(
            (h) => h.symbol.equals(symbol) & h.category.equalsValue(category),
          ))
        .go();
  }

  static String _encode(List<HistoryPoint> points) {
    return jsonEncode([
      for (final p in points)
        {'t': p.time.millisecondsSinceEpoch, 'c': p.close},
    ]);
  }

  static List<HistoryPoint> _decode(String payload) {
    final raw = jsonDecode(payload);
    if (raw is! List) return const [];
    final out = <HistoryPoint>[];
    for (final item in raw) {
      if (item is! Map) continue;
      final t = item['t'];
      final c = item['c'];
      if (t is! num || c is! num) continue;
      out.add(
        HistoryPoint(
          time: DateTime.fromMillisecondsSinceEpoch(t.toInt()),
          close: c.toDouble(),
        ),
      );
    }
    return out;
  }
}
