// Drift 表：行情缓存。24h TTL 由 Repository 层强制。

import 'package:drift/drift.dart';

import '../../core/enums/asset_category.dart';
import '../../core/enums/price_source.dart';

class PriceCaches extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get symbol => text()();
  TextColumn get category => textEnum<AssetCategory>()();

  TextColumn get price => text()(); // Decimal
  TextColumn get currency => text().withLength(min: 3, max: 8)();
  TextColumn get dayChangePercent => text().nullable()(); // Decimal

  DateTimeColumn get fetchedAt => dateTime()(); // TTL 判据
  TextColumn get source => textEnum<PriceSource>()();

  /// symbol × category 唯一（更新而非追加）。
  @override
  List<Set<Column>> get uniqueKeys => [
        {symbol, category},
      ];
}
