// 通知设置 + 已发记录的持久化。data 层：只依赖 database + core（不碰 services）。
// UI/引擎拿到的是原始行；聚合成 NotificationSettings 模型在 services 层做。

import 'package:drift/drift.dart';

import '../../core/constants/notification_kinds.dart';
import '../database.dart';

class NotificationRepository {
  NotificationRepository(this._db);

  final AppDatabase _db;

  // ── 设置：每类一行 ──

  Stream<List<NotificationSettingRow>> watchSettings() =>
      _db.select(_db.notificationSettingsTable).watch();

  Future<List<NotificationSettingRow>> readSettings() =>
      _db.select(_db.notificationSettingsTable).get();

  Future<NotificationSettingRow?> _rowFor(String kind) => (_db
          .select(_db.notificationSettingsTable)
        ..where((t) => t.kind.equals(kind)))
      .getSingleOrNull();

  /// upsert 某类设置，仅覆盖传入字段（其余保留现值）。
  Future<void> upsert(
    String kind, {
    bool? enabled,
    String? timeOfDay,
    String? configJson,
  }) async {
    final existing = await _rowFor(kind);
    await _db.into(_db.notificationSettingsTable).insertOnConflictUpdate(
          NotificationSettingsTableCompanion.insert(
            kind: kind,
            updatedAt: DateTime.now(),
            enabled: Value(enabled ?? existing?.enabled ?? false),
            timeOfDay: Value(timeOfDay ?? existing?.timeOfDay),
            configJson: Value(configJson ?? existing?.configJson),
          ),
        );
  }

  // ── 已发记录：去重 / 冷却 / 条数上限 ──

  Future<void> logFired({
    required String kind,
    String? ref,
    String? payloadSnapshot,
  }) =>
      _db.into(_db.notificationLogTable).insert(
            NotificationLogTableCompanion.insert(
              kind: kind,
              firedAt: DateTime.now(),
              ref: Value(ref),
              payloadSnapshot: Value(payloadSnapshot),
            ),
          );

  /// 某类通知在 [since] 之后发了几条（波动提醒每日条数上限用）。
  Future<int> countFiredSince(String kind, DateTime since) async {
    final count = _db.notificationLogTable.id.count();
    final q = _db.selectOnly(_db.notificationLogTable)
      ..addColumns([count])
      ..where(
        _db.notificationLogTable.kind.equals(kind) &
            _db.notificationLogTable.firedAt.isBiggerOrEqualValue(since),
      );
    final row = await q.getSingle();
    return row.read(count) ?? 0;
  }

  /// 某资产上次波动提醒时间（冷却判断）。
  Future<DateTime?> lastFiredAtFor(String kind, String ref) async {
    final row = await (_db.select(_db.notificationLogTable)
          ..where((t) => t.kind.equals(kind) & t.ref.equals(ref))
          ..orderBy([(t) => OrderingTerm.desc(t.firedAt)])
          ..limit(1))
        .getSingleOrNull();
    return row?.firedAt;
  }

  /// 清理过期日志（保留最近 [keepDays] 天），避免无限增长。
  Future<void> pruneOlderThan(DateTime cutoff) => (_db.delete(
        _db.notificationLogTable,
      )..where((t) => t.firedAt.isSmallerThanValue(cutoff)))
          .go();

  /// MVP 未编辑阈值/条数/冷却，全用默认；保留 kind 常量以备 P1 校验。
  static const kinds = NotificationKind.all;
}
