// AllocationTargetRepository —— 资产配置目标 CRUD。
//
// 7 个 AssetCategory 各一条；onUpgrade 时 seed 默认值。upsert 覆盖；
// resetToDefault 清空回默认。

import '../../core/enums/asset_category.dart';
import '../database.dart';

/// MVP 默认目标百分比（合 100）。onUpgrade seed 用。
const Map<AssetCategory, int> kDefaultAllocationTargets = {
  AssetCategory.stock: 40,
  AssetCategory.etf: 15,
  AssetCategory.fund: 15,
  AssetCategory.crypto: 10,
  AssetCategory.commodity: 5,
  AssetCategory.cash: 10,
  AssetCategory.other: 5,
};

class AllocationTargetRepository {
  AllocationTargetRepository(this._db);
  final AppDatabase _db;

  Stream<Map<AssetCategory, int>> watchAll() {
    return _db.select(_db.allocationTargets).watch().map((rows) {
      return {for (final r in rows) r.category: r.percentage};
    });
  }

  Future<Map<AssetCategory, int>> readAll() async {
    final rows = await _db.select(_db.allocationTargets).get();
    return {for (final r in rows) r.category: r.percentage};
  }

  Future<void> upsert(AssetCategory category, int percentage) async {
    final clamped = percentage.clamp(0, 100);
    await _db.into(_db.allocationTargets).insertOnConflictUpdate(
          AllocationTargetsCompanion.insert(
            category: category,
            percentage: clamped,
            updatedAt: DateTime.now(),
          ),
        );
  }

  /// 批量 upsert（编辑页一次性保存 7 类）。事务包裹。
  Future<void> upsertAll(Map<AssetCategory, int> targets) async {
    await _db.transaction(() async {
      for (final entry in targets.entries) {
        await upsert(entry.key, entry.value);
      }
    });
  }

  /// 清空 + 重新 seed 默认值。
  Future<void> resetToDefault() async {
    await _db.transaction(() async {
      await _db.delete(_db.allocationTargets).go();
      for (final entry in kDefaultAllocationTargets.entries) {
        await upsert(entry.key, entry.value);
      }
    });
  }

  /// 首次创建表后的 seed（onUpgrade / onCreate 调）。
  Future<void> seedDefaults() async {
    final exists = await readAll();
    if (exists.isNotEmpty) return; // 已有数据不重复 seed
    for (final entry in kDefaultAllocationTargets.entries) {
      await upsert(entry.key, entry.value);
    }
  }
}
