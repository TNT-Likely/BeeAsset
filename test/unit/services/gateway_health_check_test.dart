// GatewayHealthCheckImpl 单测：请求打到哪里、各种响应 / 异常如何归类。

import 'package:beeassets/services/price/gateway_health_check.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockDio extends Mock implements Dio {}

const _gw = 'https://bee-gw.test';

void main() {
  late MockDio dio;
  late GatewayHealthCheckImpl check;

  setUpAll(() {
    registerFallbackValue(Options());
  });

  setUp(() {
    dio = MockDio();
    check = GatewayHealthCheckImpl(dio: dio);
  });

  Response<dynamic> res(dynamic data, {int status = 200}) {
    return Response<dynamic>(
      requestOptions: RequestOptions(path: '/health'),
      statusCode: status,
      data: data,
    );
  }

  /// [answer] 抛异常时 thenAnswer 会把它包成 Future 的错误 → Dio 风格一致。
  void stub(dynamic Function() answer) {
    when(
      () => dio.get<dynamic>(any(), options: any(named: 'options')),
    ).thenAnswer((_) async => answer());
  }

  DioException dioErr(DioExceptionType type) {
    return DioException(
      requestOptions: RequestOptions(path: '/health'),
      type: type,
    );
  }

  group('请求', () {
    test('打的是 <网关>/health', () async {
      String? path;
      Options? options;
      when(
        () => dio.get<dynamic>(
          any(),
          options: any(named: 'options'),
        ),
      ).thenAnswer((inv) async {
        path = inv.positionalArguments.first as String;
        options = inv.namedArguments[#options] as Options?;
        return res({'ok': true, 'name': 'bee-gateway'});
      });

      await check.check(_gw);

      expect(path, '$_gw/health');
      expect(options?.responseType, ResponseType.json);
    });
  });

  group('成功', () {
    test('2xx + ok:true → 通过，带回网关名与耗时', () async {
      stub(() => res({'ok': true, 'name': 'bee-gateway', 'ts': '...'}));

      final r = await check.check(_gw);

      expect(r.ok, isTrue);
      expect(r.error, isNull);
      expect(r.name, 'bee-gateway');
      expect(r.latencyMs, greaterThanOrEqualTo(0));
    });

    test('没有 name 字段也通过，name 为 null', () async {
      stub(() => res({'ok': true}));

      final r = await check.check(_gw);

      expect(r.ok, isTrue);
      expect(r.name, isNull);
    });

    test('name 不是字符串 → 忽略', () async {
      stub(() => res({'ok': true, 'name': 42}));

      final r = await check.check(_gw);

      expect(r.ok, isTrue);
      expect(r.name, isNull);
    });

    test('网关回 text/plain 的 JSON 字符串 → 兜一手也能解', () async {
      stub(() => res('{"ok":true,"name":"bee-gateway"}'));

      final r = await check.check(_gw);

      expect(r.ok, isTrue);
      expect(r.name, 'bee-gateway');
    });
  });

  group('失败归类', () {
    test('连接 / 接收 / 发送超时 → timeout', () async {
      for (final t in [
        DioExceptionType.connectionTimeout,
        DioExceptionType.receiveTimeout,
        DioExceptionType.sendTimeout,
      ]) {
        stub(() => throw dioErr(t));
        final r = await check.check(_gw);
        expect(r.ok, isFalse, reason: '$t');
        expect(r.error, GatewayHealthError.timeout, reason: '$t');
      }
    });

    test('connectionError → connection', () async {
      stub(() => throw dioErr(DioExceptionType.connectionError));

      final r = await check.check(_gw);

      expect(r.error, GatewayHealthError.connection);
    });

    test('证书校验失败 → certificate', () async {
      stub(() => throw dioErr(DioExceptionType.badCertificate));

      final r = await check.check(_gw);

      expect(r.error, GatewayHealthError.certificate);
    });

    test('Dio 抛 badResponse（默认 validateStatus）→ httpStatus', () async {
      stub(
        () => throw DioException(
          requestOptions: RequestOptions(path: '/health'),
          type: DioExceptionType.badResponse,
          response: res({'error': 'x'}, status: 500),
        ),
      );

      final r = await check.check(_gw);

      expect(r.error, GatewayHealthError.httpStatus);
    });

    test('非 2xx 但 Dio 没抛（自定义 validateStatus）→ httpStatus', () async {
      stub(() => res({'ok': true}, status: 503));

      final r = await check.check(_gw);

      expect(r.ok, isFalse);
      expect(r.error, GatewayHealthError.httpStatus);
    });

    test('ok 不是 true → badResponse', () async {
      for (final body in [
        {'ok': false},
        {'ok': 'true'},
        {'status': 'fine'},
        <String, dynamic>{},
      ]) {
        stub(() => res(body));
        final r = await check.check(_gw);
        expect(r.error, GatewayHealthError.badResponse, reason: '$body');
      }
    });

    test('响应不是 JSON 对象 → badResponse', () async {
      for (final body in [
        '<html>welcome to nginx</html>',
        [1, 2, 3],
        null,
        42,
      ]) {
        stub(() => res(body));
        final r = await check.check(_gw);
        expect(r.error, GatewayHealthError.badResponse, reason: '$body');
      }
    });

    test('cancel / unknown → connection', () async {
      for (final t in [DioExceptionType.cancel, DioExceptionType.unknown]) {
        stub(() => throw dioErr(t));
        final r = await check.check(_gw);
        expect(r.error, GatewayHealthError.connection, reason: '$t');
      }
    });

    test('Dio 之外的异常 → connection（不向上抛）', () async {
      stub(() => StateError('boom'));

      final r = await check.check(_gw);

      expect(r.ok, isFalse);
      expect(r.error, GatewayHealthError.connection);
    });
  });
}
