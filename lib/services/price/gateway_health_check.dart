// 行情网关连通性检测 —— 「设置 → 行情网关」里的「测试连接」用。
//
// 只发一个 GET 到 `<网关>/health`，期望 2xx + JSON `{ "ok": true, ... }`
// （见 workers/src/router.ts 的 handleHealth）。不带任何业务参数，所以自建
// 网关的用户测连接时不会泄露持仓信息。
//
// 超时设得比正式行情请求短得多（10s vs 45s）：这是用户盯着屏幕等结果的操作，
// 宁可早点报「超时」也不要让他干等半分钟。

import 'dart:convert';

import 'package:dio/dio.dart';

/// 检测失败的分类。UI 据此挑文案，不直接展示原始异常。
enum GatewayHealthError {
  /// 连不上或等太久（连接 / 接收超时）。
  timeout,

  /// 网络不通、DNS 解析失败、连接被拒等。
  connection,

  /// TLS 握手或证书校验失败（自签名证书、域名不匹配……）。
  certificate,

  /// 服务器回了非 2xx。
  httpStatus,

  /// 回了 2xx 但内容不是行情网关的 /health 响应（`ok` 不为 true / 不是 JSON）。
  badResponse,
}

class GatewayHealthResult {
  final bool ok;

  /// 从发请求到拿到结果经过的毫秒数（成功、失败都会填）。
  final int latencyMs;

  final GatewayHealthError? error;

  /// 网关自报的名字（官方网关是 `bee-gateway`），只用于展示。
  final String? name;

  const GatewayHealthResult.ok({required this.latencyMs, this.name})
      : error = null,
        ok = true;

  const GatewayHealthResult.failed({
    required this.latencyMs,
    required this.error,
  })  : ok = false,
        name = null;
}

/// 抽象接口，方便 widget 测试里 mock。
abstract class GatewayHealthCheck {
  /// [gatewayUrl] 必须是已归一化的地址（见 `normalizeGatewayUrl`）。
  Future<GatewayHealthResult> check(String gatewayUrl);
}

class GatewayHealthCheckImpl implements GatewayHealthCheck {
  GatewayHealthCheckImpl({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 10),
                receiveTimeout: const Duration(seconds: 10),
                sendTimeout: const Duration(seconds: 5),
              ),
            );

  final Dio _dio;

  @override
  Future<GatewayHealthResult> check(String gatewayUrl) async {
    final sw = Stopwatch()..start();
    final Response<dynamic> res;
    try {
      res = await _dio.get<dynamic>(
        '$gatewayUrl/health',
        options: Options(
          responseType: ResponseType.json,
          headers: const {'accept': 'application/json'},
        ),
      );
    } on DioException catch (e) {
      return GatewayHealthResult.failed(
        latencyMs: sw.elapsedMilliseconds,
        error: _mapDioError(e),
      );
    } catch (_) {
      // Dio 之外抛出来的（比如底层 HttpClient 的非 Dio 异常）一律算连接问题
      return GatewayHealthResult.failed(
        latencyMs: sw.elapsedMilliseconds,
        error: GatewayHealthError.connection,
      );
    }

    final status = res.statusCode ?? 0;
    if (status < 200 || status >= 300) {
      return GatewayHealthResult.failed(
        latencyMs: sw.elapsedMilliseconds,
        error: GatewayHealthError.httpStatus,
      );
    }

    final json = _asJsonObject(res.data);
    if (json == null || json['ok'] != true) {
      return GatewayHealthResult.failed(
        latencyMs: sw.elapsedMilliseconds,
        error: GatewayHealthError.badResponse,
      );
    }

    final name = json['name'];
    return GatewayHealthResult.ok(
      latencyMs: sw.elapsedMilliseconds,
      name: name is String ? name : null,
    );
  }

  static GatewayHealthError _mapDioError(DioException e) {
    return switch (e.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.sendTimeout =>
        GatewayHealthError.timeout,
      DioExceptionType.badCertificate => GatewayHealthError.certificate,
      DioExceptionType.badResponse => GatewayHealthError.httpStatus,
      // connectionError / cancel / unknown
      _ => GatewayHealthError.connection,
    };
  }

  /// Dio 在 `ResponseType.json` 下已经把 JSON 解成 Map；个别网关会回
  /// `text/plain`，那就还是字符串，这里兜一手再解一次。
  static Map<String, dynamic>? _asJsonObject(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is String) {
      try {
        final decoded = jsonDecode(data);
        if (decoded is Map<String, dynamic>) return decoded;
      } catch (_) {/* 不是 JSON，按 badResponse 处理 */}
    }
    return null;
  }
}
