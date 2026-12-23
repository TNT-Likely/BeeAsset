// Drift 表：当前汇率表本地缓存（每个 base 一行）。
// payload 是 JSON 序列化的 {ccy: rateStr}；TTL 6h，由 Provider 判定。

import 'package:drift/drift.dart';

class FxRatesCaches extends Table {
  TextColumn get base => text().withLength(min: 3, max: 8)();

  /// JSON: {"USD": "0.139", "JPY": "21.5", ...}（rate 用 string 保精度）
  TextColumn get payload => text()();
  DateTimeColumn get fetchedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {base};
}
