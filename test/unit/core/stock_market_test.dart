// classifyMarket 单测 —— 覆盖 Yahoo symbol 后缀 + exchange 字段各变体。

import 'package:beeassets/core/enums/asset_category.dart';
import 'package:beeassets/core/enums/price_source.dart';
import 'package:beeassets/core/utils/stock_market.dart';
import 'package:beeassets/services/price/price_models.dart';
import 'package:flutter_test/flutter_test.dart';

SearchResult r({
  String symbol = 'AAPL',
  String? exchange,
  AssetCategory category = AssetCategory.stock,
}) {
  return SearchResult(
    symbol: symbol,
    displayName: symbol,
    category: category,
    exchange: exchange,
    source: PriceSource.yahoo,
  );
}

void main() {
  group('classifyMarket', () {
    test('.SS 后缀 → A股', () {
      expect(classifyMarket(r(symbol: '600519.SS')), StockMarket.cnA);
    });

    test('.SZ 后缀 → A股', () {
      expect(classifyMarket(r(symbol: '000001.SZ')), StockMarket.cnA);
    });

    test('.HK 后缀 → 港股', () {
      expect(classifyMarket(r(symbol: '0700.HK')), StockMarket.hk);
    });

    test('无后缀纯英文 → 美股', () {
      expect(classifyMarket(r(symbol: 'AAPL')), StockMarket.us);
      expect(classifyMarket(r(symbol: 'MSFT')), StockMarket.us);
    });

    test('exchange = NASDAQ → 美股', () {
      expect(
          classifyMarket(r(symbol: 'X', exchange: 'NASDAQ')), StockMarket.us,);
    });

    test('exchange = NYSE → 美股', () {
      expect(classifyMarket(r(symbol: 'X', exchange: 'NYSE')), StockMarket.us);
    });

    test('exchange = HKSE → 港股', () {
      expect(classifyMarket(r(symbol: 'X', exchange: 'HKSE')), StockMarket.hk);
    });

    test('exchange = Shanghai → A股', () {
      expect(
        classifyMarket(r(symbol: 'X', exchange: 'Shanghai')),
        StockMarket.cnA,
      );
    });

    test('不认识的 exchange + 有 . 后缀 → other', () {
      expect(
        classifyMarket(r(symbol: '600519.UNKNOWN', exchange: 'Mars')),
        StockMarket.other,
      );
    });
  });
}
