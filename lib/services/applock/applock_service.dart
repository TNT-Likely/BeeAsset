// AppLockService —— `local_auth` 的薄封装，负责生物识别能力检测 + 弹框。
//
// 设计要点：
// 1. authenticate() 失败 / 取消 → 返 false，UI 留在 LockScreen 等用户重试
// 2. detectKind() 决定 LockScreen 用哪种视图（Face ID / 指纹 / PIN）—— 按
//    设备能力静态决定，不随失败次数切换。
// 3. 锁状态由 AppLockedNotifier 在内存里管。

import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';

/// LockScreen 应该用哪种解锁视图。
enum BiometricKind {
  /// iOS Face ID。
  faceId,

  /// iOS Touch ID 或 Android 指纹（含 Android face unlock，因为 Android
  /// 只能区分 strong/weak 不能区分类型，统一当指纹）。
  fingerprint,

  /// 设备没注册任何生物识别 → LockScreen 走 PIN 输入。
  none,
}

abstract class AppLockService {
  /// 探测设备生物识别能力。LockScreen 用这个决定渲染哪种视图。
  Future<BiometricKind> detectKind();

  /// 弹原生生物识别认证。
  /// 失败 / 用户取消 / 没设备 → false（不抛异常）。
  /// biometricOnly=true 让失败时**不**自动弹系统密码框，留给 LockScreen
  /// 自己处理重试 / 不触发 PIN 切换（按主理人取舍）。
  Future<bool> authenticate({required String reason});
}

class LocalAuthAppLockService implements AppLockService {
  LocalAuthAppLockService([LocalAuthentication? auth])
      : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  @override
  Future<BiometricKind> detectKind() async {
    try {
      final supported = await _auth.isDeviceSupported();
      if (!supported) return BiometricKind.none;
      final canCheck = await _auth.canCheckBiometrics;
      if (!canCheck) return BiometricKind.none;
      final enrolled = await _auth.getAvailableBiometrics();
      if (enrolled.isEmpty) return BiometricKind.none;
      // iOS 能精确区分；Android 只回 strong/weak，统一当指纹。
      if (enrolled.contains(BiometricType.face)) return BiometricKind.faceId;
      return BiometricKind.fingerprint;
    } catch (_) {
      return BiometricKind.none;
    }
  }

  @override
  Future<bool> authenticate({required String reason}) async {
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
          useErrorDialogs: true,
        ),
      );
    } catch (e, st) {
      // 常见原因：Android Manifest 缺 USE_BIOMETRIC、Activity 不是 FragmentActivity、
      // 用户取消、超时锁死等。debugPrint 仅 debug 模式输出。
      debugPrint('[AppLock] authenticate failed: $e\n$st');
      return false;
    }
  }
}
