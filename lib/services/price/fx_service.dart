// 汇率服务 —— 通过 Worker 网关 /fx（frankfurter.app ECB 参考汇率）拉表。
//
// W5-9：从 stub 升级到真实 PriceService.fetchFxRates 代理；
// W6+ 接 base currency 设置后，这里是 UI 统一入口。

import 'package:decimal/decimal.dart';

import 'price_models.dart';
import 'price_service.dart';

abstract class FxService {
  /// 拉 base 对主要货币的汇率表。base 自己的 rate = 1。
  /// 实现方负责本地缓存 / 远端 KV 缓存（6-24h 均可）。
  Future<FxRates> fetchRates({String base = 'CNY'});
}

/// 真实实现：委托给 PriceService.fetchFxRates。
/// Worker 侧已有 6h KV 缓存，App 侧 fxRatesProvider 再缓一层到会话生命周期。
class FxServiceImpl implements FxService {
  final PriceService _priceService;
  FxServiceImpl(this._priceService);

  @override
  Future<FxRates> fetchRates({String base = 'CNY'}) {
    return _priceService.fetchFxRates(base: base);
  }
}

/// 测试 / Demo 用：硬编码 2026-04 的大概汇率。真实行情见 FxServiceImpl。
class FxServiceStub implements FxService {
  @override
  Future<FxRates> fetchRates({String base = 'CNY'}) async {
    final tables = <String, Map<String, String>>{
      'CNY': {
        'USD': '0.1385',
        'HKD': '1.08',
        'EUR': '0.1285',
        'JPY': '21.1',
        'GBP': '0.1092',
        'SGD': '0.187',
        'AUD': '0.2132',
        'CAD': '0.1911',
        'KRW': '189.5',
        'CNY': '1.0',
      },
    };
    final row = tables[base.toUpperCase()] ?? {base.toUpperCase(): '1.0'};
    final rates = <String, Decimal>{};
    row.forEach((k, v) => rates[k] = Decimal.parse(v));
    return FxRates(
      base: base.toUpperCase(),
      rates: rates,
      fetchedAt: DateTime.now(),
    );
  }
}
