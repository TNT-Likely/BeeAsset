// Widget 测试收尾工具。
//
// 用法：测试体最后一步 `await disposeWidgetTree(tester);`
//
// 为什么需要：主题 / 币种 / App Lock 等 Notifier 会 `ref.listen(settingsStreamProvider)`
// （Drift 流）。如果把 ProviderScope 留给 flutter_test 在收尾阶段才 dispose，
// Drift 取消流时会排一个 zero-duration timer，而框架收尾用的 `pump()` 不推进
// 时间 → 报 "A Timer is still pending even after the widget tree was disposed"，
// 之后 tearDown 里的 `db.close()` 还会卡死不返回（整个测试进程挂住）。
//
// 所以凡是「ProviderScope + 真实 Drift db」的 widget 测试，都要在测试体里
// 先卸载 widget 树，再推一帧把这个 timer 放掉。
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> disposeWidgetTree(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(milliseconds: 16));
}

/// 把测试视口拉成「足够高的一块屏」，让长列表（如设置页的全部 section）
/// 不滚动就全部可见，省去 scrollUntilVisible。
void useTallViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(430, 2600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}
