// SettingsRepository.watch() 的 Riverpod StreamProvider 包装。
// 下游 Notifier（ThemeMode / Accent / Onboarding）都 listen 这个 stream。

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'database.dart';
import 'providers.dart';

final settingsStreamProvider = StreamProvider<AppSettingsTableData>((ref) {
  return ref.watch(settingsRepositoryProvider).watch();
});
