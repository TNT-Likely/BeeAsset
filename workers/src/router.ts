// 路由分发：根据 URL 路径和 category 选择合适的 source adapter。
// KV 缓存命中时直接返回；未命中时调源站，成功后回写 KV。

import { cacheKey, getCached, setCached, type Env } from './cache.js';
import { fetchBinanceQuote } from './sources/binance.js';
import {
  coingeckoCryptoSearch,
  fetchCoingeckoHistory,
} from './sources/coingecko.js';
import {
  eastmoneyFundSearch,
  eastmoneyStockSearch,
  fetchEastmoneyFundHistory,
  fetchEastmoneyFundQuote,
} from './sources/eastmoney.js';
import { fetchFxHistory, fetchFxRates } from './sources/fx.js';
import {
  fetchYahooHistory,
  fetchYahooQuote,
  yahooSearch,
} from './sources/yahoo.js';
import {
  errorResponse,
  jsonResponse,
  type AssetCategory,
  type FxRates,
  type Quote,
  type SearchResponse,
  type SearchResult,
} from './shape.js';

const CATEGORIES: AssetCategory[] = [
  'stock',
  'crypto',
  'etf',
  'fund',
  'commodity',
  'cash',
  'other',
];

function pickAdapter(
  category: AssetCategory,
): (symbol: string, category: AssetCategory) => Promise<Quote> {
  switch (category) {
    case 'crypto':
      return fetchBinanceQuote;
    case 'stock':
    case 'etf':
    case 'commodity': // Yahoo 期货 ticker：GC=F / SI=F / CL=F 等，走 Yahoo chart
      return fetchYahooQuote;
    case 'fund':
      return fetchEastmoneyFundQuote;
    // cash / other 没源 —— cash 走 fx 汇率折算（W7）；other 用 manualPrice
    default:
      throw new Error(`category_not_supported:${category}`);
  }
}

export async function handleQuote(
  request: Request,
  env: Env,
): Promise<Response> {
  const url = new URL(request.url);
  const symbol = url.searchParams.get('symbol')?.trim() ?? '';
  const categoryRaw = url.searchParams.get('category')?.trim().toLowerCase() ?? '';

  if (!symbol) return errorResponse('missing_param:symbol');
  if (!CATEGORIES.includes(categoryRaw as AssetCategory)) {
    return errorResponse(`invalid_category:${categoryRaw}`);
  }
  const category = categoryRaw as AssetCategory;

  const key = cacheKey('quote', category, symbol);

  // KV hit?
  const cached = await getCached<Quote>(env, key);
  if (cached) {
    return jsonResponse(cached, 200, Number(env.QUOTE_CACHE_TTL ?? '300'));
  }

  try {
    const adapter = pickAdapter(category);
    const quote = await adapter(symbol, category);
    await setCached(env, key, quote);
    return jsonResponse(quote, 200, Number(env.QUOTE_CACHE_TTL ?? '300'));
  } catch (e) {
    const msg = e instanceof Error ? e.message : 'unknown';
    // category_not_supported → 501；其他源错 → 502
    if (msg.startsWith('category_not_supported')) {
      return errorResponse(msg, 501);
    }
    return errorResponse(msg, 502);
  }
}

/// GET /history?symbol=NVDA&category=stock&range=3mo
///
/// 按 category 路由到不同源：
///   stock / etf / commodity → Yahoo chart
///   crypto                  → CoinGecko market_chart（usd 计价）
///   fund                    → eastmoney lsjz（6 位代码，CNY 计价）
///   cash / other            → 无源，返空
///
/// symbol 格式由上游 pickSearchResult 已经归一（stock/etf 是 Yahoo 兼容，
/// crypto 是纯 coin code，fund 是 6 位数字）。
export async function handleHistory(request: Request): Promise<Response> {
  const url = new URL(request.url);
  const symbol = url.searchParams.get('symbol')?.trim() ?? '';
  const range = url.searchParams.get('range')?.trim() ?? '3mo';
  const category =
      url.searchParams.get('category')?.trim().toLowerCase() ?? '';
  const allowed = ['1mo', '3mo', '6mo', '1y', '2y', '5y', 'max'];
  if (!symbol) return errorResponse('missing_param:symbol');
  if (!allowed.includes(range)) {
    return errorResponse(`invalid_range:${range}`);
  }
  try {
    let points: Array<{ ts: number; close: number }> = [];
    switch (category) {
      case 'crypto':
        points = await fetchCoingeckoHistory(symbol, range);
        break;
      case 'fund':
        points = await fetchEastmoneyFundHistory(symbol, range);
        break;
      case 'cash':
      case 'other':
        points = []; // 无历史源
        break;
      default: // stock / etf / commodity / 未指定
        points = await fetchYahooHistory(symbol, range);
    }
    return jsonResponse(
      {
        symbol,
        range,
        points: points.map((p) => ({ t: p.ts, c: p.close })),
      },
      200,
      300,
    );
  } catch (e) {
    const msg = e instanceof Error ? e.message : 'unknown';
    return errorResponse(msg, 502);
  }
}

