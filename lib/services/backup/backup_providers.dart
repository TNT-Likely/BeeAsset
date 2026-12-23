// BackupService 的 Provider。UI 层通过 watch 获取实例。

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import 'backup_service.dart';
import 'backup_service_impl.dart';

final backupServiceProvider = Provider<BackupService>((ref) {
  return BackupServiceImpl(ref.watch(appDatabaseProvider));
});
