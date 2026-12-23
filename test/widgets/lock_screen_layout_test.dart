// 锁屏布局回归测试：hero（logo / 标题 / 标语 / 摘要卡）与下方的解锁区
// （生物识别按钮 或 PIN 键盘）在任何屏高下都不能重叠，也不能溢出。
//
// 回归背景：解锁区用 Positioned(bottom: 60) 浮在从顶部排下来的 hero 上面，两边
// 互相不知道对方多高。PIN 键盘约 380px：
//   · 393×852：「Enter PIN」和四个圆点压在摘要卡底部
//   · 375×667（iPhone SE / 6 / 7 / 8）：键盘盖住标语和整张摘要卡
// 没有生物识别的设备、以及用户点「使用 PIN 解锁」时都会进 PIN 视图。

import 'dart:io';

import 'package:beeassets/data/database.dart';
import 'package:beeassets/features/applock/presentation/pages/lock_screen.dart';
import 'package:beeassets/l10n/app_localizations.dart';
import 'package:beeassets/services/applock/applock_providers.dart';
import 'package:beeassets/services/applock/applock_service.dart';
import 'package:beeassets/services/price/price_providers.dart';
import 'package:beeassets/theme/accent_palettes.dart';
import 'package:beeassets/theme/app_theme.dart';
import 'package:beeassets/widgets/pin_entry_pad.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_overrides.dart';
import '../helpers/fake_price_service.dart';
import '../helpers/widget_teardown.dart';

class _NeverAuthenticates implements AppLockService {
  @override
  Future<BiometricKind> detectKind() async => BiometricKind.none;

  @override
  Future<bool> authenticate({required String reason}) async => false;
}

/// 把 Flutter SDK 自带的 Roboto 加载进来当字体。
///
/// 测试默认的替代字体每个字形都是等宽方块，比真实字体又宽又高：英文标语会多折
/// 一行、大标题多占几十像素，hero 凭空高出约 90px，「放得下」的断言就不准了。
/// 布局测试要的是真实字体度量。SDK 里找不到这个文件就跳过（断言照样跑，只是偏严）。
Future<void> _loadRealFont() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root == null) return;
  final file = File(
    '$root/bin/cache/artifacts/material_fonts/Roboto-Regular.ttf',
  );
  if (!file.existsSync()) return;
  final bytes = file.readAsBytesSync();
  // 'Georgia' 是锁屏大标题指定的字体；用同一份 Roboto 顶上，度量才接近真机
  for (final family in ['Roboto', 'Georgia']) {
    final loader = FontLoader(family)
      ..addFont(Future.value(ByteData.view(bytes.buffer)));
    await loader.load();
  }
}

const _tagline = 'Tend to your wealth, like bees tend to honey.';
const _teaserLabel = 'PORTFOLIO · LAST SEEN';
const _title = 'BeeAssets';
const _enterPin = 'Enter PIN';
const _usePin = 'Use PIN instead';

ThemeData get _realFontTheme {
  final base = buildDarkTheme(BeeAccentPalette.honey);
  return base.copyWith(textTheme: base.textTheme.apply(fontFamily: 'Roboto'));
}

/// 固定推进若干帧。生物识别视图的脉冲动画一直在跑（AnimationController.repeat），
/// pumpAndSettle 永远等不到头，所以这里不用它。
Future<void> pumpFrames(WidgetTester tester) async {
  await tester.pump(); // 首帧
  await tester.pump(const Duration(milliseconds: 100)); // postFrame：自动认证
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
}

