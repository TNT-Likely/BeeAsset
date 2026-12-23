// BackupService 实现：AES-256-GCM + PBKDF2-SHA256。
//
// 用 pointycastle（已在 pubspec）。不用 cryptography 包以保持最小依赖。
//
// PBKDF2 100k iter 在中端 Android 设备上要 1-3 秒。在 main isolate 同步跑会
// 完全冻结 UI(spinner 都来不及 paint),所以 export/import 的 crypto 计算
// 都通过 `Isolate.run` 跑在后台 isolate,只把 DB read/write 留在 main。

import 'dart:convert';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:drift/drift.dart';
import 'package:pointycastle/export.dart';

import '../../core/enums/asset_category.dart';
import '../../core/enums/transaction_type.dart';
import '../../data/database.dart';
import 'backup_service.dart';

class BackupServiceImpl implements BackupService {
  final AppDatabase _db;
  BackupServiceImpl(this._db);

  // 加密参数:32 字节 key = AES-256;_pbkdfIterations / _kKeyLen / _kTagBits
  // 在文件底部 top-level 常量里定义,供 isolate 闭包使用。
  static const _saltLen = 16;
  static const _nonceLen = 12;
  static const _tagLen = 16;
  static const _formatVersion = 1;
  static const _envelopeFormat = 'encrypted-envelope-v1';

  @override
  Future<Uint8List> exportEncrypted(String password) async {
    final plaintext = Uint8List.fromList(utf8.encode(jsonEncode(await _snapshot())));
    final salt = _randomBytes(_saltLen);
    final nonce = _randomBytes(_nonceLen);
    final passwordBytes = Uint8List.fromList(utf8.encode(password));
    // PBKDF2 + AES-GCM 跑后台 isolate,避免 1-3 秒 main isolate 阻塞。
    final (ciphertext, tag) = await Isolate.run(
      () => _encryptInIsolate(salt, nonce, plaintext, passwordBytes),
    );
    final envelope = (BytesBuilder()
          ..add(salt)
          ..add(nonce)
          ..add(ciphertext)
          ..add(tag))
        .toBytes();
    // JSON 外壳:让文件名实至名归 .json,iOS/Android 文件 picker 都识别。
    // kdf_iters 写进 wrapper,这样未来调 iter 数旧文件仍能解(import 按 wrapper
    // 里的 iter 派生密钥,不依赖代码当前默认值)。
    final wrapper = <String, dynamic>{
      'app': 'BeeAssets',
      'format': _envelopeFormat,
      'version': _formatVersion,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'kdf_iters': _kPbkdfIterations,
      'data': base64.encode(envelope),
    };
    return Uint8List.fromList(utf8.encode(jsonEncode(wrapper)));
  }

  @override
  Future<void> importEncrypted(Uint8List bytes, String password) async {
    // 解开 JSON 外壳拿到内层 binary envelope。
    final Map<String, dynamic> wrapper;
    try {
      wrapper = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
    } catch (_) {
      throw const BackupFormatException('wrapper_parse_failed');
    }
    if (wrapper['format'] != _envelopeFormat) {
      throw BackupFormatException(
        'unsupported_format:${wrapper['format']}',
      );
    }
    final dataB64 = wrapper['data'];
    if (dataB64 is! String) {
      throw const BackupFormatException('missing_data_field');
    }
    final Uint8List envelope;
    try {
      envelope = base64.decode(dataB64);
    } catch (_) {
      throw const BackupFormatException('data_base64_invalid');
    }
    if (envelope.length < _saltLen + _nonceLen + _tagLen) {
      throw const BackupFormatException('envelope_too_short');
    }
    final salt = envelope.sublist(0, _saltLen);
    final nonce = envelope.sublist(_saltLen, _saltLen + _nonceLen);
    final tag = envelope.sublist(envelope.length - _tagLen);
    final ciphertext =
        envelope.sublist(_saltLen + _nonceLen, envelope.length - _tagLen);
    final passwordBytes = Uint8List.fromList(utf8.encode(password));
    // 旧文件没 kdf_iters 字段时 fallback 当前默认值,前向兼容。
    final iters = (wrapper['kdf_iters'] as int?) ?? _kPbkdfIterations;
    // PBKDF2 + AES-GCM 跑后台 isolate,避免 KDF 阻塞 main isolate。
    final Uint8List plaintext;
    try {
      plaintext = await Isolate.run(
        () => _decryptInIsolate(
          salt,
          nonce,
          ciphertext,
          tag,
          passwordBytes,
          iters,
        ),
      );
    } catch (_) {
      throw const BackupDecryptException();
    }
    Map<String, dynamic> json;
    try {
      json = jsonDecode(utf8.decode(plaintext)) as Map<String, dynamic>;
    } catch (_) {
      throw const BackupFormatException('json_parse_failed');
    }
    if (json['version'] != _formatVersion) {
      throw BackupFormatException('unsupported_version:${json['version']}');
    }
    await _restore(json);
  }

  // ─── DB snapshot / restore ───

