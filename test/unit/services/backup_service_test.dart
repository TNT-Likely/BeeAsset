// BackupService AES-GCM round-trip 单测。
//
// 覆盖：
//   - 导出 → 导入 → 数据完全一致
//   - 错密码 → BackupDecryptException
//   - 损坏文件 → BackupDecryptException / BackupFormatException
//   - 空库也能正常导出/导入
//
// 性能：PBKDF2 100k 次迭代在测试中每次 ~200ms；每个 test 只跑 1-2 次。

import 'dart:typed_data';

import 'package:beeassets/core/enums/asset_category.dart';
import 'package:beeassets/data/database.dart';
import 'package:beeassets/data/repositories/asset_repository.dart';
import 'package:beeassets/data/repositories/transaction_repository.dart';
import 'package:beeassets/core/enums/transaction_type.dart';
import 'package:beeassets/services/backup/backup_service.dart';
import 'package:beeassets/services/backup/backup_service_impl.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late BackupServiceImpl svc;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    svc = BackupServiceImpl(db);
  });

  tearDown(() => db.close());

  Future<void> seed() async {
    final id = await AssetRepository(db).insert(
      symbol: 'NVDA',
      displayName: 'NVIDIA',
      category: AssetCategory.stock,
      quantity: '10',
      costPrice: '400',
      currency: 'USD',
    );
    await TransactionRepository(db).insert(
      assetId: id,
      type: TransactionType.buy,
      quantity: '10',
      price: '400',
      amount: '4000',
      date: DateTime(2026, 4, 1),
      notes: 'init',
    );
  }

  group('round-trip', () {
    test('导出 → 导入（新库）→ 数据一致', () async {
      await seed();

      final bytes = await svc.exportEncrypted('secret-password-123');
      expect(bytes.length, greaterThan(44)); // salt+nonce+tag 最少

      // 换一个新 DB 导入
      final db2 = AppDatabase(NativeDatabase.memory());
      addTearDown(db2.close);
      final svc2 = BackupServiceImpl(db2);
      await svc2.importEncrypted(bytes, 'secret-password-123');

      final assets = await db2.select(db2.assets).get();
      final txs = await db2.select(db2.transactions).get();
      expect(assets.length, 1);
      expect(assets.first.symbol, 'NVDA');
      expect(assets.first.quantity, '10');
      expect(assets.first.costPrice, '400');
      expect(assets.first.currency, 'USD');
      expect(txs.length, 1);
      expect(txs.first.type, TransactionType.buy);
      expect(txs.first.amount, '4000');
    });

    test('导出 → 导入（同库，覆盖）→ 数据仍一致', () async {
      await seed();
      final bytes = await svc.exportEncrypted('pw');

      // 新增一条资产再导入 —— 应该被清
      await AssetRepository(db).insert(
        symbol: 'FAKE',
        displayName: 'Fake',
        category: AssetCategory.crypto,
        quantity: '1',
        costPrice: '1',
        currency: 'USD',
      );
      expect(await AssetRepository(db).count(), 2);

      await svc.importEncrypted(bytes, 'pw');
      final after = await db.select(db.assets).get();
      expect(after.length, 1);
      expect(after.first.symbol, 'NVDA');
    });

    test('空库导出 → 导入仍成功，恢复后 0 条', () async {
      final bytes = await svc.exportEncrypted('pw');
      final db2 = AppDatabase(NativeDatabase.memory());
      addTearDown(db2.close);
      final svc2 = BackupServiceImpl(db2);
      await svc2.importEncrypted(bytes, 'pw');
      expect(await AssetRepository(db2).count(), 0);
    });
  });

  group('错密码 / 损坏文件', () {
    test('错密码 → BackupDecryptException', () async {
      await seed();
      final bytes = await svc.exportEncrypted('right-pw');
      expect(
        () => svc.importEncrypted(bytes, 'wrong-pw'),
        throwsA(isA<BackupDecryptException>()),
      );
    });

    test('篡改密文 → 解密 / 格式异常', () async {
      await seed();
      final bytes = await svc.exportEncrypted('pw');
      // 翻转中间一字节。新 JSON 外壳格式下,翻转 base64 区段后:
      //   - 仍是合法 base64 字符 → decode OK,内层 GCM tag 校验失败 → BackupDecryptException
      //   - 变成非法 base64 字符 → BackupFormatException
      // 翻转 JSON 元数据区段时 → JSON parse 失败 → BackupFormatException
      // 任一情况都应拒绝导入,数据不被改写。
      bytes[bytes.length ~/ 2] = bytes[bytes.length ~/ 2] ^ 0xFF;
      expect(
        () => svc.importEncrypted(bytes, 'pw'),
        throwsA(
          anyOf(
            isA<BackupDecryptException>(),
            isA<BackupFormatException>(),
          ),
        ),
      );
    });

    test('太短的文件 → BackupFormatException', () {
      final tiny = Uint8List.fromList([1, 2, 3]);
      expect(
        () => svc.importEncrypted(tiny, 'pw'),
        throwsA(isA<BackupFormatException>()),
      );
    });
  });
}
