// 自建行情网关的 Provider 联动：
//   quoteGatewayUrlProvider（设置）→ effectiveQuoteGatewayUrlProvider（实际地址）
//   → priceServiceProvider（随地址重建，下游自动刷新）。

import 'package:beeassets/core/constants/env.dart';
import 'package:beeassets/data/database.dart';
import 'package:beeassets/data/repositories/settings_repository.dart';
import 'package:beeassets/services/price/price_providers.dart';
import 'package:beeassets/theme/theme_providers.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/app_overrides.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async => db.close());

  /// 让 settingsStreamProvider 把 DB 的改动推到各 Notifier（异步）。
  Future<void> settle() async {
    for (var i = 0; i < 5; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
  }

  Future<ProviderContainer> newContainer() async {
    final c = ProviderContainer(overrides: await appOverrides(db));
    addTearDown(c.dispose);
    return c;
  }

  group('effectiveQuoteGatewayUrlProvider', () {
    test('没设自建网关 → 用官方默认', () async {
      final container = await newContainer();

      expect(
        container.read(effectiveQuoteGatewayUrlProvider),
        Env.quoteGatewayBaseUrl,
      );
    });

    test('启动时设置里已有自建网关 → 首帧就用它（不闪一下官方网关）', () async {
      await SettingsRepository(db)
          .setQuoteGatewayUrl('https://mine.example.com');

      final container = await newContainer();

      expect(
        container.read(quoteGatewayUrlProvider),
        'https://mine.example.com',
      );
      expect(
        container.read(effectiveQuoteGatewayUrlProvider),
        'https://mine.example.com',
      );
    });

    test('保存后立即生效并落库；恢复默认后回退', () async {
      final container = await newContainer();

      await container
          .read(quoteGatewayUrlProvider.notifier)
          .set('https://mine.example.com');

      expect(
        container.read(effectiveQuoteGatewayUrlProvider),
        'https://mine.example.com',
      );
      expect(
        (await SettingsRepository(db).read()).quoteGatewayUrl,
        'https://mine.example.com',
      );

      await container.read(quoteGatewayUrlProvider.notifier).set(null);

      expect(
        container.read(effectiveQuoteGatewayUrlProvider),
        Env.quoteGatewayBaseUrl,
      );
      expect((await SettingsRepository(db).read()).quoteGatewayUrl, isNull);
    });

    test('设置页之外改了 DB（stream 推送）→ 跟着变', () async {
      final container = await newContainer();
      // 先读一次把 Notifier 建起来（初始值来自启动时的 bootstrapSettings）。
      // 和主题 / 语言等设置一样：监听 DB 流只对「建起来之后」的改动生效。
      expect(container.read(quoteGatewayUrlProvider), isNull);

      await SettingsRepository(db)
          .setQuoteGatewayUrl('https://elsewhere.example.com');
      await settle();

      expect(
        container.read(effectiveQuoteGatewayUrlProvider),
        'https://elsewhere.example.com',
      );
    });

    test('存的值按当前规则不合法 → 回退官方网关，而不是发不出请求', () async {
      // 例如 debug 构建里存的局域网 http 地址被带进了正式版。
      // 测试环境里 kDebugMode 为 true，但只放行本机 / 模拟器地址。
      await SettingsRepository(db)
          .setQuoteGatewayUrl('http://192.168.1.10:8787');

      final container = await newContainer();

      expect(
        container.read(quoteGatewayUrlProvider),
        'http://192.168.1.10:8787',
      );
      expect(
        container.read(effectiveQuoteGatewayUrlProvider),
        Env.quoteGatewayBaseUrl,
      );
    });
  });

  group('priceServiceProvider', () {
    test('切换网关地址 → PriceService 重建（下游 watch 到变化后重新拉行情）', () async {
      final container = await newContainer();
      final before = container.read(priceServiceProvider);
      final fxBefore = container.read(fxServiceProvider);

      await container
          .read(quoteGatewayUrlProvider.notifier)
          .set('https://mine.example.com');

      expect(identical(before, container.read(priceServiceProvider)), isFalse);
      expect(identical(fxBefore, container.read(fxServiceProvider)), isFalse);
    });

    test('网关地址没变 → 还是同一个实例（不会无谓重建）', () async {
      final container = await newContainer();
      final before = container.read(priceServiceProvider);

      // 改个不相干的设置
      await container.read(themeModeProvider.notifier).set(ThemeMode.light);

      expect(identical(before, container.read(priceServiceProvider)), isTrue);
    });
  });
}
