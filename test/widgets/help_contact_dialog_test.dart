// 「帮助与反馈」对话框的布局回归测试。
//
// 邮箱是这个对话框里唯一要读、要复制的内容，必须完整待在一行里。
// 在 360 / 393 这类常见宽度的手机上，一行放不下「邮箱 + Copy email」两个控件 ——
// 这时应该让「Copy email」换到下一行，而不是把邮箱从中间折断
// （修之前是 sunxiaoyes@outlo / ok.com）。
//
// 用英文界面测：中文标签的宽度取决于机器上有没有中文字体，CI 上不稳定；
// 英文用 SDK 自带的 Roboto，各平台度量一致。邮箱用的等宽字体 Menlo 只有 iOS 有，
// 这里用 Roboto 顶替（比 Menlo 窄）：Roboto 都放不下，真机更放不下。

import 'dart:io';

import 'package:beeassets/app/router/routes.dart';
import 'package:beeassets/data/database.dart';
import 'package:beeassets/features/settings/presentation/pages/settings_page.dart';
import 'package:beeassets/l10n/app_localizations.dart';
import 'package:beeassets/theme/accent_palettes.dart';
import 'package:beeassets/theme/app_theme.dart';
import 'package:beeassets/widgets/widgets.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../helpers/app_overrides.dart';
import '../helpers/widget_teardown.dart' as wt;

/// 把 SDK 自带的 Roboto 加载成界面字体；邮箱指定的等宽字体 Menlo 也用它顶替。
///
/// 测试默认的替代字体每个字形都是方块，宽度与真实字体无关；这里要判断的恰恰是
/// 「邮箱在真实字宽下放不放得下一行」，所以必须有真实度量。SDK 里找不到字体文件
/// 就跳过加载。
Future<void> _loadRealFont() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root == null) return;
  final file = File(
    '$root/bin/cache/artifacts/material_fonts/Roboto-Regular.ttf',
  );
  if (!file.existsSync()) return;
  final bytes = file.readAsBytesSync();
  for (final family in ['Roboto', 'Menlo']) {
    final loader = FontLoader(family)
      ..addFont(Future.value(ByteData.view(bytes.buffer)));
    await loader.load();
  }
}

ThemeData _realFontTheme() {
  final base = buildLightTheme(BeeAccentPalette.honey);
  return base.copyWith(textTheme: base.textTheme.apply(fontFamily: 'Roboto'));
}

