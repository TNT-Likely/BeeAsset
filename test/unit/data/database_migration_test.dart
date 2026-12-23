// AppDatabase schema 迁移测试。
//
// 商店里的老用户装的是旧 schema。每次升 schemaVersion 都要保证：老库能原样
// 升上来、数据不丢、升完的结构和全新建库一致。
//
// 做法：用原生 sqlite3 手工造一个「旧版本」的库（只建 app_settings 表、写入
// user_version），再用 AppDatabase 打开触发 onUpgrade。
//
// 线上实际发布过的 schema 版本（按 release tag 核对）：
//   0.1.4 → v2；0.3.x ~ 0.6.x → v6；0.7.x → v7。

import 'dart:io';

import 'package:beeassets/data/database.dart';
import 'package:drift/drift.dart' show DatabaseConnectionUser;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  late Directory dir;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('beeasset_migration_test_');
  });

  tearDown(() {
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  });

  /// app_settings 的全部列（不含新加的 quote_gateway_url），列名与生成代码一致。
  /// [without] 里列出的列不建 —— 用来模拟旧版本的结构。
  File makeLegacyDatabase({
    required int userVersion,
    Set<String> without = const {},
  }) {
    const allColumns = <String, String>{
      'id': 'INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT DEFAULT 1',
      'theme': "TEXT NOT NULL DEFAULT 'system'",
      'accent_palette': "TEXT NOT NULL DEFAULT 'honey'",
      'language': "TEXT NOT NULL DEFAULT 'en'",
      'base_currency': "TEXT NOT NULL DEFAULT 'CNY'",
      'price_color_scheme': "TEXT NOT NULL DEFAULT 'follow_locale'",
      'app_lock_enabled': 'INTEGER NOT NULL DEFAULT 0',
      'auto_backup_enabled': 'INTEGER NOT NULL DEFAULT 0',
      'backup_directory': 'TEXT',
      'last_backup_at': 'TEXT',
      'onboarding_completed': 'INTEGER NOT NULL DEFAULT 0',
      'disclaimer_acknowledged': 'INTEGER NOT NULL DEFAULT 0',
      'dashboard_range': 'TEXT',
    };
    // 「用过一阵子」的一条设置。INSERT 按 allColumns 的顺序取值，所以这里
    // 的顺序必须和上面一致。
    const values = <Object?>[
      1, // id
      'dark', // theme
      'violet', // accent_palette
      'zh', // language
      'USD', // base_currency
      'red_up_green_down', // price_color_scheme
      1, // app_lock_enabled
      0, // auto_backup_enabled
      null, // backup_directory
      null, // last_backup_at
      1, // onboarding_completed
      0, // disclaimer_acknowledged
      'm1', // dashboard_range
    ];
    final kept = allColumns.keys.where((k) => !without.contains(k)).toList();
    final args = <Object?>[
      for (var i = 0; i < allColumns.length; i++)
        if (!without.contains(allColumns.keys.elementAt(i))) values[i],
    ];

    final file = File('${dir.path}/old.sqlite');
    final raw = sqlite3.open(file.path);
    try {
      final cols = kept.map((k) => '$k ${allColumns[k]}');
      raw.execute('CREATE TABLE app_settings (${cols.join(', ')});');
      raw.execute(
        'INSERT INTO app_settings (${kept.join(', ')}) '
        'VALUES (${List.filled(kept.length, '?').join(', ')})',
        args,
      );
      // 夹具自检：这个旧库里确实没有新列，否则测试本身没意义
      final names = raw
          .select("SELECT name FROM pragma_table_info('app_settings')")
          .map((r) => r['name'] as String)
          .toList();
      expect(names, isNot(contains('quote_gateway_url')));
      raw.execute('PRAGMA user_version = $userVersion');
    } finally {
      raw.dispose();
    }
    return file;
  }

  Future<List<String>> columnNames(DatabaseConnectionUser db) async {
    final rows = await db
        .customSelect("SELECT name FROM pragma_table_info('app_settings')")
        .get();
    return rows.map((r) => r.read<String>('name')).toList();
  }

  /// 逐个验证「线上发布过的旧 schema」都能升到最新。三个版本跑同一套断言。
  for (final (label, userVersion, without) in [
    ('v7（0.7.x，最新线上版）', 7, const <String>{}),
    ('v6（0.3.x ~ 0.6.x）', 6, const <String>{}),
    ('v2（0.1.4，最老线上版）', 2, const {'dashboard_range'}),
  ]) {
    group('$label → 当前版本', () {
      late AppDatabase db;

      setUp(() {
        db = AppDatabase(
          NativeDatabase(
            makeLegacyDatabase(userVersion: userVersion, without: without),
          ),
        );
      });

      tearDown(() => db.close());

      test('新列存在且默认 null（= 用官方网关），老数据原样保留', () async {
        final s = await db.select(db.appSettingsTable).getSingle();

        expect(s.quoteGatewayUrl, isNull);
        expect(s.theme, 'dark');
        expect(s.accentPalette, 'violet');
        expect(s.language, 'zh');
        expect(s.baseCurrency, 'USD');
        expect(s.priceColorScheme, 'red_up_green_down');
        expect(s.appLockEnabled, isTrue);
        expect(s.onboardingCompleted, isTrue);
        expect(
          s.dashboardRange,
          without.contains('dashboard_range') ? null : 'm1',
        );
      });

      test('user_version 升到最新', () async {
        await db.select(db.appSettingsTable).getSingle(); // 触发迁移

        final version = await db
            .customSelect('PRAGMA user_version')
            .map((r) => r.read<int>('user_version'))
            .getSingle();

        expect(version, db.schemaVersion);
      });
    });
  }

  test('迁移后的表结构与全新建库一致', () async {
    final migrated = AppDatabase(
      NativeDatabase(
        makeLegacyDatabase(userVersion: 2, without: const {'dashboard_range'}),
      ),
    );
    addTearDown(migrated.close);
    final fresh = AppDatabase(NativeDatabase.memory());
    addTearDown(fresh.close);

    expect(await columnNames(migrated), await columnNames(fresh));
  });

  test('迁移之后能正常读写新列，关掉重开还在', () async {
    final file = makeLegacyDatabase(userVersion: 7);
    var db = AppDatabase(NativeDatabase(file));
    await db.select(db.appSettingsTable).getSingle(); // 触发迁移
    await db.customStatement(
      "UPDATE app_settings SET quote_gateway_url = 'https://gw.example.com'",
    );
    await db.close();

    // 重开后值还在 → 列是真正加到了磁盘上的表里
    db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    final s = await db.select(db.appSettingsTable).getSingle();
    expect(s.quoteGatewayUrl, 'https://gw.example.com');
  });

  test('全新安装不需要迁移，直接就是最新结构', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    final s = await db.select(db.appSettingsTable).getSingle();

    expect(s.quoteGatewayUrl, isNull);
    final version = await db
        .customSelect('PRAGMA user_version')
        .map((r) => r.read<int>('user_version'))
        .getSingle();
    expect(version, db.schemaVersion);
  });
}