export function handleHealth(): Response {
  return jsonResponse({
    ok: true,
    name: 'bee-gateway',
    ts: new Date().toISOString(),
  });
}

/// GET /fx?base=CNY
///
/// 返回 base 到主要货币的汇率映射（包含 base 自身 = 1）。
/// 缓存 KV 6h —— 汇率不会分钟级跳，前端 FxService 本地再缓一层就足够。
///
/// 汇率换算约定（重要）：frankfurter 返的是"1 base = rate target"。
/// 所以 USD → CNY：要先拿 base=USD 的 rates.CNY。
/// 或者更常见：base=CNY 时拿到 rates.USD = 0.14，那么 1 USD = 1/0.14 ≈ 7.2 CNY。
/// 客户端要跟这个约定一致。
export async function handleFx(
  request: Request,
  env: Env,
): Promise<Response> {
  const url = new URL(request.url);
  const base = url.searchParams.get('base')?.trim().toUpperCase() ?? 'CNY';
  if (!/^[A-Z]{3}$/.test(base)) {
    return errorResponse(`invalid_base:${base}`);
  }
  const key = cacheKey('fx', 'any', base);
  const cached = await getCached<FxRates>(env, key);
  const ttl = Number(env.FX_CACHE_TTL ?? '21600'); // 6h 默认
  if (cached) {
    return jsonResponse(cached, 200, ttl);
  }
  try {
    const rates = await fetchFxRates(base);
    await setCached(env, key, rates, ttl);
    return jsonResponse(rates, 200, ttl);
  } catch (e) {
    const msg = e instanceof Error ? e.message : 'unknown';
    return errorResponse(msg, 502);
  }
}

/// GET /fx-history?base=USD&target=CNY&range=3mo
///
/// base → target 的历史汇率（每日收盘）。用在 cash 类资产详情页的 FX 走势图。
/// 缓存 KV 6h（跟 /fx 同级）；range 按工作日 frankfurter 返，前端绘图按点绘就行。
export async function handleFxHistory(
  request: Request,
  env: Env,
): Promise<Response> {
  const url = new URL(request.url);
  const base = url.searchParams.get('base')?.trim().toUpperCase() ?? '';
  const target = url.searchParams.get('target')?.trim().toUpperCase() ?? '';
  const range = url.searchParams.get('range')?.trim() ?? '3mo';
  if (!/^[A-Z]{3}$/.test(base)) return errorResponse(`invalid_base:${base}`);
  if (!/^[A-Z]{3}$/.test(target)) return errorResponse(`invalid_target:${target}`);
  const allowed = ['1mo', '3mo', '6mo', '1y', '2y', '5y', 'max'];
  if (!allowed.includes(range)) return errorResponse(`invalid_range:${range}`);
  if (base === target) {
    return jsonResponse({ base, target, range, points: [] }, 200, 3600);
  }
  const key = cacheKey('fxhist', base, target, range);
  const cached = await getCached<{ points: Array<{ t: number; c: number }> }>(env, key);
  const ttl = Number(env.FX_CACHE_TTL ?? '21600');
  if (cached) {
    return jsonResponse({ base, target, range, ...cached }, 200, ttl);
  }
  try {
    const points = await fetchFxHistory(base, target, range);
    const body = {
      base,
      target,
      range,
      points: points.map((p) => ({ t: p.ts, c: p.close })),
    };
    await setCached(env, key, { points: body.points }, ttl);
    return jsonResponse(body, 200, ttl);
  } catch (e) {
    const msg = e instanceof Error ? e.message : 'unknown';
    return errorResponse(msg, 502);
  }
}