Future<void> _openHelpDialog(
  WidgetTester tester,
  AppDatabase db,
  double width, {
  Locale locale = const Locale('en'),
}) async {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final router = GoRouter(
    initialLocation: AppRoutes.settings,
    routes: [
      GoRoute(
        path: AppRoutes.settings,
        builder: (_, __) => const SettingsPage(),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: await appOverrides(db),
      child: MaterialApp.router(
        theme: _realFontTheme(),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();

  final isZh = locale.languageCode == 'zh';
  final row = find.text(isZh ? '帮助与反馈' : 'Help & feedback');
  await tester.ensureVisible(row);
  await tester.pumpAndSettle();
  await tester.tap(row);
  await tester.pumpAndSettle();
  expect(find.text(isZh ? '联系我们' : 'Contact us'), findsOneWidget);
}

/// 「Copy email」胶囊（图标 + 文案）整体的外框。
Rect _chipRect(WidgetTester tester) {
  final label = find.text('Copy email');
  // 胶囊是 label 往上最近的一个 Container（带蜂蜜色底和圆角）
  final capsule =
      find.ancestor(of: label, matching: find.byType(Container)).first;
  final box = tester.renderObject<RenderBox>(capsule);
  return box.localToGlobal(Offset.zero) & box.size;
}

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  // 一行放不下「邮箱 + 胶囊」的宽度：胶囊换到邮箱下方
  for (final width in [360.0, 393.0]) {
    testWidgets(
      '${width.toInt()} 宽：邮箱完整待在一行，「Copy email」换到下一行',
      (tester) async {
        await tester.binding.runAsync(_loadRealFont);
        await _openHelpDialog(tester, db, width);

        final email = find.byType(SelectableText);
        expect(
          tester.widget<SelectableText>(email).data,
          'sunxiaoyes@outlook.com',
        );
        // 一行约 20 高；折成两行会翻倍
        expect(
          tester.getSize(email).height,
          lessThan(26),
          reason: '邮箱被折成了两行',
        );

        final emailRect = tester.getRect(email);
        final chipRect = _chipRect(tester);
        expect(
          chipRect.top,
          greaterThanOrEqualTo(emailRect.bottom),
          reason: '放不下时胶囊应该在邮箱下方：邮箱 $emailRect，胶囊 $chipRect',
        );
        // 换行后胶囊与邮箱左对齐（都在 @ 图标右侧）
        expect(chipRect.left, moreOrLessEquals(emailRect.left, epsilon: 0.5));

        // 两个按钮各按内容放不下一行时上下堆叠：主操作在上，两个都占满整行
        final cancelRect =
            tester.getRect(find.widgetWithText(BeeButton, 'Cancel'));
        final primaryRect =
            tester.getRect(find.widgetWithText(BeeButton, 'Open mail app'));
        expect(
          primaryRect.bottom,
          lessThanOrEqualTo(cancelRect.top),
          reason: '堆叠时主操作应该在上：主操作 $primaryRect，取消 $cancelRect',
        );
        expect(
          primaryRect.width,
          moreOrLessEquals(cancelRect.width, epsilon: 0.5),
        );
        expect(
          primaryRect.left,
          moreOrLessEquals(cancelRect.left, epsilon: 0.5),
        );

        await wt.disposeWidgetTree(tester);
      },
    );
  }

  testWidgets('430 宽：放得下时邮箱和「Copy email」仍在同一行', (tester) async {
    await tester.binding.runAsync(_loadRealFont);
    await _openHelpDialog(tester, db, 430);

    final email = find.byType(SelectableText);
    expect(tester.getSize(email).height, lessThan(26), reason: '邮箱被折成了两行');

    final emailRect = tester.getRect(email);
    final chipRect = _chipRect(tester);
    expect(chipRect.left, greaterThanOrEqualTo(emailRect.right));
    expect(
      chipRect.center.dy,
      moreOrLessEquals(emailRect.center.dy, epsilon: 1),
      reason: '同一行时两者应垂直居中对齐：邮箱 $emailRect，胶囊 $chipRect',
    );

    // 按钮并排，宽度按 取消 : 主操作 = 1 : 2
    final cancelRect = tester.getRect(find.widgetWithText(BeeButton, 'Cancel'));
    final primaryRect =
        tester.getRect(find.widgetWithText(BeeButton, 'Open mail app'));
    expect(cancelRect.right, lessThanOrEqualTo(primaryRect.left));
    expect(
      primaryRect.center.dy,
      moreOrLessEquals(cancelRect.center.dy, epsilon: 1),
    );
    expect(
      primaryRect.width,
      moreOrLessEquals(cancelRect.width * 2, epsilon: 1),
    );

    await wt.disposeWidgetTree(tester);
  });

  testWidgets('393 宽 · 中文：按钮仍并排（取消 : 打开邮件 app = 1 : 2）', (tester) async {
    await tester.binding.runAsync(_loadRealFont);
    await _openHelpDialog(tester, db, 393, locale: const Locale('zh'));

    final cancelRect = tester.getRect(find.widgetWithText(BeeButton, '取消'));
    final primaryRect =
        tester.getRect(find.widgetWithText(BeeButton, '打开邮件 app'));
    expect(cancelRect.right, lessThanOrEqualTo(primaryRect.left));
    expect(
      primaryRect.width,
      moreOrLessEquals(cancelRect.width * 2, epsilon: 1),
    );

    await wt.disposeWidgetTree(tester);
  });
}
