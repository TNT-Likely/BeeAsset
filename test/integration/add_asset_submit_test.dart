// Widget integration test —— ConfirmScreen「确认添加」全链路（持仓无上限）。
//
// 付费墙移除前，这里是「第 6 条资产触发 paywall toast」的门禁用例；现在反过来
// 验证：库里已有 5 条（曾经的免费版上限）时，第 6 条照常落库、触发
// onSubmitted，且界面上不出现任何升级 / 上限提示。

import 'package:beeassets/core/enums/asset_category.dart';
import 'package:beeassets/data/database.dart';
import 'package:beeassets/data/repositories/asset_repository.dart';
import 'package:beeassets/features/add_asset/presentation/widgets/confirm_screen.dart';
import 'package:beeassets/features/add_asset/providers/add_asset_provider.dart';
import 'package:beeassets/l10n/app_localizations.dart';
import 'package:beeassets/theme/accent_palettes.dart';
import 'package:beeassets/theme/app_theme.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_overrides.dart';

void main() {
  testWidgets('已有 5 条时第 6 条照常提交：落库 + onSubmitted，无升级提示', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    // 种 5 条 asset —— 正好是旧的免费版上限
    final repo = AssetRepository(db);
    for (var i = 0; i < 5; i++) {
      await repo.insert(
        symbol: 'S$i',
        displayName: 'S$i',
        category: AssetCategory.cash,
        quantity: '1',
        costPrice: '1',
        currency: 'CNY',
      );
    }

    final container = ProviderContainer(overrides: await appOverrides(db));
    addTearDown(container.dispose);

    // 把 provider 状态推到 confirm step
    final notifier = container.read(addAssetProvider.notifier);
    notifier
      ..selectCategory(AssetCategory.cash)
      ..skipSearch()
      ..setSymbol('SIXTH')
      ..setDisplayName('Sixth')
      ..setAmount('100');
    expect(notifier.goToConfirm(), isTrue);

    var submitted = 0;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildLightTheme(BeeAccentPalette.honey),
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ConfirmScreen(onSubmitted: () => submitted++),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 点"确认添加"
    expect(find.text('确认添加'), findsOneWidget);
    await tester.tap(find.text('确认添加'));
    await tester.pumpAndSettle();

    // 第 6 条写进去了，并且回调了成功
    expect(await repo.count(), 6);
    expect(submitted, 1);

    // 没有任何付费墙残留：无 error、无升级 / 上限文案
    final s = container.read(addAssetProvider);
    expect(s.error, isNull);
    expect(s.step, AddAssetStep.category); // 提交成功后 state 复位
    expect(find.textContaining('免费版'), findsNothing);
    expect(find.textContaining('升级'), findsNothing);
    expect(find.text('PRO'), findsNothing);
  });
}
