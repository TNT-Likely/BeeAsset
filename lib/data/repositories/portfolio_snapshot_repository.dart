// PortfolioSnapshotRepository —— 每日组合快照 CRUD。
//
// 写入策略：upsertToday() 当天已存在则覆盖，保证一天最多一条。
// 读取策略：readSince(since) 拉指定日期之后的所有快照（按 date 升序）。

import 'package:drift/drift.dart';

import '../database.dart';

class PortfolioSnapshotRepository {
  PortfolioSnapshotRepository(this._db);
  final AppDatabase _db;

  /// 截断到 00:00 本地时间，作为日期主键。
  static DateTime _truncateToDay(DateTime dt) =>
      DateTime(dt.year, dt.month, dt.day);

  /// 检查今天是否已有快照（避免每次启动重复写）。
  Future<bool> hasSnapshotForToday() async {
    final today = _truncateToDay(DateTime.now());
    final q = _db.select(_db.portfolioSnapshots)
      ..where((s) => s.date.equals(today))
      ..limit(1);
    final rows = await q.get();
    return rows.isNotEmpty;
  }

  /// 写一条今日快照（已存在则覆盖）。
  ///
  /// 用 onConflict target=[date] 让 SQLite 在 date unique 冲突时走 DO UPDATE
  /// 而非默认的 ON CONFLICT(id)（auto-increment id 永远不冲突，反而落入 unique
  /// 失败）。
  Future<void> upsertToday({
    required String totalValue,
    required String totalCost,
    required String baseCurrency,
    required int holdingCount,
    DateTime? date,
  }) async {
    final day = _truncateToDay(date ?? DateTime.now());
    final companion = PortfolioSnapshotsCompanion.insert(
      date: day,
      totalValue: totalValue,
      totalCost: totalCost,
      baseCurrency: baseCurrency,
      holdingCount: holdingCount,
    );
    await _db.into(_db.portfolioSnapshots).insert(
          companion,
          onConflict: DoUpdate(
            (_) => companion,
            target: [_db.portfolioSnapshots.date],
          ),
        );
  }

  /// 读取从指定日期开始的所有快照（按 date 升序，UI 直接画线）。
  Future<List<PortfolioSnapshot>> readSince(DateTime since) async {
    final cutoff = _truncateToDay(since);
    final q = _db.select(_db.portfolioSnapshots)
      ..where((s) => s.date.isBiggerOrEqualValue(cutoff))
      ..orderBy([(s) => OrderingTerm.asc(s.date)]);
    return q.get();
  }

  /// 读取所有快照（导出 / 调试用）。
  Future<List<PortfolioSnapshot>> readAll() async {
    final q = _db.select(_db.portfolioSnapshots)
      ..orderBy([(s) => OrderingTerm.asc(s.date)]);
    return q.get();
  }

  /// 监听快照变化（trend chart 实时刷新）。
  Stream<List<PortfolioSnapshot>> watchAll() {
    final q = _db.select(_db.portfolioSnapshots)
      ..orderBy([(s) => OrderingTerm.asc(s.date)]);
    return q.watch();
  }

  /// 清空所有（备份恢复 / 调试用）。
  Future<int> clearAll() {
    return _db.delete(_db.portfolioSnapshots).go();
  }

  Future<int> count() async {
    final exp = _db.portfolioSnapshots.id.count();
    final query = _db.selectOnly(_db.portfolioSnapshots)..addColumns([exp]);
    final row = await query.getSingle();
    return row.read(exp) ?? 0;
  }
}
