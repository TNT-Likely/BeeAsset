// 统一响应 shape。所有 source adapter 返回 Quote；路由层直接序列化到客户端。
//
// 金额字段全部 string（Dart 端用 package:decimal 解析，避免 double 精度）。

export type AssetCategory =
  | 'stock'
  | 'crypto'
  | 'etf'
  | 'fund'
  | 'commodity'
  | 'cash'
  | 'other';

export type PriceSource =
  | 'yahoo'
  | 'binance'
  | 'coingecko'
  | 'eastmoney'
  | 'metal'
  | 'manual';

export interface Quote {
  symbol: string;
  category: AssetCategory;
  price: string;
  currency: string;
  dayChangePercent?: string;
  fetchedAt: string; // ISO 8601
  source: PriceSource;
}

export interface FxRates {
  base: string; // e.g. 'CNY'
  rates: Record<string, string>; // { USD: '0.1385', HKD: '1.08', ... }
  fetchedAt: string;
  source: 'boc' | 'open-er-api' | 'manual';
}

/// 一条搜索结果。client 侧只需要 symbol + displayName + category + currency 回填表单。
export interface SearchResult {
  symbol: string;
  displayName: string; // shortname / longname 二选一
  category: AssetCategory;
  currency?: string; // USD / HKD / CNY ...
  exchange?: string; // NASDAQ / HKEX / SSE ...
  source: PriceSource;
}

export interface SearchResponse {
  query: string;
  results: SearchResult[];
}

/// 历史 K 线的一个数据点。`ts` 秒级 Unix。
export interface HistoryPoint {
  ts: number;
  close: number;
}

export interface ErrorResponse {
  error: string;
  detail?: string;
}

// ─── 通用 JSON 响应辅助 ───

export function jsonResponse(body: unknown, status = 200, maxAgeSec = 0): Response {
  const headers: Record<string, string> = {
    'content-type': 'application/json; charset=utf-8',
    'access-control-allow-origin': '*', // 客户端本地 & Web 预览都能调
  };
  if (maxAgeSec > 0) {
    headers['cache-control'] = `public, max-age=${maxAgeSec}`;
  }
  return new Response(JSON.stringify(body), { status, headers });
}

export function errorResponse(err: string, status = 400, detail?: string): Response {
  return jsonResponse({ error: err, detail } satisfies ErrorResponse, status);
}
