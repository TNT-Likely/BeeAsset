// AddAssetNotifier 单测 —— 步骤切换 + 校验 + 无持仓上限 + 落库。
// W5-8 起 state 模型区分两种输入：
//   - 单金额模式（cash/other）：amountRaw
//   - 数量+成本模式（stock/etf/crypto/fund/commodity）：quantityRaw + costRaw
// 本测试绕开网络：用 skipSearch() 进 form，不走 pickSearchResult → _fetchCurrentPrice。

import 'package:beeassets/core/enums/asset_category.dart';
import 'package:beeassets/core/enums/transaction_type.dart';
import 'package:beeassets/data/database.dart';
import 'package:beeassets/data/repositories/asset_repository.dart';
import 'package:beeassets/features/add_asset/providers/add_asset_provider.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/app_overrides.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    container = ProviderContainer(overrides: await appOverrides(db));
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  AddAssetNotifier notifier() => container.read(addAssetProvider.notifier);
  AddAssetState state() => container.read(addAssetProvider);

  group('步骤切换', () {
    test('初始态 = category step', () {
      expect(state().step, AddAssetStep.category);
      expect(state().category, isNull);
    });

    test('stock 类 → search step（Yahoo 能搜）', () {
      notifier().selectCategory(AssetCategory.stock);
      expect(state().step, AddAssetStep.search);
      expect(state().category, AssetCategory.stock);
      expect(state().currency, 'CNY');
    });

    test('所有类目都进 search step', () {
      for (final c in AssetCategory.values) {
        notifier().reset();
        notifier().selectCategory(c);
        expect(state().step, AddAssetStep.search, reason: c.name);
      }
    });

    test('crypto 自动切到 USDT 计价', () {
      notifier().selectCategory(AssetCategory.crypto);
      expect(state().currency, 'USDT');
    });

    test('pickSearchResult 回填 + 跳到 form', () {
      notifier().selectCategory(AssetCategory.cash); // cash 不触发网络
      notifier().pickSearchResult(
        symbol: 'USD',
        displayName: 'US Dollar',
        currency: 'USD',
      );
      expect(state().step, AddAssetStep.form);
      expect(state().symbol, 'USD');
      expect(state().displayName, 'US Dollar');
      expect(state().currency, 'USD');
    });

    test('skipSearch 从 search 跳到 form（不带数据）', () {
      notifier().selectCategory(AssetCategory.cash);
      notifier().skipSearch();
      expect(state().step, AddAssetStep.form);
      expect(state().symbol, '');
    });

    group('back()', () {
      test('search 回 category', () {
        notifier().selectCategory(AssetCategory.cash);
        notifier().back();
        expect(state().step, AddAssetStep.category);
      });

      test('form 总是回到 search', () {
        notifier().selectCategory(AssetCategory.cash);
        notifier().skipSearch();
        notifier().back();
        expect(state().step, AddAssetStep.search);
      });

      test('confirm 回 form', () {
        notifier().selectCategory(AssetCategory.cash);
        notifier().skipSearch();
        notifier().setSymbol('USD');
        notifier().setDisplayName('US Dollar');
        notifier().setAmount('1000');
        notifier().goToConfirm();
        notifier().back();
        expect(state().step, AddAssetStep.form);
      });
    });
  });

  group('goToConfirm 校验', () {
    setUp(() {
      notifier().selectCategory(AssetCategory.cash); // cash 不触发网络
      notifier().skipSearch();
    });

    test('symbol 空 → symbolEmpty，留在 form', () {
      notifier().setAmount('1000');
      final ok = notifier().goToConfirm();
      expect(ok, isFalse);
      expect(state().error, AddAssetError.symbolEmpty);
      expect(state().step, AddAssetStep.form);
    });

    test('name 空 → displayNameEmpty', () {
      notifier().setSymbol('USD');
      notifier().setAmount('1000');
      final ok = notifier().goToConfirm();
      expect(ok, isFalse);
      expect(state().error, AddAssetError.displayNameEmpty);
    });

    test('amount 空 / 非法 / 0 → amountInvalid', () {
      notifier().setSymbol('USD');
      notifier().setDisplayName('US Dollar');
      for (final v in ['', 'abc', '0', '-5']) {
        notifier().setAmount(v);
        final ok = notifier().goToConfirm();
        expect(ok, isFalse, reason: v);
        expect(state().error, AddAssetError.amountInvalid, reason: v);
      }
    });

    test('字段齐全 → 推进到 confirm', () {
      notifier().setSymbol('USD');
      notifier().setDisplayName('US Dollar');
      notifier().setAmount('1000');
      final ok = notifier().goToConfirm();
      expect(ok, isTrue);
      expect(state().step, AddAssetStep.confirm);
    });

    test('setter 会清 error', () {
      notifier().goToConfirm(); // error = symbolEmpty
      expect(state().error, AddAssetError.symbolEmpty);
      notifier().setSymbol('U');
      expect(state().error, isNull);
    });
  });

  group('submit + 落库', () {
    setUp(() {
      notifier().selectCategory(AssetCategory.cash);
      notifier().skipSearch();
      notifier().setSymbol('USD');
      notifier().setDisplayName('US Dollar');
      notifier().setAmount('1000');
      notifier().goToConfirm();
    });

    test('price 未知 → qty=1, cost=amount（cash 常见）', () async {
      final id = await notifier().submit();
      expect(id, isNotNull);
      final row = await AssetRepository(db)
          .findBySymbolCategory('USD', AssetCategory.cash);
      expect(row, isNotNull);
      expect(row!.quantity, '1');
      expect(row.costPrice, '1000');
    });

    test('重复 symbol × category → duplicate error，state 保留', () async {
      await notifier().submit(); // 成功一次（state 被 reset）
      // 二次添加同 USD + cash
      notifier().selectCategory(AssetCategory.cash);
      notifier().skipSearch();
      notifier().setSymbol('USD');
      notifier().setDisplayName('US Dollar');
      notifier().setAmount('500');
      notifier().goToConfirm();
      final id = await notifier().submit();
      expect(id, isNull);
      expect(state().error, AddAssetError.duplicate);
      expect(state().submitting, isFalse);
    });
  });

  // 持仓数量不设上限：付费墙移除后，第 6 条 / 第 51 条都应照常落库，
  // 且不会回写任何付费墙相关的 error。
  group('无持仓上限', () {
    Future<void> seedNAssets(int n) async {
      for (var i = 0; i < n; i++) {
        await AssetRepository(db).insert(
          symbol: 'SEED$i',
          displayName: 'Seed $i',
          category: AssetCategory.cash,
          quantity: '1',
          costPrice: '1',
          currency: 'CNY',
        );
      }
    }

    Future<int?> addCash(String symbol, String amount) async {
      notifier().selectCategory(AssetCategory.cash);
      notifier().skipSearch();
      notifier().setSymbol(symbol);
      notifier().setDisplayName(symbol);
      notifier().setAmount(amount);
      notifier().goToConfirm();
      return notifier().submit();
    }

    test('count = 5 → 第 6 条照常落库（曾经的免费版上限）', () async {
      await seedNAssets(5);
      final id = await addCash('SIXTH', '100');
      expect(id, isNotNull);
      expect(state().error, isNull);
      expect(await AssetRepository(db).count(), 6);
    });

    test('count = 50 → 仍可添加', () async {
      await seedNAssets(50);
      final id = await addCash('THE_51ST', '500');
      expect(id, isNotNull);
      expect(state().error, isNull);
      expect(await AssetRepository(db).count(), 51);
    });

    test('提交成功后 state 复位（不残留 submitting / error）', () async {
      await seedNAssets(5);
      await addCash('SIXTH', '100');
      expect(state().step, AddAssetStep.category);
      expect(state().submitting, isFalse);
      expect(state().error, isNull);
    });
  });

  group('derivedQtyCost · 单金额模式 (cash/other)', () {
    test('合法 amount → qty=1, cost=amount', () {
      notifier().selectCategory(AssetCategory.cash);
      notifier().skipSearch();
      notifier().setSymbol('CNY');
      notifier().setDisplayName('人民币');
      notifier().setAmount('12000');
      final d = state().derivedQtyCost();
      expect(d.qty.toString(), '1');
      expect(d.cost.toString(), '12000');
    });

    test('amount 空 / 非法 → (null, null)', () {
      notifier().selectCategory(AssetCategory.cash);
      notifier().skipSearch();
      notifier().setAmount('');
      expect(state().derivedQtyCost().qty, isNull);
      notifier().setAmount('abc');
      expect(state().derivedQtyCost().qty, isNull);
    });

    test('totalCost = amount', () {
      notifier().selectCategory(AssetCategory.other);
      notifier().skipSearch();
      notifier().setAmount('8888');
      expect(state().totalCost?.toString(), '8888');
    });
  });

  group('derivedQtyCost · 数量+成本模式 (stock)', () {
    test('合法 qty + cost → 原值', () {
      notifier().selectCategory(AssetCategory.stock);
      notifier().skipSearch();
      notifier().setSymbol('NVDA');
      notifier().setDisplayName('NVIDIA');
      notifier().setQuantity('10');
      notifier().setCost('400');
      final d = state().derivedQtyCost();
      expect(d.qty.toString(), '10');
      expect(d.cost.toString(), '400');
    });

    test('qty 空 → (null, null)', () {
      notifier().selectCategory(AssetCategory.stock);
      notifier().skipSearch();
      notifier().setCost('400');
      expect(state().derivedQtyCost().qty, isNull);
    });

    test('cost 空 → (null, null)', () {
      notifier().selectCategory(AssetCategory.stock);
      notifier().skipSearch();
      notifier().setQuantity('10');
      expect(state().derivedQtyCost().qty, isNull);
    });

    test('totalCost = qty * cost', () {
      notifier().selectCategory(AssetCategory.stock);
      notifier().skipSearch();
      notifier().setQuantity('10');
      notifier().setCost('400');
      expect(state().totalCost?.toString(), '4000');
    });

    test('小数 qty（加密常见）→ totalCost 精确', () {
      notifier().selectCategory(AssetCategory.crypto);
      notifier().skipSearch();
      notifier().setQuantity('0.5');
      notifier().setCost('60000');
      expect(state().totalCost?.toString(), '30000');
    });
  });

  group('goToConfirm · 数量+成本模式', () {
    setUp(() {
      notifier().selectCategory(AssetCategory.stock);
      notifier().skipSearch();
      notifier().setSymbol('NVDA');
      notifier().setDisplayName('NVIDIA');
    });

    test('qty 空 / 非法 / 0 → quantityInvalid', () {
      notifier().setCost('400');
      for (final v in ['', 'abc', '0', '-1']) {
        notifier().setQuantity(v);
        final ok = notifier().goToConfirm();
        expect(ok, isFalse, reason: v);
        expect(state().error, AddAssetError.quantityInvalid, reason: v);
      }
    });

    test('cost 非法 → costInvalid', () {
      notifier().setQuantity('10');
      for (final v in ['', 'abc', '-1']) {
        notifier().setCost(v);
        final ok = notifier().goToConfirm();
        expect(ok, isFalse, reason: v);
        expect(state().error, AddAssetError.costInvalid, reason: v);
      }
    });

    test('cost = 0 合法（赠与 / 分红再投）→ 推进 confirm', () {
      notifier().setQuantity('10');
      notifier().setCost('0');
      final ok = notifier().goToConfirm();
      expect(ok, isTrue);
      expect(state().step, AddAssetStep.confirm);
    });

    test('字段齐全 → 推进到 confirm', () {
      notifier().setQuantity('10');
      notifier().setCost('400');
      final ok = notifier().goToConfirm();
      expect(ok, isTrue);
      expect(state().step, AddAssetStep.confirm);
    });
  });

  group('submit · 数量+成本模式落库', () {
    test('stock: qty + cost 原样写入', () async {
      notifier().selectCategory(AssetCategory.stock);
      notifier().skipSearch();
      notifier().setSymbol('NVDA');
      notifier().setDisplayName('NVIDIA');
      notifier().setQuantity('10');
      notifier().setCost('400');
      notifier().goToConfirm();
      final id = await notifier().submit();
      expect(id, isNotNull);
      final row = await AssetRepository(db)
          .findBySymbolCategory('NVDA', AssetCategory.stock);
      expect(row, isNotNull);
      expect(row!.quantity, '10');
      expect(row.costPrice, '400');
    });
  });

  group('isSingleAmountCategory 分流', () {
    test('cash / other 是单金额', () {
      expect(isSingleAmountCategory(AssetCategory.cash), isTrue);
      expect(isSingleAmountCategory(AssetCategory.other), isTrue);
    });

    test('其他 5 类走 qty + cost', () {
      for (final c in [
        AssetCategory.stock,
        AssetCategory.etf,
        AssetCategory.fund,
        AssetCategory.crypto,
        AssetCategory.commodity,
      ]) {
        expect(isSingleAmountCategory(c), isFalse, reason: c.name);
      }
    });
  });
}
