// TransactionRepository —— 交易流水 CRUD + 按资产/日期查询。
//
// ⚠️ 持仓同步收口:任何交易变动(insert/delete)后,都在同一事务里从该 asset
// 的全部流水重算净持仓 + 加权平均成本,并回写 Asset.quantity/costPrice。
// 这样所有调用方(AddTx、删除交易、建仓首笔)都自动保持持仓一致,不会遗漏。

import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart';

import '../../core/enums/transaction_type.dart';
import '../../core/finance/holding_recompute.dart';
import '../database.dart';

class TransactionRepository {
  TransactionRepository(this._db);
  final AppDatabase _db;

  /// 按日期倒序 watch 全部流水（Transactions 列表页用）。
  Stream<List<Transaction>> watchAll() {
    final q = _db.select(_db.transactions)
      ..orderBy([(t) => OrderingTerm.desc(t.date)]);
    return q.watch();
  }

  /// 按 assetId watch（Asset Detail 页用）。
  Stream<List<Transaction>> watchByAsset(int assetId) {
    final q = _db.select(_db.transactions)
      ..where((t) => t.assetId.equals(assetId))
      ..orderBy([(t) => OrderingTerm.desc(t.date)]);
    return q.watch();
  }

  /// 按类型 watch（交易流水页的筛选 chips）。
  Stream<List<Transaction>> watchByType(TransactionType type) {
    final q = _db.select(_db.transactions)
      ..where((t) => t.type.equalsValue(type))
      ..orderBy([(t) => OrderingTerm.desc(t.date)]);
    return q.watch();
  }

  Future<int> insert({
    required int assetId,
    required TransactionType type,
    required String quantity,
    required String price,
    required String amount,
    required DateTime date,
    String fee = '0',
    String? notes,
  }) {
    return _db.transaction(() async {
      final id = await _db.into(_db.transactions).insert(
            TransactionsCompanion.insert(
              assetId: assetId,
              type: type,
              quantity: quantity,
              price: price,
              amount: amount,
              fee: Value(fee),
              date: date,
              createdAt: DateTime.now(),
              notes: Value(notes),
            ),
          );
      await _recomputeHolding(assetId);
      return id;
    });
  }

  Future<int> delete(int id) {
    return _db.transaction(() async {
      // 删除前先拿 assetId（删除后行就查不到了）。
      final row = await (_db.select(_db.transactions)
            ..where((t) => t.id.equals(id)))
          .getSingleOrNull();
      final affected = await (_db.delete(_db.transactions)
            ..where((t) => t.id.equals(id)))
          .go();
      if (row != null) {
        await _recomputeHolding(row.assetId);
      }
      return affected;
    });
  }

  /// 从该 asset 的全部流水重算净持仓 + 加权平均成本,回写 Asset 行。
  /// asset 已被级联删除时静默跳过(删资产会连带删流水,无需回写)。
  Future<void> _recomputeHolding(int assetId) async {
    final asset = await (_db.select(_db.assets)
          ..where((a) => a.id.equals(assetId)))
        .getSingleOrNull();
    if (asset == null) return;

    final txs = await (_db.select(_db.transactions)
          ..where((t) => t.assetId.equals(assetId)))
        .get();

    final legs = txs
        .map(
          (t) => HoldingLeg(
            type: t.type,
            quantity: Decimal.tryParse(t.quantity) ?? Decimal.zero,
            price: Decimal.tryParse(t.price) ?? Decimal.zero,
            amount: Decimal.tryParse(t.amount) ?? Decimal.zero,
            date: t.date,
            seq: t.id,
          ),
        )
        .toList();

    final pos = recomputeHolding(
      legs,
      isSingleAmount: isSingleAmountCategory(asset.category),
    );

    await (_db.update(_db.assets)..where((a) => a.id.equals(assetId))).write(
      AssetsCompanion(
        quantity: Value(pos.quantity.toString()),
        costPrice: Value(pos.costPrice.toString()),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }
}
