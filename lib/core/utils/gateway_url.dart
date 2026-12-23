// 行情网关地址的校验与归一化。
//
// 用户可以在「设置 → 数据 → 行情网关」里填自建 Worker 的地址。这里负责把粘贴
// 进来的各种写法（带不带协议、误粘了接口路径或整条请求 URL、末尾斜杠……）
// 归一成 PriceService 能直接拼 `/quote` 等路径的形式，并挡掉明显不合法的输入。
//
// 纯 Dart、无依赖：主 isolate 的 Provider 和后台波动检测的 isolate 都用它，
// 保证两边算出来的「实际生效地址」一致。

/// 归一化用户输入的网关地址；不合法时返回 null。
///
/// 规则：
/// - 没写协议的默认补 `https://`
/// - 只接受 `https`；`allowInsecure` 时额外放行本机 / 模拟器地址上的 `http`
///   （debug 构建连本地 `wrangler dev` 用）
/// - 自动去掉误粘的接口后缀（`/health`、`/quote`、`/fx` …）和末尾斜杠
/// - 必须有主机名；不允许带账号密码；query / fragment 只在「整条请求 URL」
///   （如 `.../quote?symbol=NVDA`）这种可识别的情况下被丢弃，其余一律拒绝
String? normalizeGatewayUrl(String raw, {bool allowInsecure = false}) {
  final input = raw.trim();
  if (input.isEmpty) return null;
  // 首尾空白已去掉，中间还有空白一定是粘贴坏了。非 ASCII 同理：主机名里的
  // 中文需要 punycode 才能请求，这里不替用户转换。
  if (RegExp(r'[^\x00-\x7F]|\s').hasMatch(input)) return null;

  final withScheme = RegExp(r'^[a-zA-Z][a-zA-Z0-9+.\-]*://').hasMatch(input)
      ? input
      : 'https://$input';
  final Uri uri;
  try {
    uri = Uri.parse(withScheme);
  } on FormatException {
    return null;
  }

  if (uri.userInfo.isNotEmpty) return null;
  final scheme = uri.scheme.toLowerCase();
  final host = uri.host.toLowerCase();
  if (host.isEmpty) return null;

  if (scheme != 'https') {
    final insecureAllowed =
        allowInsecure && scheme == 'http' && _insecureHosts.contains(host);
    if (!insecureAllowed) return null;
  }

  // 注：`..` 这类相对路径段在 Uri.parse 阶段就被消解掉了，到不了这里。
  var path = uri.path;

  // 整条请求 URL（带 query / fragment）只在路径是已知接口时才认
  if ((uri.hasQuery || uri.hasFragment) && !_endsWithKnownEndpoint(path)) {
    return null;
  }

  // 去掉误粘的接口后缀。可能叠了好层（`/fx/health`、`/health/`），所以循环：
  // 每轮先清末尾斜杠，再看结尾是不是已知接口。
  var changed = true;
  while (changed) {
    changed = false;
    while (path.endsWith('/')) {
      path = path.substring(0, path.length - 1);
      changed = true;
    }
    for (final suffix in _endpointSuffixes) {
      if (path.toLowerCase().endsWith(suffix)) {
        path = path.substring(0, path.length - suffix.length);
        changed = true;
        break;
      }
    }
  }

  final defaultPort = scheme == 'https' ? 443 : 80;
  // Uri.host 给的 IPv6 地址不带方括号，拼回去必须补上
  final out = StringBuffer(scheme)
    ..write('://')
    ..write(host.contains(':') ? '[$host]' : host);
  if (uri.hasPort && uri.port != defaultPort) out.write(':${uri.port}');
  out.write(path);
  return out.toString();
}

/// 实际生效的网关地址：用户设置优先；没设、或存的值按现在的规则已不合法
/// （比如 debug 构建存的本地地址被带进了正式版），就回退到 [fallback]。
String effectiveGatewayUrl(
  String? stored, {
  required String fallback,
  bool allowInsecure = false,
}) {
  return normalizeGatewayUrl(stored ?? '', allowInsecure: allowInsecure) ??
      fallback;
}

/// 网关地址用于展示的短形式：去掉协议（`gw.beejz.com`）。
String gatewayDisplayHost(String url) =>
    url.replaceFirst(RegExp(r'^https?://'), '');

bool _endsWithKnownEndpoint(String path) {
  final lower = path.toLowerCase();
  return _endpointSuffixes.any(lower.endsWith);
}

/// Worker 暴露的接口路径。`/fx-history` 要排在 `/fx` 前面，否则
/// `.../fx-history` 会被当成 `.../fx` + `-history`。
const List<String> _endpointSuffixes = [
  '/fx-history',
  '/history',
  '/health',
  '/search',
  '/quote',
  '/fx',
];

/// 只在 debug 构建（`allowInsecure`）放行 http 的主机：本机与 Android 模拟器。
const Set<String> _insecureHosts = {
  'localhost',
  '127.0.0.1',
  '::1', // Uri.host 对 IPv6 不带方括号
  '10.0.2.2',
};
