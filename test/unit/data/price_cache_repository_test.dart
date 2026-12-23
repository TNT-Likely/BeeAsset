// PriceCacheRepository 单测。重点覆盖 upsert 幂等、TTL 判断、purgeExpired。

import 'package:beeassets/core/enums/asset_category.dart';
import 'package:beeassets/core/enums/price_source.dart';
import 'package:beeassets/data/database.dart';
import 'package:beeassets/data/repositories/price_cache_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late PriceCacheRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = PriceCacheRepository(db);
  });

  tearDown(() async => db.close());

  Future<void> insertCache(
    String symbol,
    AssetCategory category, {
    DateTime? fetchedAt,
    String price = '1000',
  }) {
    return repo.upsert(
      symbol: symbol,
      category: category,
      price: price,
      currency: 'CNY',
      source: PriceSource.yahoo,
      fetchedAt: fetchedAt,
    );
  }

  group('upsert', () {
    test('首次插入 → find 返回数据', () async {
      await insertCache('NVDA', AssetCategory.stock);
      final cache = await repo.find('NVDA', AssetCategory.stock);
      expect(cache, isNotNull);
      expect(cache!.price, '1000');
    });

    test('同 symbol × category 再 upsert → 更新而非追加', () async {
      await insertCache('NVDA', AssetCategory.stock, price: '1000');
      await insertCache('NVDA', AssetCategory.stock, price: '1200');
      final cache = await repo.find('NVDA', AssetCategory.stock);
      expect(cache!.price, '1200');

      // 确保没变成 2 条
      final q = db.select(db.priceCaches);
      final all = await q.get();
      expect(all, hasLength(1));
    });

    test('同 symbol 不同 category → 允许共存', () async {
      await insertCache('BTC', AssetCategory.crypto);
      await insertCache('BTC', AssetCategory.cash);
      final q = db.select(db.priceCaches);
      final all = await q.get();
      expect(all, hasLength(2));
    });
  });

  group('isFresh（24h TTL）', () {
    test('刚写入 → fresh', () async {
      final now = DateTime(2026, 4, 23, 12);
      await insertCache('NVDA', AssetCategory.stock, fetchedAt: now);
      final cache = (await repo.find('NVDA', AssetCategory.stock))!;
      expect(
        repo.isFresh(cache, now: now.add(const Duration(hours: 1))),
        isTrue,
      );
    });

    test('23h59min 之前 → 仍 fresh', () async {
      final t0 = DateTime(2026, 4, 23);
      await insertCache('NVDA', AssetCategory.stock, fetchedAt: t0);
      final cache = (await repo.find('NVDA', AssetCategory.stock))!;
      expect(
        repo.isFresh(
          cache,
          now: t0.add(const Duration(hours: 23, minutes: 59)),
        ),
        isTrue,
      );
    });

    test('24h 整 → 不 fresh（边界外）', () async {
      final t0 = DateTime(2026, 4, 23);
      await insertCache('NVDA', AssetCategory.stock, fetchedAt: t0);
      final cache = (await repo.find('NVDA', AssetCategory.stock))!;
      expect(
        repo.isFresh(cache, now: t0.add(const Duration(hours: 24))),
        isFalse,
      );
    });

    test('超 24h → 不 fresh', () async {
      final t0 = DateTime(2026, 4, 23);
      await insertCache('NVDA', AssetCategory.stock, fetchedAt: t0);
      final cache = (await repo.find('NVDA', AssetCategory.stock))!;
      expect(
        repo.isFresh(cache, now: t0.add(const Duration(hours: 48))),
        isFalse,
      );
    });
  });

  group('purgeExpired', () {
    test('清理老于 24h 的；新的保留', () async {
      final now = DateTime(2026, 4, 23, 12);
      await insertCache(
        'OLD',
        AssetCategory.stock,
        fetchedAt: now.subtract(const Duration(hours: 30)),
      );
      await insertCache(
        'NEW',
        AssetCategory.stock,
        fetchedAt: now.subtract(const Duration(hours: 5)),
      );

      final purged = await repo.purgeExpired(now: now);
      expect(purged, 1);

      expect(await repo.find('OLD', AssetCategory.stock), isNull);
      expect(await repo.find('NEW', AssetCategory.stock), isNotNull);
    });

    test('全部过期 → 全清', () async {
      final t0 = DateTime(2026, 4, 23);
      await insertCache(
        'A',
        AssetCategory.stock,
        fetchedAt: t0.subtract(const Duration(hours: 48)),
      );
      await insertCache(
        'B',
        AssetCategory.crypto,
        fetchedAt: t0.subtract(const Duration(hours: 72)),
      );
      final purged = await repo.purgeExpired(now: t0);
      expect(purged, 2);
      expect(await (db.select(db.priceCaches)).get(), isEmpty);
    });
  });

  group('clear', () {
    test('清空一切', () async {
      await insertCache('A', AssetCategory.stock);
      await insertCache('B', AssetCategory.crypto);
      expect(await repo.clear(), 2);
      expect(await (db.select(db.priceCaches)).get(), isEmpty);
    });
  });
}
