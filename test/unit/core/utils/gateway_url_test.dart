// normalizeGatewayUrl / effectiveGatewayUrl / gatewayDisplayHost 单测。
//
// 这些规则是「用户粘什么都能用、但不合法的一律挡住」的全部依据，所以把
// 能想到的输入形态都列出来钉死。

import 'package:beeassets/core/utils/gateway_url.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('normalizeGatewayUrl · 合法输入的归一化', () {
    test('没写协议 → 默认补 https', () {
      expect(normalizeGatewayUrl('gw.example.com'), 'https://gw.example.com');
      expect(
        normalizeGatewayUrl('gw.example.com:8443'),
        'https://gw.example.com:8443',
      );
      expect(
        normalizeGatewayUrl('example.com/api/bee'),
        'https://example.com/api/bee',
      );
    });

    test('去掉首尾空白与末尾斜杠', () {
      expect(
        normalizeGatewayUrl('  https://gw.example.com///  '),
        'https://gw.example.com',
      );
    });

    test('主机名小写、默认端口省略、非默认端口保留', () {
      expect(
        normalizeGatewayUrl('https://GW.Example.com:443/'),
        'https://gw.example.com',
      );
      expect(
        normalizeGatewayUrl('HTTPS://GW.EXAMPLE.COM'),
        'https://gw.example.com',
      );
      expect(
        normalizeGatewayUrl('https://gw.example.com:8443'),
        'https://gw.example.com:8443',
      );
    });

    test('去掉误粘的接口后缀', () {
      const base = 'https://gw.example.com';
      for (final suffix in [
        '/health',
        '/health/',
        '/quote',
        '/search',
        '/history',
        '/fx',
        '/fx-history',
        '/fx/health',
      ]) {
        expect(normalizeGatewayUrl('$base$suffix'), base, reason: suffix);
      }
    });

    test('整条请求 URL（带 query）也认，query 被丢弃', () {
      expect(
        normalizeGatewayUrl(
          'https://gw.example.com/quote?symbol=NVDA&category=stock',
        ),
        'https://gw.example.com',
      );
      expect(
        normalizeGatewayUrl('https://gw.example.com/health#top'),
        'https://gw.example.com',
      );
    });

    test('保留自定义前缀路径（反代 / 子路径部署）', () {
      expect(
        normalizeGatewayUrl('https://example.com/api/bee/'),
        'https://example.com/api/bee',
      );
      expect(
        normalizeGatewayUrl('https://example.com/api/bee/health'),
        'https://example.com/api/bee',
      );
    });

    test('allowInsecure 时放行本机 / 模拟器的 http', () {
      expect(
        normalizeGatewayUrl('http://localhost:8787', allowInsecure: true),
        'http://localhost:8787',
      );
      expect(
        normalizeGatewayUrl('http://127.0.0.1:8787', allowInsecure: true),
        'http://127.0.0.1:8787',
      );
      expect(
        normalizeGatewayUrl('http://10.0.2.2:8787', allowInsecure: true),
        'http://10.0.2.2:8787',
      );
      expect(
        normalizeGatewayUrl('http://[::1]:8787', allowInsecure: true),
        'http://[::1]:8787',
      );
      // 默认端口同样省略
      expect(
        normalizeGatewayUrl('http://localhost:80', allowInsecure: true),
        'http://localhost',
      );
    });
  });

  group('normalizeGatewayUrl · 不合法的输入一律 null', () {
    test('空 / 纯空白', () {
      expect(normalizeGatewayUrl(''), isNull);
      expect(normalizeGatewayUrl('   '), isNull);
    });

    test('没有主机名', () {
      expect(normalizeGatewayUrl('https://'), isNull);
      expect(normalizeGatewayUrl('https:///health'), isNull);
    });

    test('非 https（未开 allowInsecure）', () {
      expect(normalizeGatewayUrl('http://gw.example.com'), isNull);
      expect(
        normalizeGatewayUrl('http://gw.example.com', allowInsecure: false),
        isNull,
      );
      expect(normalizeGatewayUrl('ftp://gw.example.com'), isNull);
      expect(normalizeGatewayUrl('file:///etc/passwd'), isNull);
    });

    test('开了 allowInsecure 也只放行本机 / 模拟器的 http', () {
      expect(
        normalizeGatewayUrl('http://gw.example.com', allowInsecure: true),
        isNull,
      );
      expect(
        normalizeGatewayUrl('http://192.168.1.10:8787', allowInsecure: true),
        isNull,
      );
    });

    test('带账号密码', () {
      expect(normalizeGatewayUrl('https://user:pass@gw.example.com'), isNull);
    });

    test('带 query / fragment 但不是已知接口', () {
      expect(normalizeGatewayUrl('https://example.com/?token=abc'), isNull);
      expect(normalizeGatewayUrl('https://example.com/#section'), isNull);
      expect(normalizeGatewayUrl('https://example.com/api?x=1'), isNull);
    });

    test('中间有空白', () {
      expect(normalizeGatewayUrl('https://gw.example.com/x y'), isNull);
      expect(normalizeGatewayUrl('https://gw .example.com'), isNull);
    });

    test('路径里的 .. 由 URI 解析消解掉，不会原样保留', () {
      expect(
        normalizeGatewayUrl('https://gw.example.com/..'),
        'https://gw.example.com',
      );
      expect(
        normalizeGatewayUrl('https://gw.example.com/a/../b'),
        'https://gw.example.com/b',
      );
    });

    test('含非 ASCII 字符（如未转 punycode 的中文域名）', () {
      expect(normalizeGatewayUrl('https://例子.com'), isNull);
      expect(normalizeGatewayUrl('例子.com'), isNull);
      expect(normalizeGatewayUrl('https://gw.example.com/行情'), isNull);
    });
  });

  group('effectiveGatewayUrl', () {
    const fallback = 'https://official.example.com';

    test('没设 / 空 → fallback', () {
      expect(effectiveGatewayUrl(null, fallback: fallback), fallback);
      expect(effectiveGatewayUrl('', fallback: fallback), fallback);
    });

    test('设了合法地址 → 用它（归一化后）', () {
      expect(
        effectiveGatewayUrl(
          'https://mine.example.com/health',
          fallback: fallback,
        ),
        'https://mine.example.com',
      );
    });

    test('存的值按当前规则已不合法 → 回退 fallback', () {
      // debug 构建里存的局域网 http 地址被带进了正式版
      expect(
        effectiveGatewayUrl('http://192.168.1.10:8787', fallback: fallback),
        fallback,
      );
      expect(effectiveGatewayUrl('not a url', fallback: fallback), fallback);
    });

    test('fallback 原样返回，不做二次归一化', () {
      const odd = 'http://10.0.2.2:8787';
      expect(effectiveGatewayUrl(null, fallback: odd), odd);
    });
  });

  group('gatewayDisplayHost', () {
    test('去掉协议', () {
      expect(gatewayDisplayHost('https://gw.example.com'), 'gw.example.com');
      expect(gatewayDisplayHost('http://localhost:8787'), 'localhost:8787');
    });
  });
}
