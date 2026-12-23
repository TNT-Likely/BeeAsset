// 行情网关设置页 Widget 测试：官方 / 自建两种状态的展示，以及测试连接、
// 保存、恢复默认三条操作路径。

import 'dart:async';

import 'package:beeassets/data/database.dart';
import 'package:beeassets/data/repositories/settings_repository.dart';
import 'package:beeassets/features/settings/presentation/pages/quote_gateway_page.dart';
import 'package:beeassets/l10n/app_localizations.dart';
import 'package:beeassets/services/price/gateway_health_check.dart';
import 'package:beeassets/services/price/price_providers.dart';
import 'package:beeassets/theme/accent_palettes.dart';
import 'package:beeassets/theme/app_theme.dart';
import 'package:beeassets/widgets/widgets.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../helpers/app_overrides.dart';
import '../helpers/widget_teardown.dart' as wt;

class _FakeHealthCheck implements GatewayHealthCheck {
  GatewayHealthResult result = const GatewayHealthResult.ok(
    latencyMs: 42,
    name: 'bee-gateway',
  );

  /// 设了它，「测试连接」就挂起，直到测试自己 complete —— 用来测进行中的状态。
  Completer<GatewayHealthResult>? pending;

  final requested = <String>[];

  @override
  Future<GatewayHealthResult> check(String gatewayUrl) {
    requested.add(gatewayUrl);
    return pending?.future ?? Future.value(result);
  }
}

const _homeMarker = 'dst:home';

class _Destination extends StatelessWidget {
  const _Destination(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Center(child: Text(label)));
  }
}

