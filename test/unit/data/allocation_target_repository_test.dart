// AllocationTargetRepository 单测 —— 7 类目 upsert / readAll /
// resetToDefault / seedDefaults。

import 'package:beeassets/core/enums/asset_category.dart';
import 'package:beeassets/data/database.dart';
import 'package:beeassets/data/repositories/allocation_target_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late AllocationTargetRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = AllocationTargetRepository(db);
  });

  tearDown(() async => db.close());

  test('onCreate 自动 seed 7 类默认值', () async {
    final all = await repo.readAll();
    expect(all.length, 7);
    expect(all[AssetCategory.stock], 40);
    expect(all[AssetCategory.cash], 10);
  });

  test('upsert 同类覆盖（不重复）', () async {
    await repo.upsert(AssetCategory.stock, 60);
    final all = await repo.readAll();
    expect(all[AssetCategory.stock], 60);
    expect(all.length, 7); // 还是 7 类
  });

  test('upsert clamp 0-100', () async {
    await repo.upsert(AssetCategory.stock, 150);
    expect((await repo.readAll())[AssetCategory.stock], 100);
    await repo.upsert(AssetCategory.stock, -10);
    expect((await repo.readAll())[AssetCategory.stock], 0);
  });

  test('upsertAll 批量保存', () async {
    await repo.upsertAll({
      AssetCategory.stock: 50,
      AssetCategory.crypto: 30,
    });
    final all = await repo.readAll();
    expect(all[AssetCategory.stock], 50);
    expect(all[AssetCategory.crypto], 30);
    expect(all[AssetCategory.cash], 10); // 其他保持默认
  });

  test('resetToDefault 清空 + 重新 seed', () async {
    await repo.upsert(AssetCategory.stock, 99);
    expect((await repo.readAll())[AssetCategory.stock], 99);
    await repo.resetToDefault();
    expect((await repo.readAll())[AssetCategory.stock], 40);
  });

  test('seedDefaults 已有数据时不覆盖', () async {
    await repo.upsert(AssetCategory.stock, 99);
    await repo.seedDefaults();
    expect(
      (await repo.readAll())[AssetCategory.stock],
      99,
      reason: '已 seed 过的不应被默认值覆盖',
    );
  });

  test('watchAll 推数据流', () async {
    final stream = repo.watchAll();
    final first = await stream.first;
    expect(first.length, 7);
  });
}
