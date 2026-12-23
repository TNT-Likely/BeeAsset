// CoinGecko —— 加密货币搜索。
//
// 端点：https://api.coingecko.com/api/v3/search?query=<q>
// 返回：
//   {
//     "coins": [
//       {
//         "id": "bitcoin",
//         "name": "Bitcoin",
//         "symbol": "btc",
//         "market_cap_rank": 1,
//         ...
//       }, ...
//     ],
//     "exchanges": [...], "categories": [...], ...
//   }
//
// 选 CoinGecko 而不是 Yahoo 的关键原因：
//   - Yahoo 搜索对 crypto 返的是币对（BTC-USD / BTC-EUR / BTC-JPY），
//     对个人资产管理毫无意义 —— 用户持有"0.5 BTC"，不是"0.5 BTC-USD"
//   - CoinGecko 只返现货 coin，symbol 纯净（btc / eth / sol），报价阶段再
//     走 Binance 自动拼 USDT 对
//   - 免费额度 10-30 req/min，够 MVP；router 层加 60s 边缘 cache

import type { HistoryPoint, SearchResult } from '../shape.js';

const ENDPOINT = 'https://api.coingecko.com/api/v3/search';

const UA =
  'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36';

interface CgSearchResponse {
  coins?: Array<{
    id?: string;
    name?: string;
    symbol?: string;
    market_cap_rank?: number | null;
  }>;
}

/// 搜索现货加密货币。按 market_cap_rank 升序（排名高在前）截取前 15 个。
export async function coingeckoCryptoSearch(
  query: string,
): Promise<SearchResult[]> {
  const url = `${ENDPOINT}?query=${encodeURIComponent(query)}`;
  const res = await fetch(url, {
    headers: { 'user-agent': UA, 'accept': 'application/json' },
  });
  if (!res.ok) {
    throw new Error(`coingecko_http_${res.status}`);
  }
  const body = (await res.json()) as CgSearchResponse;
  const coins = body.coins ?? [];
  // 有 rank 的靠前；没 rank 的排最后。稳定排序靠 Array.prototype.sort，key=rank 优先
  coins.sort((a, b) => {
    const ra = a.market_cap_rank ?? Number.MAX_SAFE_INTEGER;
    const rb = b.market_cap_rank ?? Number.MAX_SAFE_INTEGER;
    return ra - rb;
  });

  const out: SearchResult[] = [];
  for (const c of coins.slice(0, 15)) {
    if (!c.symbol || !c.name) continue;
    // Binance 报价 adapter 会自动把 symbol 拼成 XXXUSDT；这里只给纯 coin code。
    const sym = c.symbol.toUpperCase();
    out.push({
      symbol: sym,
      displayName: c.name,
      category: 'crypto',
      currency: 'USDT', // 默认报价基准；客户端可在 form 页改
      exchange: c.market_cap_rank != null ? `Rank #${c.market_cap_rank}` : 'Crypto',
      source: 'coingecko',
    });
  }
  return out;
}

// ─── 历史 K 线 ───
//
// 端点：GET /api/v3/coins/{id}/market_chart?vs_currency=usd&days=30
// 返回：{ prices: [[ms, usd], ...], market_caps: [...], total_volumes: [...] }
//
// CoinGecko 要 coin_id（不是 symbol）。硬编码 top 50 映射覆盖主流；未命中的
// 小众币种返空让上游展示占位。

const CG_HISTORY_ENDPOINT = 'https://api.coingecko.com/api/v3/coins';

// symbol → coin_id；按市值 top ~50 列入。用户若搜出来选了这里没有的币，
// sparkline 会空 —— 可接受，MVP 不要全量静态表（14k 行 JSON 不值得打包）。
const SYMBOL_TO_ID: Record<string, string> = {
  BTC: 'bitcoin',
  ETH: 'ethereum',
  USDT: 'tether',
  BNB: 'binancecoin',
  SOL: 'solana',
  USDC: 'usd-coin',
  XRP: 'ripple',
  DOGE: 'dogecoin',
  TON: 'the-open-network',
  ADA: 'cardano',
  AVAX: 'avalanche-2',
  TRX: 'tron',
  SHIB: 'shiba-inu',
  DOT: 'polkadot',
  LINK: 'chainlink',
  BCH: 'bitcoin-cash',
  NEAR: 'near',
  MATIC: 'matic-network',
  LTC: 'litecoin',
  ICP: 'internet-computer',
  UNI: 'uniswap',
  LEO: 'leo-token',
  APT: 'aptos',
  HBAR: 'hedera-hashgraph',
  XLM: 'stellar',
  ETC: 'ethereum-classic',
  CRO: 'crypto-com-chain',
  FIL: 'filecoin',
  ARB: 'arbitrum',
  OP: 'optimism',
  ATOM: 'cosmos',
  VET: 'vechain',
  MKR: 'maker',
  IMX: 'immutable-x',
  INJ: 'injective-protocol',
  RNDR: 'render-token',
  TIA: 'celestia',
  GRT: 'the-graph',
  AAVE: 'aave',
  FTM: 'fantom',
  ALGO: 'algorand',
  XTZ: 'tezos',
  SUI: 'sui',
  PEPE: 'pepe',
  WLD: 'worldcoin-wld',
  SEI: 'sei-network',
  RUNE: 'thorchain',
  JUP: 'jupiter-exchange-solana',
  STX: 'blockstack',
  FLOKI: 'floki',
};

/// range 映射到 CoinGecko 的 days 参数。
function rangeToDays(range: string): number {
  switch (range) {
    case '1mo': return 30;
    case '3mo': return 90;
    case '6mo': return 180;
    case '1y': return 365;
    case '2y': return 730;
    case '5y': return 1825;
    case 'max': return 3650;
    default: return 30;
  }
}

interface CgHistoryResponse {
  prices?: Array<[number, number]>;
}

export async function fetchCoingeckoHistory(
  symbol: string,
  range: string,
): Promise<HistoryPoint[]> {
  const id = SYMBOL_TO_ID[symbol.toUpperCase()];
  if (!id) {
    // 不在主流清单里，直接返空。前端展示占位。
    return [];
  }
  const days = rangeToDays(range);
  const url =
    `${CG_HISTORY_ENDPOINT}/${id}/market_chart?vs_currency=usd&days=${days}`;
  const res = await fetch(url, {
    headers: { 'user-agent': UA, 'accept': 'application/json' },
  });
  if (!res.ok) {
    throw new Error(`coingecko_history_http_${res.status}`);
  }
  const body = (await res.json()) as CgHistoryResponse;
  const prices = body.prices ?? [];
  const out: HistoryPoint[] = [];
  for (const [ms, usd] of prices) {
    if (typeof ms !== 'number' || typeof usd !== 'number') continue;
    out.push({ ts: Math.floor(ms / 1000), close: usd });
  }
  return out;
}

