import Flutter
import UIKit
import workmanager

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // 本地通知：设为 UNUserNotificationCenter delegate，前台也能展示通知
    // （flutter_local_notifications 会转发到 Dart 回调）。
    if #available(iOS 10.0, *) {
      UNUserNotificationCenter.current().delegate = self as UNUserNotificationCenterDelegate
    }
    GeneratedPluginRegistrant.register(with: self)

    // 后台波动检测：让 bg isolate 能注册插件（DB / secure_storage / dio）+
    // 开启传统 background fetch（系统机会性调度，尽力）。
    WorkmanagerPlugin.setPluginRegistrantCallback { registry in
      GeneratedPluginRegistrant.register(with: registry)
    }
    UIApplication.shared.setMinimumBackgroundFetchInterval(TimeInterval(15 * 60))

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
