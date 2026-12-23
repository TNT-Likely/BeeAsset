// TrendSeriesCacheRepository —— Dashboard 趋势曲线 cache。
// (range, baseCurrency) 一行;UI 冷启动用它秒渲染,后台再写新值。

import 'dart:convert';

import 'package:drift/drift.dart';

import '../../core/finance/range_mapping.dart';
import '../database.dart';

class TrendSeriesCacheRepository {
  TrendSeriesCacheRepository(this._db);
  final AppDatabase _db;

  Future<List<double>?> find({
    required DashboardRange range,
    required String baseCurrency,
  }) async {
    final row = await findRow(range: range, baseCurrency: baseCurrency);
    if (row == null) return null;
    return _decode(row.payload);
  }

  Future<TrendSeriesCache?> findRow({
    required DashboardRange range,
    required String baseCurrency,
  }) {
    final q = _db.select(_db.trendSeriesCaches)
      ..where(
        (t) =>
            t.range.equals(range.name) &
            t.baseCurrency.equals(baseCurrency.toUpperCase()),
      )
      ..limit(1);
    return q.getSingleOrNull();
  }

  Future<void> upsert({
    required DashboardRange range,
    required String baseCurrency,
    required List<double> series,
    DateTime? fetchedAt,
  }) async {
    final companion = TrendSeriesCachesCompanion.insert(
      range: range.name,
      baseCurrency: baseCurrency.toUpperCase(),
      payload: jsonEncode(series),
      fetchedAt: fetchedAt ?? DateTime.now(),
    );
    await _db.into(_db.trendSeriesCaches).insert(
          companion,
          mode: InsertMode.insertOrReplace,
        );
  }

  Future<List<TrendSeriesCache>> readAll() {
    return (_db.select(_db.trendSeriesCaches)
          ..orderBy([(t) => OrderingTerm.desc(t.fetchedAt)]))
        .get();
  }

  Future<int> clearAll() => _db.delete(_db.trendSeriesCaches).go();

  static List<double> _decode(String payload) {
    final raw = jsonDecode(payload);
    if (raw is! List) return const [];
    final out = <double>[];
    for (final v in raw) {
      if (v is num) out.add(v.toDouble());
    }
    return out;
  }
}
