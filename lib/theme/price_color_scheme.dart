// 涨跌配色方案。
//
// 中国惯例：红涨绿跌（股票软件 / 金融新闻）
// 欧美惯例：绿涨红跌
// 跟随 locale：zh_CN / zh_HK / zh_TW 用红涨绿跌，其他用绿涨红跌
//
// 存 Drift `AppSettings.priceColorScheme` 字段；默认 `follow_locale`。

import 'dart:ui' show Locale;

enum PriceColorScheme {
  /// 根据 locale 自动猜（默认）
  followLocale('follow_locale'),

  /// 红涨绿跌（国内）
  redUpGreenDown('red_up_green_down'),

  /// 绿涨红跌（欧美）
  greenUpRedDown('green_up_red_down');

  final String raw;
  const PriceColorScheme(this.raw);

  static PriceColorScheme fromRaw(String? raw) {
    for (final v in PriceColorScheme.values) {
      if (v.raw == raw) return v;
    }
    return PriceColorScheme.followLocale;
  }

  /// 把 scheme + locale 推到具体的"涨用红还是绿"
  bool isRedUp(Locale locale) {
    switch (this) {
      case PriceColorScheme.redUpGreenDown:
        return true;
      case PriceColorScheme.greenUpRedDown:
        return false;
      case PriceColorScheme.followLocale:
        final lang = locale.languageCode.toLowerCase();
        final country = locale.countryCode?.toUpperCase() ?? '';
        // zh + (CN / HK / TW) → 红涨绿跌
        if (lang == 'zh' &&
            (country == 'CN' ||
                country == 'HK' ||
                country == 'TW' ||
                country.isEmpty)) {
          return true;
        }
        return false;
    }
  }
}