/// GET /search?q=...&category=stock
///
/// category 可空：为空时混合多个源的结果。
/// - stock / etf / crypto → Yahoo
/// - fund → 东方财富（支持 6 位代码 + 中文名模糊）+ Yahoo（海外基金 ADR）
/// - commodity / cash / other → 暂无搜索源，返空让客户端 fallback 手填
export async function handleSearch(request: Request): Promise<Response> {
  const url = new URL(request.url);
  const q = url.searchParams.get('q')?.trim() ?? '';
  const categoryRaw = url.searchParams.get('category')?.trim().toLowerCase();

  if (q.length < 1) return errorResponse('missing_param:q');
  if (q.length > 64) return errorResponse('q_too_long');

  let filter: AssetCategory | null = null;
  if (categoryRaw != null && categoryRaw !== '') {
    if (!CATEGORIES.includes(categoryRaw as AssetCategory)) {
      return errorResponse(`invalid_category:${categoryRaw}`);
    }
    filter = categoryRaw as AssetCategory;
    if (!['stock', 'etf', 'fund', 'crypto'].includes(filter)) {
      return jsonResponse({ query: q, results: [] } satisfies SearchResponse);
    }
  }

  try {
    // 各源独立 .catch 降级成空列表；单源挂掉不拖累整个 /search。
    const sources: Array<Promise<SearchResult[]>> = [];

    // Yahoo：stock / etf / fund 的英文搜索主力（海外 ADR + 基金补充）。
    // **故意跳过 crypto** —— Yahoo 返的是币对（BTC-USD 之类），对个人资产管理
    // 没意义；crypto 专门走 CoinGecko 拿现货列表。
    if (filter == null || ['stock', 'etf', 'fund'].includes(filter)) {
      sources.push(yahooSearch(q, filter).catch((e) => {
        console.error('yahooSearch failed', e);
        return [] as SearchResult[];
      }));
    }

    // CoinGecko：crypto 搜索主力，返现货 coin（BTC / ETH），不带币对。
    // 存进 Drift 的 symbol 就是 "BTC"，下游 fetchBinanceQuote 会自动拼 USDT。
    if (filter == null || filter === 'crypto') {
      sources.push(
        coingeckoCryptoSearch(q).catch((e) => {
          console.error('coingeckoCryptoSearch failed', e);
          return [] as SearchResult[];
        }),
      );
    }

    // 东方财富 stock：A 股 / 港股 / 美股中文名搜索主力 —— Yahoo 对中文不稳，
    // eastmoney 在国内网络更快。结果 symbol 改写成 Yahoo 兼容格式
    // （.SS / .SZ / .HK），下游 fetchYahooQuote 能直接复用。
    if (filter == null || filter === 'stock' || filter === 'etf') {
      sources.push(
        eastmoneyStockSearch(q).catch((e) => {
          console.error('eastmoneyStockSearch failed', e);
          return [] as SearchResult[];
        }),
      );
    }
    // 东方财富 fund：专管 fund。
    if (filter == null || filter === 'fund') {
      sources.push(
        eastmoneyFundSearch(q).catch((e) => {
          console.error('eastmoneyFundSearch failed', e);
          return [] as SearchResult[];
        }),
      );
    }
    const batches = await Promise.all(sources);
    const merged: SearchResult[] = [];
    const seen = new Set<string>(); // 去重 key = symbol+category
    for (const batch of batches) {
      for (const r of batch) {
        const key = `${r.symbol}@${r.category}`;
        if (seen.has(key)) continue;
        seen.add(key);
        merged.push(r);
      }
    }
    const body: SearchResponse = { query: q, results: merged };
    return jsonResponse(body, 200, 60);
  } catch (e) {
    const msg = e instanceof Error ? e.message : 'unknown';
    return errorResponse(msg, 502);
  }
}
