// PortfolioSnapshotRepository 单测 —— 每日组合快照 CRUD。
//
// 覆盖：
//   - hasSnapshotForToday() 准确返回今天是否有
//   - upsertToday() 同一天重复调用 → 覆盖（不重复插入）
//   - readSince(date) 按 date 升序返回
//   - clearAll / count

import 'package:beeassets/data/database.dart';
import 'package:beeassets/data/repositories/portfolio_snapshot_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late PortfolioSnapshotRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = PortfolioSnapshotRepository(db);
  });

  tearDown(() async => db.close());

  group('hasSnapshotForToday', () {
    test('空库 → false', () async {
      expect(await repo.hasSnapshotForToday(), isFalse);
    });

    test('upsert 后 → true', () async {
      await repo.upsertToday(
        totalValue: '1000',
        totalCost: '900',
        baseCurrency: 'CNY',
        holdingCount: 1,
      );
      expect(await repo.hasSnapshotForToday(), isTrue);
    });

    test('昨天的 snapshot → 仍 false（只看今天）', () async {
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      await repo.upsertToday(
        totalValue: '500',
        totalCost: '500',
        baseCurrency: 'CNY',
        holdingCount: 1,
        date: yesterday,
      );
      expect(await repo.hasSnapshotForToday(), isFalse);
    });
  });

  group('upsertToday', () {
    test('同一天重复 → 覆盖不重复（count 仍 1）', () async {
      await repo.upsertToday(
        totalValue: '1000',
        totalCost: '900',
        baseCurrency: 'CNY',
        holdingCount: 1,
      );
      await repo.upsertToday(
        totalValue: '1100', // 不同值
        totalCost: '900',
        baseCurrency: 'CNY',
        holdingCount: 1,
      );
      expect(await repo.count(), 1);
      final all = await repo.readAll();
      expect(all.first.totalValue, '1100', reason: '应该是最新的值');
    });

    test('不同天 → 各一条', () async {
      final today = DateTime.now();
      final yesterday = today.subtract(const Duration(days: 1));
      await repo.upsertToday(
        totalValue: '500',
        totalCost: '500',
        baseCurrency: 'CNY',
        holdingCount: 1,
        date: yesterday,
      );
      await repo.upsertToday(
        totalValue: '1000',
        totalCost: '900',
        baseCurrency: 'CNY',
        holdingCount: 1,
        date: today,
      );
      expect(await repo.count(), 2);
    });

    test('日期截断到 00:00（同一天不同时刻仍只一条）', () async {
      final morning = DateTime(2026, 4, 26, 10, 30);
      final evening = DateTime(2026, 4, 26, 22, 45);
      await repo.upsertToday(
        totalValue: '1000',
        totalCost: '900',
        baseCurrency: 'CNY',
        holdingCount: 1,
        date: morning,
      );
      await repo.upsertToday(
        totalValue: '1100',
        totalCost: '900',
        baseCurrency: 'CNY',
        holdingCount: 1,
        date: evening,
      );
      expect(await repo.count(), 1);
    });
  });

  group('readSince', () {
    test('返回 cutoff 之后的所有快照（按 date 升序）', () async {
      final today = DateTime.now();
      for (var i = 0; i < 5; i++) {
        await repo.upsertToday(
          totalValue: (1000 + i * 100).toString(),
          totalCost: '900',
          baseCurrency: 'CNY',
          holdingCount: 1,
          date: today.subtract(Duration(days: 4 - i)),
        );
      }
      final last3 =
          await repo.readSince(today.subtract(const Duration(days: 2)));
      expect(last3.length, 3);
      // 最早的应该是 cutoff 那天
      expect(last3.first.date.isBefore(last3.last.date), isTrue);
    });

    test('cutoff 早于所有数据 → 全返', () async {
      await repo.upsertToday(
        totalValue: '500',
        totalCost: '500',
        baseCurrency: 'CNY',
        holdingCount: 1,
      );
      final all = await repo.readSince(DateTime(2000));
      expect(all.length, 1);
    });
  });

  group('clearAll', () {
    test('清掉所有', () async {
      await repo.upsertToday(
        totalValue: '1000',
        totalCost: '900',
        baseCurrency: 'CNY',
        holdingCount: 1,
      );
      expect(await repo.count(), 1);
      await repo.clearAll();
      expect(await repo.count(), 0);
    });
  });
}
