// FxRatesCacheRepository —— 持久化当前汇率表缓存（每个 base 一行）。
// TTL 6h 由 Provider 层判定:超时 cache 不算 fresh,等网络;cache 命中则
// 立即返回 + 后台 SWR 刷新。

import 'dart:convert';

import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart';

import '../../services/price/price_models.dart';
import '../database.dart';

class FxRatesCacheRepository {
  FxRatesCacheRepository(this._db);
  final AppDatabase _db;

  static const Duration ttl = Duration(hours: 6);

  Future<FxRates?> find(String base) async {
    final row = await findRow(base);
    if (row == null) return null;
    return _decode(row);
  }

  Future<FxRatesCache?> findRow(String base) {
    final q = _db.select(_db.fxRatesCaches)
      ..where((r) => r.base.equals(base.toUpperCase()))
      ..limit(1);
    return q.getSingleOrNull();
  }

  bool isFresh(FxRatesCache row, {DateTime? now}) {
    final t = now ?? DateTime.now();
    return t.difference(row.fetchedAt) < ttl;
  }

  Future<void> upsert(FxRates rates) async {
    final companion = FxRatesCachesCompanion.insert(
      base: rates.base.toUpperCase(),
      payload: _encode(rates.rates),
      fetchedAt: rates.fetchedAt,
    );
    await _db.into(_db.fxRatesCaches).insert(
          companion,
          mode: InsertMode.insertOrReplace,
        );
  }

  Future<List<FxRatesCache>> readAll() {
    return (_db.select(_db.fxRatesCaches)
          ..orderBy([(r) => OrderingTerm.desc(r.fetchedAt)]))
        .get();
  }

  Future<int> count() async {
    final c = _db.fxRatesCaches.base.count();
    final q = _db.selectOnly(_db.fxRatesCaches)..addColumns([c]);
    final row = await q.getSingle();
    return row.read(c) ?? 0;
  }

  Future<int> clearAll() => _db.delete(_db.fxRatesCaches).go();

  static String _encode(Map<String, Decimal> rates) {
    return jsonEncode(rates.map((k, v) => MapEntry(k, v.toString())));
  }

  static FxRates _decode(FxRatesCache row) {
    final raw = jsonDecode(row.payload);
    final rates = <String, Decimal>{};
    if (raw is Map) {
      for (final e in raw.entries) {
        final v = e.value;
        if (v is String) {
          final d = Decimal.tryParse(v);
          if (d != null && d > Decimal.zero) rates[e.key.toString()] = d;
        }
      }
    }
    return FxRates(
      base: row.base,
      rates: rates,
      fetchedAt: row.fetchedAt,
    );
  }
}
