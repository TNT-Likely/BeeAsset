// 主题相关的 Riverpod Provider。
//
// 本轮（W4-5a）起，state 由 Drift `AppSettings` 表持久化：
// - 初始值：`bootstrapSettingsProvider`（main() override 注入，避免首帧闪烁）
// - 变化：监听 `settingsStreamProvider`，DB 改动自动刷新 state
// - setter：调 SettingsRepository 写 DB + 乐观更新 state

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/bootstrap.dart';
import '../data/database.dart';
import '../data/providers.dart';
import '../data/settings_stream_provider.dart';
import 'accent_palettes.dart';
import 'price_color_scheme.dart';

// ─── ThemeMode ───

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    final bootstrap = ref.watch(bootstrapSettingsProvider);
    ref.listen<AsyncValue<AppSettingsTableData>>(
      settingsStreamProvider,
      (_, next) {
        next.whenData((s) {
          state = _parse(s.theme);
        });
      },
    );
    return _parse(bootstrap.theme);
  }

  Future<void> set(ThemeMode mode) async {
    final raw = switch (mode) {
      ThemeMode.dark => 'dark',
      ThemeMode.light => 'light',
      ThemeMode.system => 'system',
    };
    await ref.read(settingsRepositoryProvider).setTheme(raw);
    state = mode;
  }

  static ThemeMode _parse(String raw) {
    return switch (raw) {
      'dark' => ThemeMode.dark,
      'light' => ThemeMode.light,
      _ => ThemeMode.system,
    };
  }
}

final themeModeProvider =
    NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);

// ─── Accent Palette ───

class AccentPaletteNotifier extends Notifier<BeeAccentPalette> {
  @override
  BeeAccentPalette build() {
    final bootstrap = ref.watch(bootstrapSettingsProvider);
    ref.listen<AsyncValue<AppSettingsTableData>>(
      settingsStreamProvider,
      (_, next) {
        next.whenData((s) {
          state = _parse(s.accentPalette);
        });
      },
    );
    return _parse(bootstrap.accentPalette);
  }

  Future<void> set(BeeAccentPalette palette) async {
    await ref
        .read(settingsRepositoryProvider)
        .setAccentPalette(palette.id.name);
    state = palette;
  }

  static BeeAccentPalette _parse(String raw) {
    for (final p in BeeAccentPalette.all) {
      if (p.id.name == raw) return p;
    }
    return BeeAccentPalette.honey;
  }
}

final accentPaletteProvider =
    NotifierProvider<AccentPaletteNotifier, BeeAccentPalette>(
  AccentPaletteNotifier.new,
);

// ─── Price Color Scheme (涨跌配色) ───

class PriceColorSchemeNotifier extends Notifier<PriceColorScheme> {
  @override
  PriceColorScheme build() {
    final bootstrap = ref.watch(bootstrapSettingsProvider);
    ref.listen<AsyncValue<AppSettingsTableData>>(
      settingsStreamProvider,
      (_, next) {
        next.whenData((s) {
          state = PriceColorScheme.fromRaw(s.priceColorScheme);
        });
      },
    );
    return PriceColorScheme.fromRaw(bootstrap.priceColorScheme);
  }

  Future<void> set(PriceColorScheme scheme) async {
    await ref.read(settingsRepositoryProvider).setPriceColorScheme(scheme.raw);
    state = scheme;
  }
}

final priceColorSchemeProvider =
    NotifierProvider<PriceColorSchemeNotifier, PriceColorScheme>(
  PriceColorSchemeNotifier.new,
);

// ─── Language ───
//
// 'system' → 跟随系统 locale；'zh' / 'en' → 强制。UI 只提供这 3 个选项。

class LanguageNotifier extends Notifier<String> {
  @override
  String build() {
    final bootstrap = ref.watch(bootstrapSettingsProvider);
    ref.listen<AsyncValue<AppSettingsTableData>>(
      settingsStreamProvider,
      (_, next) {
        next.whenData((s) => state = s.language);
      },
    );
    return bootstrap.language;
  }

  Future<void> set(String lang) async {
    await ref.read(settingsRepositoryProvider).setLanguage(lang);
    state = lang;
  }
}

final languageProvider =
    NotifierProvider<LanguageNotifier, String>(LanguageNotifier.new);

// ─── Base currency ───

class BaseCurrencyNotifier extends Notifier<String> {
  @override
  String build() {
    final bootstrap = ref.watch(bootstrapSettingsProvider);
    ref.listen<AsyncValue<AppSettingsTableData>>(
      settingsStreamProvider,
      (_, next) {
        next.whenData((s) => state = s.baseCurrency);
      },
    );
    return bootstrap.baseCurrency;
  }

  Future<void> set(String ccy) async {
    await ref.read(settingsRepositoryProvider).setBaseCurrency(ccy);
    state = ccy;
  }
}

final baseCurrencyProvider =
    NotifierProvider<BaseCurrencyNotifier, String>(BaseCurrencyNotifier.new);

// ─── Quote gateway（自建行情网关）───
//
// 持久化在 AppSettings.quoteGatewayUrl。null = 用官方默认网关。
// 「实际生效的地址」不在这里算——见 services/price/price_providers.dart 的
// effectiveQuoteGatewayUrlProvider（后台 isolate 也用同一套规则）。

class QuoteGatewayUrlNotifier extends Notifier<String?> {
  @override
  String? build() {
    final bootstrap = ref.watch(bootstrapSettingsProvider);
    ref.listen<AsyncValue<AppSettingsTableData>>(
      settingsStreamProvider,
      (_, next) {
        next.whenData((s) => state = s.quoteGatewayUrl);
      },
    );
    return bootstrap.quoteGatewayUrl;
  }

  /// 写入自建网关地址；传 null 恢复官方默认。调用方负责先归一化
  /// （`normalizeGatewayUrl`），这里只存不算。
  Future<void> set(String? url) async {
    await ref.read(settingsRepositoryProvider).setQuoteGatewayUrl(url);
    state = url;
  }
}

final quoteGatewayUrlProvider =
    NotifierProvider<QuoteGatewayUrlNotifier, String?>(
  QuoteGatewayUrlNotifier.new,
);
