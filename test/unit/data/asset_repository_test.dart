// AssetRepository 单测。用 Drift 的 NativeDatabase.memory() in-memory DB。

import 'package:beeassets/core/enums/asset_category.dart';
import 'package:beeassets/data/database.dart';
import 'package:beeassets/data/repositories/asset_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late AssetRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = AssetRepository(db);
  });

  tearDown(() async => db.close());

  Future<int> insertSample({
    String symbol = 'NVDA',
    AssetCategory category = AssetCategory.stock,
  }) {
    return repo.insert(
      symbol: symbol,
      displayName: symbol,
      category: category,
      quantity: '10',
      costPrice: '1000',
      currency: 'CNY',
    );
  }

  group('AssetRepository.insert', () {
    test('新增一条 → id 自增 + count = 1', () async {
      final id = await insertSample();
      expect(id, greaterThan(0));
      expect(await repo.count(), 1);
    });

    test('symbol × category 冲突 → 抛错', () async {
      await insertSample();
      expect(
        () => insertSample(), // 同 symbol + 同 category
        throwsA(isA<Exception>()),
      );
    });

    test('同 symbol 不同 category → 允许', () async {
      await insertSample(symbol: 'BTC', category: AssetCategory.crypto);
      await insertSample(symbol: 'BTC', category: AssetCategory.cash);
      expect(await repo.count(), 2);
    });
  });

  group('AssetRepository.findById / findBySymbolCategory', () {
    test('findById 存在', () async {
      final id = await insertSample();
      final asset = await repo.findById(id);
      expect(asset, isNotNull);
      expect(asset!.symbol, 'NVDA');
    });

    test('findById 不存在 → null', () async {
      expect(await repo.findById(999), isNull);
    });

    test('findBySymbolCategory 精确命中', () async {
      await insertSample(symbol: 'AAPL');
      final asset =
          await repo.findBySymbolCategory('AAPL', AssetCategory.stock);
      expect(asset?.symbol, 'AAPL');
    });

    test('findBySymbolCategory 不存在 → null', () async {
      final asset = await repo.findBySymbolCategory('XYZ', AssetCategory.stock);
      expect(asset, isNull);
    });
  });

  group('AssetRepository.update', () {
    test('修改 quantity / costPrice → 受影响 1 行，updatedAt 刷新', () async {
      final id = await insertSample();
      final original = (await repo.findById(id))!;
      await Future.delayed(const Duration(milliseconds: 5));

      final rows = await repo.update(
        original.copyWith(quantity: '20', costPrice: '1100'),
      );
      expect(rows, 1);

      final updated = (await repo.findById(id))!;
      expect(updated.quantity, '20');
      expect(updated.costPrice, '1100');
      expect(updated.updatedAt.isAfter(original.updatedAt), isTrue);
    });
  });

  group('AssetRepository.delete', () {
    test('存在 → 返回 1 + count 归零', () async {
      final id = await insertSample();
      expect(await repo.delete(id), 1);
      expect(await repo.count(), 0);
    });

    test('不存在 → 返回 0', () async {
      expect(await repo.delete(999), 0);
    });
  });

  group('AssetRepository.watchAll', () {
    test('初始空 → emit []', () async {
      final first = await repo.watchAll().first;
      expect(first, isEmpty);
    });

    test('插入后 stream 推送新列表', () async {
      final stream = repo.watchAll();
      expect(
        stream,
        emitsInOrder([
          isEmpty,
          predicate<List<Asset>>(
            (l) => l.length == 1 && l.first.symbol == 'NVDA',
          ),
        ]),
      );
      // 给 stream 一次 listen 后再插入
      await Future.delayed(const Duration(milliseconds: 10));
      await insertSample();
    });
  });
}
