// Bootstrap 层 —— main.dart 启动时一次性读取的初始数据。
//
// 由 main() override 注入；下游 Notifier 把它作为同步初始值，避免首帧闪烁。

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database.dart';

/// Provider 本身抛错，必须在 main() 里 override。
final bootstrapSettingsProvider = Provider<AppSettingsTableData>((ref) {
  throw UnimplementedError(
    'bootstrapSettingsProvider must be overridden in main() with '
    'the initial AppSettings row read from Drift.',
  );
});
