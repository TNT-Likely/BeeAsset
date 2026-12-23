// Yahoo Finance 非官方接口 —— 覆盖美股 / ETF / 港股 / 指数 / 部分 A 股 ADR。
//
// 注意：非官方接口偶发 429（限流）、格式变更、风控阻断；Worker 层需做好错误处理。
// 实际源站：
//   报价：https://query1.finance.yahoo.com/v8/finance/chart/{SYMBOL}
//   搜索：https://query2.finance.yahoo.com/v1/finance/search?q=...

import type {
  AssetCategory,
  HistoryPoint,
  Quote,
  SearchResult,
} from '../shape.js';

const ENDPOINT = 'https://query1.finance.yahoo.com/v8/finance/chart';
const SEARCH_ENDPOINT = 'https://query2.finance.yahoo.com/v1/finance/search';

const UA =
  'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36';

interface YahooChartResponse {
  chart: {
    result?: Array<{
      meta: {
        regularMarketPrice?: number;
        chartPreviousClose?: number;
        currency?: string;
        symbol?: string;
      };
    }>;
    error?: { code: string; description: string } | null;
  };
}

export async function fetchYahooQuote(
  symbol: string,
  category: AssetCategory,
): Promise<Quote> {
  const url = `${ENDPOINT}/${encodeURIComponent(symbol)}?interval=1d&range=1d`;
  const res = await fetch(url, {
    headers: {
      // Yahoo 经常对无 UA 的请求返回 403
      'user-agent': UA,
      'accept': 'application/json',
    },
  });

  if (!res.ok) {
    throw new Error(`yahoo_http_${res.status}`);
  }

  const body = (await res.json()) as YahooChartResponse;
  if (body.chart.error) {
    throw new Error(`yahoo_api_error:${body.chart.error.code}`);
  }
  const result = body.chart.result?.[0];
  if (!result || result.meta.regularMarketPrice == null) {
    throw new Error('yahoo_no_price');
  }

  const price = result.meta.regularMarketPrice;
  const prev = result.meta.chartPreviousClose;
  const change =
    prev != null && prev !== 0 ? ((price - prev) / prev) * 100 : undefined;

  return {
    symbol,
    category,
    price: String(price),
    currency: result.meta.currency ?? 'USD',
    dayChangePercent: change != null ? change.toFixed(4) : undefined,
    fetchedAt: new Date().toISOString(),
    source: 'yahoo',
  };
}

// ─── 搜索 ───

interface YahooSearchResponse {
  quotes?: Array<{
    symbol?: string;
    shortname?: string;
    longname?: string;
    quoteType?: string; // EQUITY / ETF / MUTUALFUND / CRYPTOCURRENCY / INDEX / OPTION / FUTURE
    exchDisp?: string; // NASDAQ / NYSE / ...
  }>;
}

/// quoteType → BeeAssets AssetCategory 的映射。未知 quoteType 过滤掉。
function mapQuoteType(qt?: string): AssetCategory | null {
  switch (qt) {
    case 'EQUITY':
      return 'stock';
    case 'ETF':
      return 'etf';
    case 'MUTUALFUND':
      return 'fund';
    case 'CRYPTOCURRENCY':
      return 'crypto';
    default:
      return null;
  }
}

/// 搜索股票 / ETF / 基金。query 传用户输入，支持 symbol 和中文/英文名。
/// filterCategory 为 null 时返回全部可识别类型；非 null 时只返回该类型。
// ─── 历史 K 线 ───

interface YahooHistoryResponse {
  chart: {
    result?: Array<{
      timestamp?: number[];
      indicators?: {
        quote?: Array<{ close?: (number | null)[] }>;
      };
    }>;
    error?: { code: string; description: string } | null;
  };
}

/// 拉历史收盘价序列。range: 1mo / 3mo / 6mo / 1y；interval 固定 1d。
/// symbol 用 Yahoo 原生格式（AAPL / 600519.SS / 0700.HK / GC=F 等），
/// fetchYahooQuote / catalog 已经做了格式归一，这里不再转换。
export async function fetchYahooHistory(
  symbol: string,
  range: string,
): Promise<HistoryPoint[]> {
  const url =
    `${ENDPOINT}/${encodeURIComponent(symbol)}?interval=1d&range=${range}`;
  const res = await fetch(url, {
    headers: { 'user-agent': UA, 'accept': 'application/json' },
  });
  if (!res.ok) {
    throw new Error(`yahoo_history_http_${res.status}`);
  }
  const body = (await res.json()) as YahooHistoryResponse;
  if (body.chart.error) {
    throw new Error(`yahoo_history_err:${body.chart.error.code}`);
  }
  const result = body.chart.result?.[0];
  const ts = result?.timestamp ?? [];
  const closes = result?.indicators?.quote?.[0]?.close ?? [];
  if (ts.length === 0 || closes.length === 0) {
    throw new Error('yahoo_history_no_data');
  }
  const out: HistoryPoint[] = [];
  for (let i = 0; i < ts.length && i < closes.length; i++) {
    const c = closes[i];
    if (c == null) continue; // Yahoo 偶尔插 null（停牌日）
    out.push({ ts: ts[i], close: c });
  }
  return out;
}

export async function yahooSearch(
  query: string,
  filterCategory: AssetCategory | null,
): Promise<SearchResult[]> {
  const url = `${SEARCH_ENDPOINT}?q=${encodeURIComponent(query)}&quotesCount=10&newsCount=0&enableFuzzyQuery=false`;
  const res = await fetch(url, {
    headers: { 'user-agent': UA, 'accept': 'application/json' },
  });

  if (!res.ok) {
    throw new Error(`yahoo_http_${res.status}`);
  }

  const body = (await res.json()) as YahooSearchResponse;
  const quotes = body.quotes ?? [];
  const results: SearchResult[] = [];
  for (const q of quotes) {
    const cat = mapQuoteType(q.quoteType);
    if (cat == null) continue;
    if (filterCategory != null && cat !== filterCategory) continue;
    if (!q.symbol) continue;
    results.push({
      symbol: q.symbol,
      displayName: q.longname ?? q.shortname ?? q.symbol,
      category: cat,
      exchange: q.exchDisp,
      source: 'yahoo',
    });
  }
  return results;
}
