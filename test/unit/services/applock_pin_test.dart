// PIN 哈希 + 校验单测。
//
// SecureAppLockPinStorage 真实实例依赖 FlutterSecureStorage（platform channel），
// 测试里跑不了。所以用一个内存版 InMemoryPinStorage（实现同样接口）来覆盖
// hash + verify + clear + has 这条逻辑路径。再单独测 SecureAppLockPinStorage.hashPin
// 静态方法保证 hash 函数本身正确（这部分无 platform 依赖）。

import 'package:beeassets/services/applock/applock_pin_storage.dart';
import 'package:flutter_test/flutter_test.dart';

class _InMemoryPinStorage implements AppLockPinStorage {
  String? _hash;

  @override
  Future<bool> hasPin() async => _hash != null && _hash!.isNotEmpty;

  @override
  Future<void> setPin(String pin) async {
    _hash = SecureAppLockPinStorage.hashPin(pin);
  }

  @override
  Future<bool> verifyPin(String pin) async {
    if (_hash == null) return false;
    return _hash == SecureAppLockPinStorage.hashPin(pin);
  }

  @override
  Future<void> clearPin() async => _hash = null;
}

void main() {
  group('SecureAppLockPinStorage.hashPin（静态 SHA-256）', () {
    test('相同 PIN → 相同 hash', () {
      final a = SecureAppLockPinStorage.hashPin('1234');
      final b = SecureAppLockPinStorage.hashPin('1234');
      expect(a, b);
    });

    test('不同 PIN → 不同 hash', () {
      final a = SecureAppLockPinStorage.hashPin('1234');
      final b = SecureAppLockPinStorage.hashPin('5678');
      expect(a, isNot(equals(b)));
    });

    test('hash 是 64 位 hex 字符（SHA-256）', () {
      final h = SecureAppLockPinStorage.hashPin('0000');
      expect(h.length, 64);
      expect(RegExp(r'^[0-9a-f]+$').hasMatch(h), isTrue);
    });

    test('PIN 为空 → 仍能产生确定的 hash（长度 64）', () {
      // 边界：UI 不应允许空 PIN，但 hash 函数本身要稳定
      final h = SecureAppLockPinStorage.hashPin('');
      expect(h.length, 64);
    });
  });

  group('PinStorage 接口语义（用 in-memory 测试）', () {
    late AppLockPinStorage storage;

    setUp(() {
      storage = _InMemoryPinStorage();
    });

    test('初始状态 hasPin = false', () async {
      expect(await storage.hasPin(), isFalse);
    });

    test('setPin 后 hasPin = true，verifyPin 同 PIN 返 true', () async {
      await storage.setPin('1234');
      expect(await storage.hasPin(), isTrue);
      expect(await storage.verifyPin('1234'), isTrue);
    });

    test('verifyPin 错 PIN 返 false', () async {
      await storage.setPin('1234');
      expect(await storage.verifyPin('5678'), isFalse);
    });

    test('setPin 后再 setPin 覆盖旧 PIN', () async {
      await storage.setPin('1234');
      await storage.setPin('9999');
      expect(await storage.verifyPin('1234'), isFalse);
      expect(await storage.verifyPin('9999'), isTrue);
    });

    test('clearPin 后 hasPin = false 且 verifyPin 全 false', () async {
      await storage.setPin('1234');
      await storage.clearPin();
      expect(await storage.hasPin(), isFalse);
      expect(await storage.verifyPin('1234'), isFalse);
    });

    test('未 setPin 时 verifyPin 直接返 false（不抛错）', () async {
      expect(await storage.verifyPin('1234'), isFalse);
    });
  });
}
