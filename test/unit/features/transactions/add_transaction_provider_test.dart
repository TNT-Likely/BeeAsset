// AddTxNotifier 单测 —— 双模式提交（持有型 qty+price / 单金额型 amount）+ 校验。
// 起源：W8 整改后 cash/other 类的 AddTransactionSheet 字段差异化，submit 也按
// isSingleMode 分流。这里覆盖两条路径的成功 / 校验失败。

import 'package:beeassets/core/enums/asset_category.dart';
import 'package:beeassets/core/enums/transaction_type.dart';
import 'package:beeassets/data/database.dart';
import 'package:beeassets/data/providers.dart';
import 'package:beeassets/features/transactions/providers/add_transaction_provider.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;
  late int assetId;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
      ],
    );
    // 种一个 stock asset，下面所有 tx 测试用它
    assetId = await container.read(assetRepositoryProvider).insert(
          symbol: 'NVDA',
          displayName: 'NVIDIA',
          category: AssetCategory.stock,
          quantity: '10',
          costPrice: '400',
          currency: 'CNY',
        );
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  AddTxNotifier notifier() => container.read(addTxProvider(assetId).notifier);
  AddTxState state() => container.read(addTxProvider(assetId));

  group('持有型分支（默认 isSingleMode=false）', () {
    test('qty + price 都有效 → 落库 amount = qty × price', () async {
      notifier()
        ..setQuantity('5')
        ..setPrice('420')
        ..setType(TransactionType.buy);
      final id = await notifier().submit();
      expect(id, isNotNull);

      final txs = await container
          .read(transactionRepositoryProvider)
          .watchByAsset(assetId)
          .first;
      expect(txs.length, 1);
      expect(txs.first.quantity, '5');
      expect(txs.first.price, '420');
      expect(txs.first.amount, '2100');
      expect(txs.first.type, TransactionType.buy);
    });

    test('qty=0 → quantityInvalid', () async {
      notifier()
        ..setQuantity('0')
        ..setPrice('100');
      final id = await notifier().submit();
      expect(id, isNull);
      expect(state().error, AddTxError.quantityInvalid);
    });

    test('price=负 → priceInvalid', () async {
      notifier()
        ..setQuantity('1')
        ..setPrice('-1');
      final id = await notifier().submit();
      expect(id, isNull);
      expect(state().error, AddTxError.priceInvalid);
    });

    test('未走 isSingleMode 时 amountRaw 不参与校验', () async {
      // 即使 amountRaw 不合法也不报 amountInvalid（因为走 holding 路径）
      notifier()
        ..setAmount('-9999')
        ..setQuantity('2')
        ..setPrice('50');
      final id = await notifier().submit();
      expect(id, isNotNull);
      expect(state().error, isNull);
    });
  });

  group('单金额分支（isSingleMode=true · cash/other）', () {
    test('setSingleMode(true) + amount 有效 → 落库 qty=1 price=amount', () async {
      notifier()
        ..setSingleMode(true)
        ..setAmount('1000')
        ..setType(TransactionType.deposit);
      final id = await notifier().submit();
      expect(id, isNotNull);

      final txs = await container
          .read(transactionRepositoryProvider)
          .watchByAsset(assetId)
          .first;
      expect(txs.length, 1);
      expect(txs.first.quantity, '1', reason: '单金额模式 qty 落 1');
      expect(txs.first.price, '1000', reason: '单金额模式 price=amount');
      expect(txs.first.amount, '1000');
      expect(txs.first.type, TransactionType.deposit);
    });

    test('amount 空 → amountInvalid', () async {
      notifier()
        ..setSingleMode(true)
        ..setAmount('');
      final id = await notifier().submit();
      expect(id, isNull);
      expect(state().error, AddTxError.amountInvalid);
    });

    test('amount=0 → amountInvalid', () async {
      notifier()
        ..setSingleMode(true)
        ..setAmount('0');
      final id = await notifier().submit();
      expect(id, isNull);
      expect(state().error, AddTxError.amountInvalid);
    });

    test('amount 不是数字 → amountInvalid', () async {
      notifier()
        ..setSingleMode(true)
        ..setAmount('abc');
      final id = await notifier().submit();
      expect(id, isNull);
      expect(state().error, AddTxError.amountInvalid);
    });

    test('单金额模式下 qty/price 不参与校验', () async {
      // 即使 qty/price 完全没设，单金额路径只看 amountRaw
      notifier()
        ..setSingleMode(true)
        ..setAmount('500');
      final id = await notifier().submit();
      expect(id, isNotNull);
      expect(state().error, isNull);
    });
  });

  group('isSingleMode 切换', () {
    test('setSingleMode(true) 设置 + 重复设置 true 是 noop', () async {
      notifier().setSingleMode(true);
      expect(state().isSingleMode, isTrue);
      // 再设一次同值不抛错
      notifier().setSingleMode(true);
      expect(state().isSingleMode, isTrue);
    });

    test('setSingleMode 改变模式后清掉 error', () async {
      notifier()
        ..setSingleMode(false)
        ..setQuantity('0');
      await notifier().submit();
      expect(state().error, AddTxError.quantityInvalid);

      notifier().setSingleMode(true);
      expect(state().error, isNull, reason: '切换模式应清 error');
    });
  });

  group('未来日期校验', () {
    test('date 在未来 > 1 天 → dateInFuture', () async {
      notifier()
        ..setDate(DateTime.now().add(const Duration(days: 5)))
        ..setQuantity('1')
        ..setPrice('100');
      final id = await notifier().submit();
      expect(id, isNull);
      expect(state().error, AddTxError.dateInFuture);
    });
  });
}
