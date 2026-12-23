// NotificationRepository：upsert 合并语义 + 条数/冷却查询。

import 'package:beeassets/core/constants/notification_kinds.dart';
import 'package:beeassets/data/database.dart';
import 'package:beeassets/data/repositories/notification_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late NotificationRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = NotificationRepository(db);
  });
  tearDown(() => db.close());

  test('upsert 只覆盖传入字段，其余保留', () async {
    await repo.upsert(NotificationKind.dailySummary, enabled: true);
    await repo.upsert(NotificationKind.dailySummary, timeOfDay: '09:30');

    final rows = await repo.readSettings();
    final daily =
        rows.firstWhere((r) => r.kind == NotificationKind.dailySummary);
    expect(daily.enabled, isTrue); // 第二次没传 enabled，应保留 true
    expect(daily.timeOfDay, '09:30');
  });

  test('countFiredSince 只数指定类型 + 时间窗内', () async {
    await repo.logFired(kind: NotificationKind.moveAlert, ref: 'A');
    await repo.logFired(kind: NotificationKind.moveAlert, ref: 'B');
    await repo.logFired(kind: NotificationKind.dailySummary);

    final since = DateTime.now().subtract(const Duration(minutes: 1));
    expect(await repo.countFiredSince(NotificationKind.moveAlert, since), 2);
    expect(
      await repo.countFiredSince(
        NotificationKind.moveAlert,
        DateTime.now().add(const Duration(minutes: 1)),
      ),
      0,
    );
  });

  test('lastFiredAtFor 返回该资产最近一次时间', () async {
    await repo.logFired(kind: NotificationKind.moveAlert, ref: 'AAPL');
    final at = await repo.lastFiredAtFor(NotificationKind.moveAlert, 'AAPL');
    expect(at, isNotNull);
    expect(
      await repo.lastFiredAtFor(NotificationKind.moveAlert, 'NONE'),
      isNull,
    );
  });
}
