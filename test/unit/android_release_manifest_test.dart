// Android 主清单的发布期守卫。
//
// debug / profile 构建由 `src/debug/`、`src/profile/` 下的清单补上 INTERNET 权限，
// 所以本地调试时网络一直正常；release 构建只合并 `src/main/` 和各插件的清单。
// 以前 INTERNET 是 Sentry / PostHog / RevenueCat 的插件清单顺带合并进来的，
// 2026-12 移除这三个 SDK 后 release 包就没了联网权限——行情 / 汇率请求全部失败，
// 而 debug 包和 `flutter test` 都发现不了（0.8.0 出包前对比 0.7.1 的 APK 才查出来）。
//
// 所以这里直接读主清单：release 需要的权限必须由主清单自己声明。

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  late String manifest;

  setUpAll(() {
    final source = File(
      'android/app/src/main/AndroidManifest.xml',
    ).readAsStringSync();
    // 去掉注释：被注释掉的权限不算声明
    manifest = source.replaceAll(RegExp(r'<!--[\s\S]*?-->'), '');
  });

  group('Android 主清单（release 构建）', () {
    test('声明了 INTERNET 权限', () {
      expect(
        manifest,
        contains('android:name="android.permission.INTERNET"'),
        reason: '行情 / 汇率请求需要联网；不能依赖插件的清单顺带合并',
      );
    });
  });
}
