// SettingsRepository 单测。验证单例 seed + 每个 setter。

import 'package:beeassets/data/database.dart';
import 'package:beeassets/data/repositories/settings_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late SettingsRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = SettingsRepository(db);
  });

  tearDown(() async => db.close());

  test('onCreate 自动 seed 单例', () async {
    final settings = await repo.read();
    expect(settings.id, 1);
    expect(settings.theme, 'system');
    expect(settings.accentPalette, 'honey');
    expect(settings.language, 'en');
    expect(settings.baseCurrency, 'CNY');
    expect(settings.appLockEnabled, false);
    expect(settings.onboardingCompleted, false);
  });

  group('setters', () {
    test('setTheme / setAccentPalette', () async {
      await repo.setTheme('dark');
      await repo.setAccentPalette('violet');
      final s = await repo.read();
      expect(s.theme, 'dark');
      expect(s.accentPalette, 'violet');
    });

    test('setLanguage / setBaseCurrency', () async {
      await repo.setLanguage('en');
      await repo.setBaseCurrency('USD');
      final s = await repo.read();
      expect(s.language, 'en');
      expect(s.baseCurrency, 'USD');
    });

    test('setAppLockEnabled / setAutoBackupEnabled / Onboarding / Disclaimer',
        () async {
      await repo.setAppLockEnabled(true);
      await repo.setAutoBackupEnabled(true);
      await repo.setOnboardingCompleted(true);
      await repo.setDisclaimerAcknowledged(true);
      final s = await repo.read();
      expect(s.appLockEnabled, isTrue);
      expect(s.autoBackupEnabled, isTrue);
      expect(s.onboardingCompleted, isTrue);
      expect(s.disclaimerAcknowledged, isTrue);
    });

    test('setBackupDirectory + setLastBackupAt 可空字段', () async {
      final when = DateTime(2026, 4, 23, 10);
      await repo.setBackupDirectory('/iCloud/beeassets');
      await repo.setLastBackupAt(when);
      final s = await repo.read();
      expect(s.backupDirectory, '/iCloud/beeassets');
      expect(s.lastBackupAt, when);
    });

    test('setQuoteGatewayUrl：默认 null，可写入、可清空', () async {
      expect((await repo.read()).quoteGatewayUrl, isNull);

      await repo.setQuoteGatewayUrl('https://gw.example.com');
      expect((await repo.read()).quoteGatewayUrl, 'https://gw.example.com');

      await repo.setQuoteGatewayUrl(null);
      expect((await repo.read()).quoteGatewayUrl, isNull);
    });
  });

  test('watch 会在 setter 后推送新值', () async {
    final values = <String>[];
    final sub = repo.watch().listen((s) => values.add(s.theme));

    // 初始值 'system'
    await Future.delayed(const Duration(milliseconds: 10));
    await repo.setTheme('dark');
    await Future.delayed(const Duration(milliseconds: 10));
    await repo.setTheme('light');
    await Future.delayed(const Duration(milliseconds: 20));

    await sub.cancel();
    expect(values, containsAllInOrder(['system', 'dark', 'light']));
  });
}
