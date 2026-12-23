// 设置页 / 备份导出页「全功能免费」回归测试。
//
// 付费墙移除后应满足：
//   · 备份导出 / 导入 / App 锁 直接可用 —— 点了就进对应页面，不经过任何升级流程
//   · 设置页不再有订阅状态卡、PRO 徽章、升级入口
//   · 新增「关于 → 开源项目」入口

import 'package:beeassets/app/router/routes.dart';
import 'package:beeassets/data/database.dart';
import 'package:beeassets/data/repositories/settings_repository.dart';
import 'package:beeassets/features/settings/presentation/pages/backup_export_page.dart';
import 'package:beeassets/features/settings/presentation/pages/settings_page.dart';
import 'package:beeassets/l10n/app_localizations.dart';
import 'package:beeassets/theme/accent_palettes.dart';
import 'package:beeassets/theme/app_theme.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../helpers/app_overrides.dart';
import '../helpers/widget_teardown.dart';

/// 目标页占位 —— 用来断言「确实跳到了这个子路由，而不是别的页面」。
class _Destination extends StatelessWidget {
  const _Destination(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Center(child: Text(label)));
  }
}

/// 最小路由表：只挂设置页 + 它的两个备份子路由（路径 / name 用真实的
/// AppRoutes 常量，保证和 app_router.dart 里注册的一致）。
List<RouteBase> _settingsRoutes() => [
      GoRoute(
        path: AppRoutes.settings,
        builder: (_, __) => const SettingsPage(),
        routes: [
          GoRoute(
            path: 'backup/export',
            name: AppRoutes.nBackupExport,
            builder: (_, __) => const _Destination('dst:backup-export'),
          ),
          GoRoute(
            path: 'backup/import',
            name: AppRoutes.nBackupImport,
            builder: (_, __) => const _Destination('dst:backup-import'),
          ),
          GoRoute(
            path: 'gateway',
            name: AppRoutes.nQuoteGateway,
            builder: (_, __) => const _Destination('dst:quote-gateway'),
          ),
        ],
      ),
    ];

Future<void> _pump(
  WidgetTester tester,
  AppDatabase db, {
  required List<RouteBase> routes,
  required String initialLocation,
}) async {
  // 视口拉高到能容纳设置页的全部 section，断言时不用滚动。
  useTallViewport(tester);
  final router = GoRouter(
    initialLocation: initialLocation,
    routes: routes,
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: await appOverrides(db),
      child: MaterialApp.router(
        theme: buildLightTheme(BeeAccentPalette.honey),
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// 任何订阅 / 付费墙文案都不该出现在界面上。
void _expectNoPaywallCopy(WidgetTester tester) {
  expect(find.text('PRO'), findsNothing);
  expect(find.textContaining('升级'), findsNothing);
  expect(find.textContaining('订阅'), findsNothing);
  expect(find.textContaining('免费版'), findsNothing);
}

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  group('SettingsPage', () {
    testWidgets('没有订阅卡 / PRO 徽章，三项数据功能 + 开源入口都在', (tester) async {
      await _pump(
        tester,
        db,
        routes: _settingsRoutes(),
        initialLocation: AppRoutes.settings,
      );

      _expectNoPaywallCopy(tester);

      // 数据 section：备份导出 / 导入 / App 锁 都在
      expect(find.text('导出备份'), findsOneWidget);
      expect(find.text('导入备份'), findsOneWidget);
      expect(find.text('App 锁'), findsOneWidget);

      // App 锁是真 toggle 行：行内有开关（开关本体是个 AnimatedContainer），
      // 而不是「点了去升级」的普通行。拿同 section 的「导入备份」普通行做对照。
      Finder rowOf(String title) => find.ancestor(
            of: find.text(title),
            matching: find.byType(InkWell),
          );
      expect(
        find.descendant(
          of: rowOf('App 锁'),
          matching: find.byType(AnimatedContainer),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: rowOf('导入备份'),
          matching: find.byType(AnimatedContainer),
        ),
        findsNothing,
      );

      // 关于 section：开源入口
      expect(find.text('开源项目'), findsOneWidget);
      expect(find.textContaining('GitHub'), findsOneWidget);

      await disposeWidgetTree(tester);
    });

    testWidgets('点「导出备份」直接进导出页（不经过升级流程）', (tester) async {
      await _pump(
        tester,
        db,
        routes: _settingsRoutes(),
        initialLocation: AppRoutes.settings,
      );

      await tester.tap(find.text('导出备份'));
      await tester.pumpAndSettle();

      expect(find.text('dst:backup-export'), findsOneWidget);
      expect(find.byType(SettingsPage), findsNothing);

      await disposeWidgetTree(tester);
    });

    testWidgets('点「导入备份」直接进导入页（不经过升级流程）', (tester) async {
      await _pump(
        tester,
        db,
        routes: _settingsRoutes(),
        initialLocation: AppRoutes.settings,
      );

      await tester.tap(find.text('导入备份'));
      await tester.pumpAndSettle();

      expect(find.text('dst:backup-import'), findsOneWidget);
      expect(find.byType(SettingsPage), findsNothing);

      await disposeWidgetTree(tester);
    });
    testWidgets('「行情网关」行：默认显示官方网关，点击进入网关页', (tester) async {
      await _pump(
        tester,
        db,
        routes: _settingsRoutes(),
        initialLocation: AppRoutes.settings,
      );

      expect(find.text('行情网关'), findsOneWidget);
      expect(find.text('使用官方公共网关'), findsOneWidget);

      await tester.tap(find.text('行情网关'));
      await tester.pumpAndSettle();

      expect(find.text('dst:quote-gateway'), findsOneWidget);

      await disposeWidgetTree(tester);
    });

    testWidgets('「行情网关」行：设了自建网关后副标题显示自建地址', (tester) async {
      await SettingsRepository(db)
          .setQuoteGatewayUrl('https://mine.example.com');

      await _pump(
        tester,
        db,
        routes: _settingsRoutes(),
        initialLocation: AppRoutes.settings,
      );

      expect(find.text('自建网关 · mine.example.com'), findsOneWidget);
      expect(find.text('使用官方公共网关'), findsNothing);

      await disposeWidgetTree(tester);
    });
  });

  group('BackupExportPage', () {
    testWidgets('直接显示密码表单（不再有 Pro 门禁卡）', (tester) async {
      await _pump(
        tester,
        db,
        routes: [
          GoRoute(path: '/', builder: (_, __) => const BackupExportPage()),
        ],
        initialLocation: '/',
      );

      _expectNoPaywallCopy(tester);

      expect(find.byType(BackupExportPage), findsOneWidget);
      expect(find.byType(TextField), findsNWidgets(2));
      expect(find.text('备份密码'), findsOneWidget);
      expect(find.text('再次输入密码'), findsOneWidget);
      expect(find.text('创建备份'), findsOneWidget);

      await disposeWidgetTree(tester);
    });
  });
}
