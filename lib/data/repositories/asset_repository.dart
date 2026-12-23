// AssetRepository —— Asset 表的 CRUD 封装。
// UI 层（Notifier / Page）**禁止**直接调 `db.select(...)`，必须走 Repository。

import 'package:drift/drift.dart';

import '../../core/enums/asset_category.dart';
import '../database.dart';

class AssetRepository {
  AssetRepository(this._db);
  final AppDatabase _db;

  /// 响应式：watch 全部 assets。
  Stream<List<Asset>> watchAll() {
    return _db.select(_db.assets).watch();
  }

  /// 一次性读全部 assets（后台 isolate 波动检测用）。
  Future<List<Asset>> readAll() {
    return _db.select(_db.assets).get();
  }

  /// 响应式：watch 单条（按 id）。
  Stream<Asset?> watchById(int id) {
    final q = _db.select(_db.assets)..where((a) => a.id.equals(id));
    return q.watchSingleOrNull();
  }

  Future<Asset?> findById(int id) {
    final q = _db.select(_db.assets)..where((a) => a.id.equals(id));
    return q.getSingleOrNull();
  }

  Future<Asset?> findBySymbolCategory(String symbol, AssetCategory category) {
    final q = _db.select(_db.assets)
      ..where(
        (a) => a.symbol.equals(symbol) & a.category.equalsValue(category),
      );
    return q.getSingleOrNull();
  }

  Future<int> count() {
    final q = _db.selectOnly(_db.assets)..addColumns([_db.assets.id.count()]);
    return q.map((row) => row.read(_db.assets.id.count()) ?? 0).getSingle();
  }

  /// 插入 — 成功返回生成的 id；symbol+category 冲突时抛错。
  Future<int> insert({
    required String symbol,
    required String displayName,
    required AssetCategory category,
    required String quantity,
    required String costPrice,
    required String currency,
    String? manualPrice,
    String? notes,
  }) {
    final now = DateTime.now();
    return _db.into(_db.assets).insert(
          AssetsCompanion.insert(
            symbol: symbol,
            displayName: displayName,
            category: category,
            quantity: quantity,
            costPrice: costPrice,
            currency: currency,
            manualPrice: Value(manualPrice),
            notes: Value(notes),
            createdAt: now,
            updatedAt: now,
          ),
        );
  }

  /// 更新 — 返回受影响行数；总是刷新 updatedAt。
  Future<int> update(Asset asset) async {
    final updated = asset.copyWith(updatedAt: DateTime.now());
    final query = _db.update(_db.assets)..where((a) => a.id.equals(asset.id));
    return query.write(
      AssetsCompanion(
        symbol: Value(updated.symbol),
        displayName: Value(updated.displayName),
        category: Value(updated.category),
        quantity: Value(updated.quantity),
        costPrice: Value(updated.costPrice),
        manualPrice: Value(updated.manualPrice),
        currency: Value(updated.currency),
        notes: Value(updated.notes),
        updatedAt: Value(updated.updatedAt),
      ),
    );
  }

  Future<int> delete(int id) {
    return (_db.delete(_db.assets)..where((a) => a.id.equals(id))).go();
  }
}
