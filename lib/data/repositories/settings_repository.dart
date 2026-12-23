// SettingsRepository —— 单例 AppSettingsTable 的读写。
// UI 层用 `watch()` 获取最新设置响应式刷新；event handler 用 update*() 方法。

import 'package:drift/drift.dart';

import '../database.dart';

class SettingsRepository {
  SettingsRepository(this._db);
  final AppDatabase _db;

  /// 响应式读取单例（永远存在 — onCreate 时 seed 过）。
  Stream<AppSettingsTableData> watch() {
    final q = _db.select(_db.appSettingsTable)
      ..where((s) => s.id.equals(1))
      ..limit(1);
    return q.watchSingle();
  }

  Future<AppSettingsTableData> read() {
    final q = _db.select(_db.appSettingsTable)
      ..where((s) => s.id.equals(1))
      ..limit(1);
    return q.getSingle();
  }

  Future<int> _update(AppSettingsTableCompanion patch) {
    return (_db.update(_db.appSettingsTable)..where((s) => s.id.equals(1)))
        .write(patch);
  }

  Future<void> setTheme(String theme) =>
      _update(AppSettingsTableCompanion(theme: Value(theme)));

  Future<void> setAccentPalette(String palette) =>
      _update(AppSettingsTableCompanion(accentPalette: Value(palette)));

  Future<void> setLanguage(String lang) =>
      _update(AppSettingsTableCompanion(language: Value(lang)));

  Future<void> setBaseCurrency(String ccy) =>
      _update(AppSettingsTableCompanion(baseCurrency: Value(ccy)));

  Future<void> setPriceColorScheme(String scheme) =>
      _update(AppSettingsTableCompanion(priceColorScheme: Value(scheme)));

  Future<void> setAppLockEnabled(bool enabled) =>
      _update(AppSettingsTableCompanion(appLockEnabled: Value(enabled)));

  Future<void> setAutoBackupEnabled(bool enabled) =>
      _update(AppSettingsTableCompanion(autoBackupEnabled: Value(enabled)));

  Future<void> setBackupDirectory(String? dir) =>
      _update(AppSettingsTableCompanion(backupDirectory: Value(dir)));

  Future<void> setLastBackupAt(DateTime when) =>
      _update(AppSettingsTableCompanion(lastBackupAt: Value(when)));

  Future<void> setOnboardingCompleted(bool v) =>
      _update(AppSettingsTableCompanion(onboardingCompleted: Value(v)));

  Future<void> setDisclaimerAcknowledged(bool v) =>
      _update(AppSettingsTableCompanion(disclaimerAcknowledged: Value(v)));

  Future<void> setDashboardRange(String? rangeName) =>
      _update(AppSettingsTableCompanion(dashboardRange: Value(rangeName)));

  /// 设置 / 清除自建行情网关地址。传 null = 恢复官方默认网关。
  Future<void> setQuoteGatewayUrl(String? url) =>
      _update(AppSettingsTableCompanion(quoteGatewayUrl: Value(url)));
}
