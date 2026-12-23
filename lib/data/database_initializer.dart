// DatabaseInitializer —— SQLCipher 加密 DB + Keychain/Keystore 管密钥。
//
// 启动流程：
//   1. flutter_secure_storage 读 32 字节密钥（hex 编码）
//      - 不存在则生成 Random.secure → 存回 secure_storage
//   2. NativeDatabase.createInBackground 打开 DB 文件
//      - setup callback 里立刻跑 PRAGMA key = '<hex>'
//   3. 第一次触碰 DB（beforeOpen）时再 PRAGMA foreign_keys = ON
//
// 密钥丢失 = 数据无法解密。iOS Keychain 通常随 iCloud 同步；设备重置 / 换机
// 未走 iCloud 就丢。V1 会在 Settings 提供"从加密备份恢复"（W7 BackupService）。
//
// 注：sqlcipher_flutter_libs 与 sqlite3_flutter_libs **互斥**。pubspec 里只能
// 留一个；留 sqlcipher 版本的即可（它自带了 PRAGMA key 支持的魔改版 SQLite）。
//
// 测试环境依然走 `AppDatabase(NativeDatabase.memory())` 绕过文件 + 加密。

import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart' show LazyDatabase;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqlcipher_flutter_libs/sqlcipher_flutter_libs.dart';
import 'package:sqlite3/open.dart' as sqlite_open;

import 'database.dart';

/// 在 isolate（主或 background）里注册 sqlcipher 库给 sqlite3 dart 包用。
/// 不注册的话 sqlite3 包默认 dlopen libsqlite3.so，Android 上找不到（我们打的是
/// libsqlcipher.so）。createInBackground 的 isolateSetup 必须调用一次。
///
/// **必须是顶层函数**——`NativeDatabase.createInBackground` 的 isolateSetup 会通过
/// SendPort 跨 isolate 传递，闭包/方法引用无法跨 isolate。
void _setupSqlCipherInIsolate() {
  if (Platform.isAndroid) {
    sqlite_open.open.overrideFor(
      sqlite_open.OperatingSystem.android,
      openCipherOnAndroid,
    );
  }
}

class DatabaseInitializer {
  DatabaseInitializer({FlutterSecureStorage? secureStorage})
      : _secure = secureStorage ??
            const FlutterSecureStorage(
              iOptions: IOSOptions(
                accessibility: KeychainAccessibility.first_unlock,
              ),
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
            );

  static const _dbFile = 'beeassets.db';
  static const _keyStorageKey = 'bee_db_key_v1';

  final FlutterSecureStorage _secure;

  Future<AppDatabase> open() async {
    final key = await _loadOrCreateKey();

    final executor = LazyDatabase(() async {
      // 主 isolate 也要注册一次（getCustomerInfo 之类同步 API 走这里）
      _setupSqlCipherInIsolate();
      // Android 老版本需要一次 workaround 才能加载 sqlcipher .so
      await applyWorkaroundToOpenSqlCipherOnOldAndroidVersions();

      final dir = await getApplicationSupportDirectory();
      final file = File('${dir.path}/$_dbFile');

      return NativeDatabase.createInBackground(
        file,
        logStatements: kDebugMode,
        // 关键：background isolate 也必须注册 sqlcipher 库，否则会去找
        // libsqlite3.so 失败。isolateSetup 必须是顶层函数。
        isolateSetup: _setupSqlCipherInIsolate,
        setup: (rawDb) {
          // 必须在任何其他语句之前跑。
          rawDb.execute("PRAGMA key = '$key';");
          // 验证：如果密钥不对（例如升级加密后又换了 keychain），
          // 这条 SELECT 会抛 "file is not a database"，isolate 会报错退出。
          // 日后要给出友好引导，W7 BackupService 提供"从加密备份恢复"路径。
          rawDb.select('SELECT count(*) FROM sqlite_master;');
        },
      );
    });

    return AppDatabase(executor);
  }

  Future<String> _loadOrCreateKey() async {
    final existing = await _secure.read(key: _keyStorageKey);
    if (existing != null && existing.isNotEmpty) return existing;

    // 首次：生成 32 字节随机密钥，hex 编码 64 字符。
    final rnd = Random.secure();
    final bytes = List<int>.generate(32, (_) => rnd.nextInt(256));
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    await _secure.write(key: _keyStorageKey, value: hex);
    return hex;
  }

  /// 仅供 W7 备份恢复流程 / 用户主动"清空本机数据"时调用。
  /// 调用后下一次 [open] 会生成全新密钥 —— 老 DB 文件会变成"file is not a
  /// database"，调用方务必先删 DB 文件或标记需要重建。
  @visibleForTesting
  Future<void> rotateKeyForTesting() async {
    await _secure.delete(key: _keyStorageKey);
  }

  /// 确保 hex 密钥合法（64 字符 hex）；非法字符会让 PRAGMA key 把字符串当 passphrase，
  /// 行为不可预期。这里保险起见做一下校验；单测用。
  @visibleForTesting
  static bool isValidHexKey(String s) {
    if (s.length != 64) return false;
    return RegExp(r'^[0-9a-f]+$').hasMatch(s);
  }

  /// 把 bytes 转成 base64；预留给日后希望密钥以 base64 而非 hex 形式流通的场景。
  @visibleForTesting
  static String bytesToBase64(List<int> bytes) => base64Encode(bytes);
}
