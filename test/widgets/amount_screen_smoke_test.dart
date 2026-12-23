// AmountScreen 烟雾测试 —— 保证两种模式（单金额 / 数量+成本）都能正常布局、
// 无 `!_debugDoingThisLayout` 或其他渲染断言。
//
// 这里只 pump 一次 + 等帧稳定，不做交互验证（更细粒度单测见
// add_asset_provider_test.dart）。

import 'package:beeassets/core/enums/asset_category.dart';
import 'package:beeassets/data/database.dart';
import 'package:beeassets/features/add_asset/presentation/widgets/amount_screen.dart';
import 'package:beeassets/features/add_asset/providers/add_asset_provider.dart';
import 'package:beeassets/l10n/app_localizations.dart';
import 'package:beeassets/theme/app_theme.dart';
import 'package:beeassets/theme/accent_palettes.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_overrides.dart';
import '../helpers/widget_teardown.dart';

Future<Widget> _harness(AppDatabase db) async {
  return ProviderScope(
    overrides: await appOverrides(db),
    child: MaterialApp(
      theme: buildLightTheme(BeeAccentPalette.honey),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('zh'),
      home: const Scaffold(body: AmountScreen()),
    ),
  );
}

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  testWidgets('stock 类进入 qty+cost 模式能正常渲染', (tester) async {
    await tester.pumpWidget(await _harness(db));
    // AmountScreen 挂载时 category 为 null，会渲染 SizedBox.shrink
    expect(find.byType(AmountScreen), findsOneWidget);

    // 通过 Riverpod 设 stock category + skipSearch 让其进入 form 步
    final container = ProviderScope.containerOf(
      tester.element(find.byType(AmountScreen)),
    );
    final notifier = container.read(addAssetProvider.notifier);
    notifier.selectCategory(AssetCategory.stock);
    notifier.skipSearch();
    notifier.setSymbol('NVDA');
    notifier.setDisplayName('NVIDIA');
    // 脉冲 cursor / 点是 repeat 动画，pumpAndSettle 会 timeout；用 pump 即可。
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));

    // 关键断言：没有 !_debugDoingThisLayout 之类的渲染异常
    expect(tester.takeException(), isNull);
    // 关键 UI 元素都在。label 有 uppercase 化所以 findsWidgets 容错。
    expect(find.text('NVDA'), findsWidgets);
    expect(find.textContaining('数量'), findsWidgets);
    expect(find.textContaining('成本价'), findsWidgets);
    await disposeWidgetTree(tester);
  });

  testWidgets('cash 类进入单金额模式能正常渲染', (tester) async {
    await tester.pumpWidget(await _harness(db));
    final container = ProviderScope.containerOf(
      tester.element(find.byType(AmountScreen)),
    );
    final notifier = container.read(addAssetProvider.notifier);
    notifier.selectCategory(AssetCategory.cash);
    notifier.skipSearch();
    notifier.setSymbol('USD');
    notifier.setDisplayName('US Dollar');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));

    expect(tester.takeException(), isNull);
    // 单金额模式的快捷 chip 标签之一
    expect(find.textContaining('1'), findsWidgets);
    await disposeWidgetTree(tester);
  });
}