void main() {
  late AppDatabase db;

  setUpAll(_loadRealFont);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async => db.close());

  /// 渲染锁屏。[safe] 是系统安全区（刘海 / Home 指示条），和真机一致地吃掉可用高度。
  Future<void> pumpLock(
    WidgetTester tester, {
    required Size size,
    EdgeInsets safe = EdgeInsets.zero,
    required BiometricKind kind,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    tester.view.padding = FakeViewPadding(
      top: safe.top,
      bottom: safe.bottom,
    );
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPadding);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...await appOverrides(db),
          priceServiceProvider.overrideWithValue(FakePriceService({})),
          appLockServiceProvider.overrideWithValue(_NeverAuthenticates()),
          biometricKindProvider.overrideWith((ref) async => kind),
        ],
        child: MaterialApp(
          theme: _realFontTheme,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const LockScreen(),
        ),
      ),
    );
    await pumpFrames(tester);
  }

  /// hero 最后一个可见元素的底边：有标语就是标语，否则是大标题。
  double heroBottom(WidgetTester tester) {
    final tagline = find.text(_tagline);
    if (tagline.evaluate().isNotEmpty) {
      return tester.getBottomLeft(tagline).dy;
    }
    return tester.getBottomLeft(find.text(_title, findRichText: true)).dy;
  }

  /// 解锁区最上面那个元素的顶边。
  double unlockTop(WidgetTester tester, BiometricKind kind) {
    if (kind == BiometricKind.none) {
      return tester.getTopLeft(find.text(_enterPin)).dy;
    }
    final icon =
        kind == BiometricKind.faceId ? Icons.face_outlined : Icons.fingerprint;
    return tester.getTopLeft(find.byIcon(icon)).dy;
  }

  void expectClean(WidgetTester tester, BiometricKind kind) {
    // 没有布局溢出之类的异常
    expect(tester.takeException(), isNull);
    // hero 与解锁区不重叠
    expect(
      heroBottom(tester),
      lessThanOrEqualTo(unlockTop(tester, kind)),
      reason: 'hero 压到了解锁区',
    );
  }

  // 常见机型：可用高度 = 屏高 − 安全区
  const modernPhone = Size(393, 852);
  const modernSafe = EdgeInsets.only(top: 59, bottom: 34);
  const smallPhone = Size(375, 667);
  const smallSafe = EdgeInsets.only(top: 20);

  group('PIN 视图（没有生物识别的设备）', () {
    testWidgets('393×852：不重叠，摘要卡让位', (tester) async {
      await pumpLock(
        tester,
        size: modernPhone,
        safe: modernSafe,
        kind: BiometricKind.none,
      );

      expectClean(tester, BiometricKind.none);
      expect(find.byType(NumberPad), findsOneWidget);
      // PIN 视图下不显示摘要卡 —— 键盘比摘要卡重要
      expect(find.text(_teaserLabel), findsNothing);
      // 标语还在
      expect(find.text(_tagline), findsOneWidget);

      await disposeWidgetTree(tester);
    });

    testWidgets('375×667（iPhone SE / 8）：不重叠、不溢出', (tester) async {
      await pumpLock(
        tester,
        size: smallPhone,
        safe: smallSafe,
        kind: BiometricKind.none,
      );

      expectClean(tester, BiometricKind.none);
      expect(find.byType(NumberPad), findsOneWidget);
      expect(find.text(_teaserLabel), findsNothing);
      // 小屏 + PIN：标语也收起，但大标题还在
      expect(find.text(_tagline), findsNothing);
      expect(find.text(_title, findRichText: true), findsOneWidget);

      await disposeWidgetTree(tester);
    });

    testWidgets('键盘最下面一排不被裁掉', (tester) async {
      await pumpLock(
        tester,
        size: smallPhone,
        safe: smallSafe,
        kind: BiometricKind.none,
      );

      final pad = tester.getRect(find.byType(NumberPad));
      expect(pad.bottom, lessThanOrEqualTo(667 - 20));

      await disposeWidgetTree(tester);
    });
  });

  group('生物识别视图', () {
    for (final kind in [BiometricKind.faceId, BiometricKind.fingerprint]) {
      testWidgets('393×852 / ${kind.name}：显示摘要卡，不重叠', (tester) async {
        await pumpLock(tester, size: modernPhone, safe: modernSafe, kind: kind);

        expectClean(tester, kind);
        expect(find.text(_teaserLabel), findsOneWidget);
        expect(find.byType(NumberPad), findsNothing);

        await disposeWidgetTree(tester);
      });

      testWidgets('393×852 / ${kind.name}：点「使用 PIN」后摘要卡让位，不重叠', (
        tester,
      ) async {
        await pumpLock(
          tester,
          size: modernPhone,
          safe: modernSafe,
          kind: kind,
        );
        expect(find.text(_teaserLabel), findsOneWidget);

        await tester.tap(find.text(_usePin));
        await pumpFrames(tester);

        expect(find.byType(NumberPad), findsOneWidget);
        expect(find.text(_teaserLabel), findsNothing);
        expectClean(tester, BiometricKind.none);

        await disposeWidgetTree(tester);
      });

      testWidgets('375×667 / ${kind.name}：不重叠、不溢出', (tester) async {
        await pumpLock(
          tester,
          size: smallPhone,
          safe: smallSafe,
          kind: kind,
        );

        expectClean(tester, kind);

        await disposeWidgetTree(tester);
      });
    }
  });
}
