// AppLockPinStorage —— 用 flutter_secure_storage 存 SHA-256 哈希后的 PIN。
//
// 不存明文：即便 keychain/keystore 被绕过，攻击者拿到的也只是 hash 不能直接解锁。
// 4 位 PIN 的 hash 实际上 1 万种组合 brute-force 秒级破，但 PIN 主要防的是
// "借手机给朋友"这种社工场景，不是抗暴力——抗暴力靠 SQLCipher + AES-GCM 备份。

import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract class AppLockPinStorage {
  /// 把 PIN（明文，4 位数字串）做 SHA-256 + 持久化。
  Future<void> setPin(String pin);

  /// 比对 PIN 是否匹配。无 PIN 时返 false。
  Future<bool> verifyPin(String pin);

  /// 是否设置过 PIN。Settings App Lock toggle 上层用来判断是否需要走 setup。
  Future<bool> hasPin();

  /// 清除 PIN（用户关闭 App Lock 时调）。
  Future<void> clearPin();
}

class SecureAppLockPinStorage implements AppLockPinStorage {
  SecureAppLockPinStorage([FlutterSecureStorage? storage])
      : _storage = storage ??
            const FlutterSecureStorage(
              iOptions: IOSOptions(
                accessibility: KeychainAccessibility.first_unlock,
              ),
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
            );

  static const _key = 'bee_app_lock_pin_hash_v1';

  final FlutterSecureStorage _storage;

  /// SHA-256 哈希。每次 setPin 用同样函数，verifyPin 比较 hash。
  static String hashPin(String pin) {
    return sha256.convert(utf8.encode(pin)).toString();
  }

  @override
  Future<void> setPin(String pin) async {
    await _storage.write(key: _key, value: hashPin(pin));
  }

  @override
  Future<bool> verifyPin(String pin) async {
    final stored = await _storage.read(key: _key);
    if (stored == null || stored.isEmpty) return false;
    return stored == hashPin(pin);
  }

  @override
  Future<bool> hasPin() async {
    final stored = await _storage.read(key: _key);
    return stored != null && stored.isNotEmpty;
  }

  @override
  Future<void> clearPin() => _storage.delete(key: _key);
}
