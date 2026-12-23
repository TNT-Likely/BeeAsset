// Drift 表：base→target 历史汇率本地缓存。
// 每个 (base, target, range) 一行；payload 是 JSON 序列化的 HistoryPoint 列表。

import 'package:drift/drift.dart';

class FxHistoryCaches extends Table {
  TextColumn get base => text().withLength(min: 3, max: 8)();
  TextColumn get target => text().withLength(min: 3, max: 8)();
  TextColumn get range => text()(); // HistoryRange.name

  /// JSON: [{"t": <ms>, "c": <close>}, ...]
  TextColumn get payload => text()();
  DateTimeColumn get fetchedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {base, target, range};
}
