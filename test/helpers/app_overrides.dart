// 测试公共 override —— 和 main.dart 启动时注入的保持同构。
//
// 主题 / 语言 / 币种等 Notifier 的同步初值来自 `bootstrapSettingsProvider`
// （为了消除首帧闪烁）。生产代码由 main() 用 Drift 读出的 AppSettings 行
// override 它；测试里必须做同样的事，否则任何一路摸到 baseCurrencyProvider
// （AddAssetNotifier.selectCategory / fxRatesProvider / ...）都会抛
// UnimplementedError。
//
// 用法：
//   setUp(() async {
//     db = AppDatabase(NativeDatabase.memory());
//     container = ProviderContainer(overrides: await appOverrides(db));
//   });
//
// 需要再叠别的 override 时用 spread：
//   overrides: [...await appOverrides(db), priceServiceProvider.overrideWithValue(fake)]

import 'package:beeassets/app/bootstrap.dart';
import 'package:beeassets/data/database.dart';
import 'package:beeassets/data/providers.dart';
import 'package:beeassets/data/repositories/settings_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 和 main() 一致的「最小启动包」：加密 db + 初始 settings 行（schema 默认值，
/// 因为 onCreate 会 seed 单例行）。
Future<List<Override>> appOverrides(AppDatabase db) async => [
      appDatabaseProvider.overrideWithValue(db),
      bootstrapSettingsProvider.overrideWithValue(
        await SettingsRepository(db).read(),
      ),
    ];