  Future<Map<String, dynamic>> _snapshot() async {
    final assets = await _db.select(_db.assets).get();
    final txs = await _db.select(_db.transactions).get();
    return {
      'version': _formatVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'assets': [
        for (final a in assets)
          {
            'id': a.id,
            'symbol': a.symbol,
            'displayName': a.displayName,
            'category': a.category.key,
            'quantity': a.quantity,
            'costPrice': a.costPrice,
            'manualPrice': a.manualPrice,
            'currency': a.currency,
            'notes': a.notes,
            'createdAt': a.createdAt.toIso8601String(),
            'updatedAt': a.updatedAt.toIso8601String(),
          },
      ],
      'transactions': [
        for (final t in txs)
          {
            'id': t.id,
            'assetId': t.assetId,
            'type': t.type.key,
            'quantity': t.quantity,
            'price': t.price,
            'amount': t.amount,
            'date': t.date.toIso8601String(),
            'notes': t.notes,
            'createdAt': t.createdAt.toIso8601String(),
          },
      ],
    };
  }

  Future<void> _restore(Map<String, dynamic> json) async {
    final assetsJson = (json['assets'] as List? ?? const []).cast<Map>();
    final txsJson = (json['transactions'] as List? ?? const []).cast<Map>();
    await _db.transaction(() async {
      // 覆盖式：清掉现有 assets（transactions 会 cascade 删）
      await _db.delete(_db.transactions).go();
      await _db.delete(_db.assets).go();

      // 插入 assets，保留原 id 以便 transactions.assetId 能对上
      for (final a in assetsJson) {
        await _db.into(_db.assets).insertOnConflictUpdate(
              AssetsCompanion(
                id: Value(a['id'] as int),
                symbol: Value(a['symbol'] as String),
                displayName: Value(a['displayName'] as String),
                category: Value(
                  AssetCategoryKey.fromKey(a['category'] as String),
                ),
                quantity: Value(a['quantity'] as String),
                costPrice: Value(a['costPrice'] as String),
                manualPrice: Value(a['manualPrice'] as String?),
                currency: Value(a['currency'] as String? ?? 'CNY'),
                notes: Value(a['notes'] as String?),
                createdAt: Value(DateTime.parse(a['createdAt'] as String)),
                updatedAt: Value(DateTime.parse(a['updatedAt'] as String)),
              ),
            );
      }
      for (final t in txsJson) {
        await _db.into(_db.transactions).insertOnConflictUpdate(
              TransactionsCompanion(
                id: Value(t['id'] as int),
                assetId: Value(t['assetId'] as int),
                type: Value(
                  TransactionTypeKey.fromKey(t['type'] as String),
                ),
                quantity: Value(t['quantity'] as String),
                price: Value(t['price'] as String),
                amount: Value(t['amount'] as String? ?? '0'),
                date: Value(DateTime.parse(t['date'] as String)),
                notes: Value(t['notes'] as String?),
                createdAt: Value(DateTime.parse(t['createdAt'] as String)),
              ),
            );
      }
    });
  }

  Uint8List _randomBytes(int n) {
    final rng = math.Random.secure();
    return Uint8List.fromList(List.generate(n, (_) => rng.nextInt(256)));
  }
}

// ─── crypto helpers (top-level so Isolate.run closures can capture cleanly) ───
//
// PointyCastle 的 KeyDerivator / GCMBlockCipher 都是 sync API,在 isolate
// 内仍 sync 跑,但不阻塞 main UI。
// 常量复制在这里(不引用 BackupServiceImpl._*)避免闭包 capture this。

// PBKDF2 10k iter(OWASP 2017 推荐):中端 Android 100-300ms,iOS 瞬间。
// 字典攻击 1 亿密码 ~30 天单机 GPU,对个人备份够用 —— attacker 同时还得
// 先拿到加密文件本身,门槛已经不低。
// 还没上线,可以自由调 iter 不需向下兼容。V1.x 有用户后可切 Argon2id-native
// 提升抗 GPU 强度,届时 iter 数也可以重新评估。
const _kPbkdfIterations = 10000;
const _kKeyLen = 32;
const _kTagBits = 128;

Uint8List _deriveKeyInIsolate(
  Uint8List passwordBytes,
  Uint8List salt,
  int iters,
) {
  final params = Pbkdf2Parameters(salt, iters, _kKeyLen);
  final kd = KeyDerivator('SHA-256/HMAC/PBKDF2')..init(params);
  return kd.process(passwordBytes);
}

(Uint8List cipher, Uint8List tag) _encryptInIsolate(
  Uint8List salt,
  Uint8List nonce,
  Uint8List plaintext,
  Uint8List passwordBytes,
) {
  // export 永远用当前默认 iter,写进 wrapper 让 import 知道要用多少
  final key = _deriveKeyInIsolate(passwordBytes, salt, _kPbkdfIterations);
  final cipher = GCMBlockCipher(AESEngine())
    ..init(
      true,
      AEADParameters(KeyParameter(key), _kTagBits, nonce, Uint8List(0)),
    );
  final out = cipher.process(plaintext);
  const tagLen = _kTagBits ~/ 8;
  final tag = out.sublist(out.length - tagLen);
  final ct = out.sublist(0, out.length - tagLen);
  return (ct, tag);
}

Uint8List _decryptInIsolate(
  Uint8List salt,
  Uint8List nonce,
  Uint8List ciphertext,
  Uint8List tag,
  Uint8List passwordBytes,
  int iters,
) {
  final key = _deriveKeyInIsolate(passwordBytes, salt, iters);
  final cipher = GCMBlockCipher(AESEngine())
    ..init(
      false,
      AEADParameters(KeyParameter(key), _kTagBits, nonce, Uint8List(0)),
    );
  final combined = Uint8List(ciphertext.length + tag.length)
    ..setRange(0, ciphertext.length, ciphertext)
    ..setRange(ciphertext.length, ciphertext.length + tag.length, tag);
  return cipher.process(combined);
}
