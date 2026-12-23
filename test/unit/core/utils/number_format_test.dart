// number_format 单测：CJK 10⁴ 进位 / 国际 K/M 进位 / 负数 / 零值边界。
//
// 不依赖网络 / db；用 AppLocalizationsZh / AppLocalizationsEn 注入两种 locale。

import 'package:beeassets/core/utils/number_format.dart';
import 'package:beeassets/l10n/app_localizations.dart';
import 'package:beeassets/l10n/app_localizations_en.dart';
import 'package:beeassets/l10n/app_localizations_zh.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final zh = AppLocalizationsZh();
  final en = AppLocalizationsEn();

  group('zh（CJK 10⁴ 进位）', () {
    test('< 10000 整数', () {
      expect(formatCompactAmount(234, zh), '234');
      expect(formatCompactAmount(0, zh), '0');
      expect(formatCompactAmount(9999, zh), '9999');
    });

    test('>= 10000 → 万', () {
      expect(formatCompactAmount(10000, zh), '1.00万');
      expect(formatCompactAmount(15000, zh), '1.50万');
      expect(formatCompactAmount(99999, zh), '10.00万');
      expect(formatCompactAmount(1234567, zh), '123.46万');
    });

    test('负数前缀 -', () {
      expect(formatCompactAmount(-15000, zh), '-1.50万');
      expect(formatCompactAmount(-234, zh), '-234');
    });
  });

  group('en（国际 K/M 进位）', () {
    test('< 1000 整数', () {
      expect(formatCompactAmount(234, en), '234');
      expect(formatCompactAmount(0, en), '0');
      expect(formatCompactAmount(999, en), '999');
    });

    test('>= 1000 < 1_000_000 → K', () {
      expect(formatCompactAmount(1000, en), '1.00K');
      expect(formatCompactAmount(15000, en), '15.00K');
      expect(formatCompactAmount(999999, en), '1000.00K');
    });

    test('>= 1_000_000 → M', () {
      expect(formatCompactAmount(1000000, en), '1.00M');
      expect(formatCompactAmount(1234567, en), '1.23M');
      expect(formatCompactAmount(999999999, en), '1000.00M');
    });

    test('负数前缀 -', () {
      expect(formatCompactAmount(-15000, en), '-15.00K');
      expect(formatCompactAmount(-1234567, en), '-1.23M');
    });
  });

  group('locale 切换不污染', () {
    test('同一数字在 zh / en 下输出不同', () {
      const v = 15000.0;
      expect(formatCompactAmount(v, zh), '1.50万');
      expect(formatCompactAmount(v, en), '15.00K');
    });
  });

  group('AppLocalizations 接口契约', () {
    test('zh.localeName 以 zh 开头（驱动 CJK 分支）', () {
      expect(zh.localeName, startsWith('zh'));
    });
    test('en.localeName 不以 zh 开头', () {
      expect((en as AppLocalizations).localeName, isNot(startsWith('zh')));
    });
  });
}
