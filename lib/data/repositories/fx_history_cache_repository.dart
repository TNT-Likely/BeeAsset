// FxHistoryCacheRepository —— 持久化 base→target 汇率历史缓存。

import 'dart:convert';

import 'package:drift/drift.dart';

import '../../services/price/price_models.dart';
import '../database.dart';

class FxHistoryCacheRepository {
  FxHistoryCacheRepository(this._db);
  final AppDatabase _db;

  Future<List<HistoryPoint>?> find({
    required String base,
    required String target,
    required HistoryRange range,
  }) async {
    final q = _db.select(_db.fxHistoryCaches)
      ..where(
        (h) =>
            h.base.equals(base.toUpperCase()) &
            h.target.equals(target.toUpperCase()) &
            h.range.equals(range.name),
      )
      ..limit(1);
    final row = await q.getSingleOrNull();
    if (row == null) return null;
    return _decode(row.payload);
  }

  Future<FxHistoryCache?> findRow({
    required String base,
    required String target,
    required HistoryRange range,
  }) {
    final q = _db.select(_db.fxHistoryCaches)
      ..where(
        (h) =>
            h.base.equals(base.toUpperCase()) &
            h.target.equals(target.toUpperCase()) &
            h.range.equals(range.name),
      )
      ..limit(1);
    return q.getSingleOrNull();
  }

  Future<void> upsert({
    required String base,
    required String target,
    required HistoryRange range,
    required List<HistoryPoint> points,
    DateTime? fetchedAt,
  }) async {
    final companion = FxHistoryCachesCompanion.insert(
      base: base.toUpperCase(),
      target: target.toUpperCase(),
      range: range.name,
      payload: _encode(points),
      fetchedAt: fetchedAt ?? DateTime.now(),
    );
    await _db.into(_db.fxHistoryCaches).insert(
          companion,
          mode: InsertMode.insertOrReplace,
        );
  }

  Future<List<FxHistoryCache>> readAll() {
    return (_db.select(_db.fxHistoryCaches)
          ..orderBy([(h) => OrderingTerm.desc(h.fetchedAt)]))
        .get();
  }

  Future<int> count() async {
    final c = _db.fxHistoryCaches.base.count();
    final q = _db.selectOnly(_db.fxHistoryCaches)..addColumns([c]);
    final row = await q.getSingle();
    return row.read(c) ?? 0;
  }

  Future<int> clearAll() => _db.delete(_db.fxHistoryCaches).go();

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
