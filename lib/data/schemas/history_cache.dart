// Drift 表：历史 K 线本地缓存。
// 每个 (symbol, category, range) 一行；payload 是 JSON 序列化的 HistoryPoint 列表。
// TTL 由 Repository / Provider 层判断（SWR：cache 立即返回，后台拉新写回）。

import 'package:drift/drift.dart';

import '../../core/enums/asset_category.dart';

class HistoryCaches extends Table {
  TextColumn get symbol => text()();
  TextColumn get category => textEnum<AssetCategory>()();
  TextColumn get range => text()(); // m1/m3/m6/y1/y2/y5/all (HistoryRange.name)

  /// JSON: [{"t": <ms>, "c": <close>}, ...]
  TextColumn get payload => text()();
  DateTimeColumn get fetchedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {symbol, category, range};
}
