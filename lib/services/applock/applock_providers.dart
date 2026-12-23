// App Lock 的 Riverpod 状态。
//
// 三层：
//   1. appLockServiceProvider —— 单例 LocalAuthAppLockService
//   2. appLockEnabledProvider —— 从 SettingsRepository 派生 + setter（持久化到 Drift）
//   3. appLockedProvider —— 内存态"当前是否锁定"（冷启时 = enabled，
//      解锁后 = false，任务栏切后台超时再切回时重置为 true）

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../data/repositories/settings_repository.dart';
import '../../data/settings_stream_provider.dart';
import 'applock_pin_storage.dart';
import 'applock_service.dart';

final appLockServiceProvider = Provider<AppLockService>((ref) {
  return LocalAuthAppLockService();
});

final appLockPinStorageProvider = Provider<AppLockPinStorage>((ref) {
  return SecureAppLockPinStorage();
});

/// 设备生物识别能力 —— LockScreen 用这个决定渲染哪种视图。
/// FutureProvider 只首次启动时计算，缓存给整个会话。
final biometricKindProvider = FutureProvider<BiometricKind>((ref) {
  return ref.watch(appLockServiceProvider).detectKind();
});

/// 从 settingsStreamProvider 派生 enabled bool。
final appLockEnabledProvider = Provider<bool>((ref) {
  final settings = ref.watch(settingsStreamProvider).valueOrNull;
  return settings?.appLockEnabled ?? false;
});

/// 写持久化的 setter helper。
class AppLockSettingsController {
  AppLockSettingsController(this._repo);
  final SettingsRepository _repo;

  Future<void> setEnabled(bool enabled) => _repo.setAppLockEnabled(enabled);
}

final appLockSettingsControllerProvider =
    Provider<AppLockSettingsController>((ref) {
  return AppLockSettingsController(ref.watch(settingsRepositoryProvider));
});

/// 锁定状态 Notifier —— 启动时 = enabled；用户认证成功后变 false 直到下次锁定。
///
/// 触发"重新锁定"的事件（监听 AppLifecycleState）：
///   · paused（切后台）→ 记 backgroundedAt timestamp
///   · resumed（回前台）→ 如果 backgroundedAt > 30 秒前，重新锁
///
/// 冷启动 = 必须重新解锁（Notifier 重新构造，state 默认 enabled）
class AppLockedNotifier extends Notifier<bool> {
  DateTime? _backgroundedAt;

  /// 后台多久后回前台需要重新锁。
  ///
  /// 选 5 秒的考量：
  ///   · 资产 app 比 banking 类（默认 30s）更需要严格——金额可视，隐私重
  ///   · 拉通知中心 / 切控制中心通常 1-3 秒切回（< 5s）→ 不锁，UX 顺
  ///   · 真切到别的 app / Home 通常 ≥ 5s → 锁
  ///   · 太短（< 3s）会因为 iOS 系统弹框（如来电）频繁触发误锁
  static const _backgroundLockThreshold = Duration(seconds: 5);

  @override
  bool build() {
    // 启动时初始锁定状态 = appLockEnabled（开了就锁，没开就免）
    return ref.watch(appLockEnabledProvider);
  }

  /// 用户成功通过 Face ID / 密码验证后调。
  void unlock() {
    state = false;
    _backgroundedAt = null;
  }

  /// 主动锁（比如用户在 Settings 关再开 App Lock）。
  void lock() {
    state = ref.read(appLockEnabledProvider);
    _backgroundedAt = null;
  }

  /// AppLifecycleState 监听器调。
  void onLifecycleChange(AppLifecycleState state) {
    final enabled = ref.read(appLockEnabledProvider);
    if (!enabled) return;

    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
        _backgroundedAt ??= DateTime.now();
      case AppLifecycleState.resumed:
        final since = _backgroundedAt;
        if (since != null &&
            DateTime.now().difference(since) >= _backgroundLockThreshold) {
          this.state = true; // 重新锁
        }
        _backgroundedAt = null;
      case AppLifecycleState.detached:
        // 不处理（app 即将销毁，下次冷启 build() 会重新锁）
        break;
    }
  }
}

final appLockedProvider =
    NotifierProvider<AppLockedNotifier, bool>(AppLockedNotifier.new);