void main() {
  late AppDatabase db;
  late SettingsRepository repo;
  late _FakeHealthCheck health;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = SettingsRepository(db);
    health = _FakeHealthCheck();
  });

  tearDown(() async => db.close());

  /// 从「首页」push 进网关页 —— 页面保存 / 恢复默认后会 pop 回首页。
  Future<void> openGatewayPage(WidgetTester tester) async {
    wt.useTallViewport(tester);
    final router = GoRouter(
      initialLocation: '/home',
      routes: [
        GoRoute(
          path: '/home',
          builder: (_, __) => const _Destination(_homeMarker),
        ),
        GoRoute(
          path: '/gateway',
          builder: (_, __) => const QuoteGatewayPage(),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...await appOverrides(db),
          gatewayHealthCheckProvider.overrideWithValue(health),
        ],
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
    router.push('/gateway');
    await tester.pumpAndSettle();
    expect(find.byType(QuoteGatewayPage), findsOneWidget);
  }

  /// 操作成功会弹 toast（一个 3 秒的定时器）。让它自然消失，否则测试收尾时
  /// 会报「Timer is still pending」。
  Future<void> letToastExpire(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  }

  Future<void> close(WidgetTester tester) => wt.disposeWidgetTree(tester);

  Finder textField() => find.byType(TextField);

  String inputText(WidgetTester tester) =>
      tester.widget<TextField>(textField()).controller!.text;

  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(textField(), text);
    await tester.pump();
  }

  Future<void> tapButton(WidgetTester tester, String label) async {
    await tester.tap(find.widgetWithText(BeeButton, label));
    await tester.pumpAndSettle();
  }

  BeeButton button(WidgetTester tester, String label) =>
      tester.widget<BeeButton>(find.widgetWithText(BeeButton, label));

  testWidgets('默认状态：显示正在用官方网关，输入框为空，没有「恢复」按钮', (tester) async {
    await openGatewayPage(tester);

    expect(find.text('使用官方公共网关'), findsOneWidget);
    expect(inputText(tester), isEmpty);
    expect(find.text('恢复官方网关'), findsNothing);
    expect(find.text('如何自建行情网关'), findsOneWidget);

    await close(tester);
  });

  testWidgets('已设自建网关：输入框预填、显示自建地址、有「恢复」按钮', (tester) async {
    await repo.setQuoteGatewayUrl('https://mine.example.com');

    await openGatewayPage(tester);

    expect(inputText(tester), 'https://mine.example.com');
    expect(find.text('自建网关 · mine.example.com'), findsOneWidget);
    expect(find.text('使用官方公共网关'), findsNothing);
    expect(find.text('恢复官方网关'), findsOneWidget);

    await close(tester);
  });

  testWidgets('地址无法识别 → 保存被拦下并提示，不写库、不离开页面', (tester) async {
    await openGatewayPage(tester);

    await type(tester, 'https://');
    await tapButton(tester, '保存并启用');

    expect(find.text('这个地址无法识别，请检查后重试'), findsOneWidget);
    expect((await repo.read()).quoteGatewayUrl, isNull);
    expect(find.byType(QuoteGatewayPage), findsOneWidget);
    expect(find.text(_homeMarker), findsNothing);

    await close(tester);
  });

  testWidgets('地址与当前生效的一样 → 提示已在用，不重复写、不离开页面', (tester) async {
    await repo.setQuoteGatewayUrl('https://mine.example.com');

    await openGatewayPage(tester);
    await tapButton(tester, '保存并启用');

    expect(find.text('这个地址已经在用了'), findsOneWidget);
    expect((await repo.read()).quoteGatewayUrl, 'https://mine.example.com');
    expect(find.byType(QuoteGatewayPage), findsOneWidget);

    await close(tester);
  });

  testWidgets('保存：地址被归一化后写入设置，并返回上一页', (tester) async {
    await openGatewayPage(tester);

    // 误粘了接口后缀 + 末尾斜杠，也照常能用
    await type(tester, 'https://gw.example.com/health/');
    await tapButton(tester, '保存并启用');

    expect((await repo.read()).quoteGatewayUrl, 'https://gw.example.com');
    expect(find.byType(QuoteGatewayPage), findsNothing);
    expect(find.text(_homeMarker), findsOneWidget);

    await letToastExpire(tester);
    await close(tester);
  });

  testWidgets('「恢复官方网关」清掉自建地址并返回上一页', (tester) async {
    await repo.setQuoteGatewayUrl('https://mine.example.com');

    await openGatewayPage(tester);
    await tapButton(tester, '恢复官方网关');

    expect((await repo.read()).quoteGatewayUrl, isNull);
    expect(find.text(_homeMarker), findsOneWidget);

    await letToastExpire(tester);
    await close(tester);
  });

  testWidgets('已设自建网关时，清空输入框再保存 = 恢复官方网关', (tester) async {
    await repo.setQuoteGatewayUrl('https://mine.example.com');

    await openGatewayPage(tester);
    await type(tester, '   ');
    await tapButton(tester, '保存并启用');

    expect((await repo.read()).quoteGatewayUrl, isNull);
    expect(find.text(_homeMarker), findsOneWidget);

    await letToastExpire(tester);
    await close(tester);
  });

  testWidgets('测试连接成功：显示耗时，请求的是归一化后的地址；只测不存', (tester) async {
    await openGatewayPage(tester);

    await type(tester, 'gw.example.com/quote');
    await tapButton(tester, '测试连接');

    expect(health.requested, ['https://gw.example.com']);
    expect(find.text('连接正常 · 42 ms'), findsOneWidget);
    expect((await repo.read()).quoteGatewayUrl, isNull);
    expect(find.byType(QuoteGatewayPage), findsOneWidget);

    await close(tester);
  });

  testWidgets('测试连接失败：按失败类型给文案', (tester) async {
    health.result = const GatewayHealthResult.failed(
      latencyMs: 10001,
      error: GatewayHealthError.timeout,
    );
    await openGatewayPage(tester);

    await type(tester, 'https://gw.example.com');
    await tapButton(tester, '测试连接');

    expect(find.text('连接失败 · 超时'), findsOneWidget);

    await close(tester);
  });

  testWidgets('测试进行中两个按钮都禁用，出结果后恢复', (tester) async {
    health.pending = Completer<GatewayHealthResult>();
    await openGatewayPage(tester);

    await type(tester, 'https://gw.example.com');
    await tester.tap(find.widgetWithText(BeeButton, '测试连接'));
    // 进行中按钮里有无限旋转的 spinner，不能用 pumpAndSettle
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(button(tester, '测试连接').loading, isTrue);
    expect(button(tester, '保存并启用').onPressed, isNull);

    health.pending!.complete(
      const GatewayHealthResult.ok(latencyMs: 7, name: 'bee-gateway'),
    );
    await tester.pumpAndSettle();

    expect(button(tester, '测试连接').loading, isFalse);
    expect(button(tester, '保存并启用').onPressed, isNotNull);
    expect(find.text('连接正常 · 7 ms'), findsOneWidget);

    await close(tester);
  });

  testWidgets('测完之后改了输入 → 上一次的结论作废', (tester) async {
    await openGatewayPage(tester);

    await type(tester, 'https://a.example.com');
    await tapButton(tester, '测试连接');
    expect(find.text('连接正常 · 42 ms'), findsOneWidget);

    await type(tester, 'https://b.example.com');
    await tester.pumpAndSettle();

    expect(find.text('连接正常 · 42 ms'), findsNothing);

    await close(tester);
  });
}
