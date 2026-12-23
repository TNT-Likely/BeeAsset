// TransactionRepository 单测。

import 'package:beeassets/core/enums/asset_category.dart';
import 'package:beeassets/core/enums/transaction_type.dart';
import 'package:beeassets/data/database.dart';
import 'package:beeassets/data/repositories/asset_repository.dart';
import 'package:beeassets/data/repositories/transaction_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late AssetRepository assetRepo;
  late TransactionRepository txRepo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    assetRepo = AssetRepository(db);
    txRepo = TransactionRepository(db);
  });

  tearDown(() async => db.close());

  Future<int> seedAsset({String symbol = 'NVDA'}) {
    return assetRepo.insert(
      symbol: symbol,
      displayName: symbol,
      category: AssetCategory.stock,
      quantity: '0',
      costPrice: '0',
      currency: 'CNY',
    );
  }

  group('insert + watchByAsset', () {
    test('一条 buy → watch 返回 1 条', () async {
      final assetId = await seedAsset();
      await txRepo.insert(
        assetId: assetId,
        type: TransactionType.buy,
        quantity: '10',
        price: '1000',
        amount: '10000',
        date: DateTime(2026, 1, 15),
      );
      final list = await txRepo.watchByAsset(assetId).first;
      expect(list, hasLength(1));
      expect(list.first.type, TransactionType.buy);
    });

    test('多条 → 按 date 降序', () async {
      final id = await seedAsset();
      await txRepo.insert(
        assetId: id,
        type: TransactionType.buy,
        quantity: '1',
        price: '100',
        amount: '100',
        date: DateTime(2026, 1, 1),
      );
      await txRepo.insert(
        assetId: id,
        type: TransactionType.buy,
        quantity: '1',
        price: '100',
        amount: '100',
        date: DateTime(2026, 3, 1),
      );
      await txRepo.insert(
        assetId: id,
        type: TransactionType.sell,
        quantity: '1',
        price: '100',
        amount: '100',
        date: DateTime(2026, 2, 1),
      );
      final list = await txRepo.watchByAsset(id).first;
      expect(list.map((t) => t.date.month).toList(), [3, 2, 1]);
    });
  });

  group('watchByType', () {
    test('只返回指定类型', () async {
      final id = await seedAsset();
      await txRepo.insert(
        assetId: id,
        type: TransactionType.buy,
        quantity: '1',
        price: '1',
        amount: '1',
        date: DateTime.now(),
      );
      await txRepo.insert(
        assetId: id,
        type: TransactionType.dividend,
        quantity: '1',
        price: '1',
        amount: '1',
        date: DateTime.now(),
      );
      final buys = await txRepo.watchByType(TransactionType.buy).first;
      expect(buys, hasLength(1));
      expect(buys.single.type, TransactionType.buy);
    });
  });

  group('级联删除', () {
    test('删除 asset → 它的 transaction 也被级联删除', () async {
      final id = await seedAsset();
      await txRepo.insert(
        assetId: id,
        type: TransactionType.buy,
        quantity: '1',
        price: '1',
        amount: '1',
        date: DateTime.now(),
      );
      expect(await txRepo.watchAll().first, hasLength(1));

      await assetRepo.delete(id);
      expect(await txRepo.watchAll().first, isEmpty);
    });
  });

  group('delete', () {
    test('删除指定 tx → 返回 1 + 剩 0', () async {
      final id = await seedAsset();
      final txId = await txRepo.insert(
        assetId: id,
        type: TransactionType.buy,
        quantity: '1',
        price: '1',
        amount: '1',
        date: DateTime.now(),
      );
      expect(await txRepo.delete(txId), 1);
      expect(await txRepo.watchAll().first, isEmpty);
    });
  });

  group('持仓回写(交易变动后重算 Asset.quantity/costPrice)', () {
    Future<Asset> reloadAsset(int id) async => (await assetRepo.findById(id))!;

    test('bug 复现:买100 + 卖100 → Asset 持仓与成本清零', () async {
      final id = await seedAsset();
      await txRepo.insert(
        assetId: id,
        type: TransactionType.buy,
        quantity: '100',
        price: '1700',
        amount: '170000',
        date: DateTime(2026, 1, 1),
      );
      var a = await reloadAsset(id);
      expect(a.quantity, '100');
      expect(a.costPrice, '1700');

      await txRepo.insert(
        assetId: id,
        type: TransactionType.sell,
        quantity: '100',
        price: '1800',
        amount: '180000',
        date: DateTime(2026, 1, 2),
      );
      a = await reloadAsset(id);
      expect(a.quantity, '0');
      expect(a.costPrice, '0');
    });

    test('加仓 → Asset 回写加权平均成本', () async {
      final id = await seedAsset();
      await txRepo.insert(
        assetId: id,
        type: TransactionType.buy,
        quantity: '100',
        price: '10',
        amount: '1000',
        date: DateTime(2026, 1, 1),
      );
      await txRepo.insert(
        assetId: id,
        type: TransactionType.buy,
        quantity: '100',
        price: '20',
        amount: '2000',
        date: DateTime(2026, 1, 2),
      );
      final a = await reloadAsset(id);
      expect(a.quantity, '200');
      expect(a.costPrice, '15');
    });

    test('删除交易 → Asset 持仓同步回退', () async {
      final id = await seedAsset();
      final firstTx = await txRepo.insert(
        assetId: id,
        type: TransactionType.buy,
        quantity: '100',
        price: '10',
        amount: '1000',
        date: DateTime(2026, 1, 1),
      );
      await txRepo.insert(
        assetId: id,
        type: TransactionType.buy,
        quantity: '100',
        price: '20',
        amount: '2000',
        date: DateTime(2026, 1, 2),
      );
      // 删掉第一笔 buy → 只剩 100@20
      await txRepo.delete(firstTx);
      final a = await reloadAsset(id);
      expect(a.quantity, '100');
      expect(a.costPrice, '20');
    });

    test('cash:存入 + 取出 → Asset 余额回写(数量恒 1)', () async {
      final id = await assetRepo.insert(
        symbol: 'BANK',
        displayName: '招行',
        category: AssetCategory.cash,
        quantity: '0',
        costPrice: '0',
        currency: 'CNY',
      );
      await txRepo.insert(
        assetId: id,
        type: TransactionType.deposit,
        quantity: '1',
        price: '1000',
        amount: '1000',
        date: DateTime(2026, 1, 1),
      );
      await txRepo.insert(
        assetId: id,
        type: TransactionType.withdraw,
        quantity: '1',
        price: '300',
        amount: '300',
        date: DateTime(2026, 1, 2),
      );
      final a = await reloadAsset(id);
      expect(a.quantity, '1');
      expect(a.costPrice, '700');
    });

    test('嵌套事务:在外层 transaction 里 insert 也能正确回写(复现 seeder 场景)', () async {
      final id = await seedAsset();
      // DebugSeeder 把整个 seed 包在 _db.transaction 里,内部又调 txRepo.insert
      // (现在内部也开事务)→ 验证嵌套事务不 crash 且回写生效。
      await db.transaction(() async {
        await txRepo.insert(
          assetId: id,
          type: TransactionType.buy,
          quantity: '100',
          price: '10',
          amount: '1000',
          date: DateTime(2026, 1, 1),
        );
      });
      final a = await reloadAsset(id);
      expect(a.quantity, '100');
      expect(a.costPrice, '10');
    });
  });
}
