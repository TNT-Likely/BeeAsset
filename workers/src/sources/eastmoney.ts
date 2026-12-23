// 东方财富（天天基金）—— 覆盖中国内地公募基金。
//
// 报价：https://fundgz.1234567.com.cn/js/{code}.js?rt={ts}
//   返回 JSONP：jsonpgz({"fundcode":"000001","name":"华夏成长混合",
//     "jzrq":"2024-01-26","dwjz":"0.9240","gsz":"0.9256",
//     "gszzl":"0.17","gztime":"2024-01-29 15:00"});
//
// **缓存策略**（2026-04 加）：eastmoney + fundgz 是 0% 缓存命中（dashboard 显示），
// 因为：
//   1. URL 里 `rt=${Date.now()}` 每毫秒不同，CF edge cache 永远 miss
//   2. 上游不发 Cache-Control header
// 修法：把 rt 量化到时间桶（quote 5 分钟 / history 24 小时）+ 显式 cf.cacheTtl，
// 让 CF edge HTTP cache 能命中。基金净值是 T+1 每天 1 次，5 分钟桶不影响实时性。
//   字段含义：
//     dwjz  = 单位净值（T-1 日收盘官方）
//     gsz   = 估算净值（盘中实时估算，非交易日返回上次值）
//     gszzl = 估算涨跌率
//     jzrq  = 净值日期
//
// 搜索：https://fundsuggest.eastmoney.com/FundSearch/api/FundSearchAPI.ashx
//       ?m=1&key=<query>&_=<ts>
//   返回 JSONP，包 Datas 数组，每条 { CODE, NAME, CATEGORYDESC, FundBaseInfo, ... }
//
// 基金代码是 6 位数字；客户端传的 symbol 就是这个 code。

import type {
  AssetCategory,
  HistoryPoint,
  Quote,
  SearchResult,
} from '../shape.js';

const QUOTE_ENDPOINT = 'https://fundgz.1234567.com.cn/js';
const SEARCH_ENDPOINT =
  'https://fundsuggest.eastmoney.com/FundSearch/api/FundSearchAPI.ashx';

const UA =
  'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36';

// 把毫秒时间戳量化到指定秒桶，让相同 bucket 内的请求 URL 完全一致 → CF edge
// cache 能命中。bucketSec=300 代表 5 分钟桶,86400 代表 1 天桶。
function bucketTs(bucketSec: number): number {
  const bucketMs = bucketSec * 1000;
  return Math.floor(Date.now() / bucketMs) * bucketMs;
}

// 主动告诉 CF：把这个 fetch 响应缓存 ttl 秒,即使上游没发 Cache-Control。
function cfCacheOpts(ttlSec: number): RequestInit['cf'] {
  return {
    cacheTtl: ttlSec,
    cacheEverything: true,
  };
}

interface EmFundQuoteJson {
  fundcode: string;
  name: string;
  jzrq: string;
  dwjz: string;
  gsz?: string;
  gszzl?: string;
  gztime?: string;
}

/// 解析 `jsonpgz({...});` 或类似 callback(...) 包装的字符串。
/// 抛错时 message 以 eastmoney_ 开头，router 会映射成 502。
function stripJsonp(raw: string, callbackHint: string): unknown {
  const trimmed = raw.trim();
  // 找 '(' 和最后一个 ')'；中间就是 JSON body。
  const open = trimmed.indexOf('(');
  const close = trimmed.lastIndexOf(')');
  if (open === -1 || close === -1 || close <= open) {
    throw new Error(`eastmoney_invalid_jsonp:${callbackHint}`);
  }
  const body = trimmed.slice(open + 1, close);
  try {
    return JSON.parse(body);
  } catch {
    throw new Error(`eastmoney_parse:${callbackHint}`);
  }
}

export async function fetchEastmoneyFundQuote(
  symbol: string,
  category: AssetCategory,
): Promise<Quote> {
  if (!/^\d{6}$/.test(symbol)) {
    throw new Error(`eastmoney_invalid_fund_code:${symbol}`);
  }
  // 5 分钟桶 → 同一 5 分钟内同一 fund 的请求只打源站 1 次,其余命中 CF edge cache
  const url = `${QUOTE_ENDPOINT}/${symbol}.js?rt=${bucketTs(300)}`;
  const res = await fetch(url, {
    cf: cfCacheOpts(300),
    headers: {
      'user-agent': UA,
      'referer': 'https://fund.eastmoney.com/',
    },
  });
  if (res.status === 404) {
    throw new Error('eastmoney_fund_not_found');
  }
  if (!res.ok) {
    throw new Error(`eastmoney_http_${res.status}`);
  }
  const text = await res.text();
  // 某些基金没实时估值时，接口会返回空字符串（200 OK, body empty）
  if (text.trim().length === 0) {
    throw new Error('eastmoney_no_price');
  }
  const parsed = stripJsonp(text, 'quote') as EmFundQuoteJson;
  if (!parsed.fundcode || (!parsed.gsz && !parsed.dwjz)) {
    throw new Error('eastmoney_no_price');
  }
  // 优先用估值（盘中实时）；非交易时间 eastmoney 返回昨天的 gsz，也 OK。
  // 若完全没 gsz（历史数据缺），退到 dwjz。
  const price = parsed.gsz ?? parsed.dwjz;
  const change =
    parsed.gszzl != null && parsed.gszzl !== ''
      ? Number(parsed.gszzl).toFixed(4)
      : undefined;

  return {
    symbol,
    category,
    price,
    currency: 'CNY', // 公募基金净值都 CNY
    dayChangePercent: change,
    fetchedAt: new Date().toISOString(),
    source: 'eastmoney',
  };
}

interface EmSearchResponse {
  Datas?: Array<{
    CODE?: string;
    NAME?: string;
    CATEGORYDESC?: string; // 混合型 / 股票型 / 债券型 / ETF / ...
  }>;
  ErrCode?: number;
}

export async function eastmoneyFundSearch(
  query: string,
): Promise<SearchResult[]> {
  // 1 小时桶：搜索结果（基金代码 + 名称）几乎不变
  const url = `${SEARCH_ENDPOINT}?m=1&key=${encodeURIComponent(query)}&_=${bucketTs(3600)}`;
  const res = await fetch(url, {
    cf: cfCacheOpts(3600),
    headers: {
      'user-agent': UA,
      'referer': 'https://fund.eastmoney.com/',
    },
  });
  if (!res.ok) {
    throw new Error(`eastmoney_search_http_${res.status}`);
  }
  const text = await res.text();
  // eastmoney 搜索返回时而是 JSONP 时而是纯 JSON；优先尝试直接 parse，否则 strip。
  let data: EmSearchResponse;
  try {
    data = JSON.parse(text) as EmSearchResponse;
  } catch {
    data = stripJsonp(text, 'search') as EmSearchResponse;
  }
  if (data.ErrCode && data.ErrCode !== 0) {
    throw new Error(`eastmoney_search_err_${data.ErrCode}`);
  }
  const items = data.Datas ?? [];
  const out: SearchResult[] = [];
  for (const it of items) {
    if (!it.CODE || !it.NAME) continue;
    out.push({
      symbol: it.CODE,
      displayName: it.NAME,
      category: 'fund',
      currency: 'CNY',
      exchange: it.CATEGORYDESC ?? '公募基金',
      source: 'eastmoney',
    });
  }
  return out;
}

// ─── 股票搜索（A 股 / 港股 / 美股一网打尽） ───
//
// 端点：https://searchapi.eastmoney.com/api/suggest/get?input=<q>&type=14&count=15
// 返回示例：
//   {
//     "QuotationCodeTable": {
//       "Data": [
//         {"Code":"600519","Name":"贵州茅台","MktNum":"1",
//          "SecurityType":"3","SecurityTypeName":"A股"},
//         ...
//       ]
//     }
//   }
//
// MktNum:
//   0   → 深交所 → symbol 后缀 .SZ
//   1   → 上交所 → symbol 后缀 .SS
//   105/106/107 → 美股 → 无后缀
//   116/128/155 → 港股 → 后缀 .HK
//
// 故意把 eastmoney 的代码改写成 Yahoo 兼容格式（.SS / .SZ / .HK），这样后续
// fetchYahooQuote 拿这个 symbol 能直接查到报价 —— 不用为 eastmoney 单独写报价路。

const STOCK_SEARCH_ENDPOINT =
  'https://searchapi.eastmoney.com/api/suggest/get';

interface EmStockSearchResponse {
  QuotationCodeTable?: {
    Data?: Array<{
      Code?: string;
      Name?: string;
      MktNum?: string;
      SecurityType?: string;
      SecurityTypeName?: string;
      Classify?: string; // AStock / HK / UsStock / NEEQ / Index / Fund / ...
    }>;
  };
}

/// mktNum → (Yahoo 后缀, 交易所可读名)
function mapMarket(
  mktNum: string,
): { suffix: string; exchange: string } | null {
  switch (mktNum) {
    case '0':
      return { suffix: '.SZ', exchange: 'Shenzhen' };
    case '1':
      return { suffix: '.SS', exchange: 'Shanghai' };
    case '105':
    case '106':
    case '107':
      return { suffix: '', exchange: 'US' };
    case '116':
    case '128':
    case '155':
      return { suffix: '.HK', exchange: 'HKSE' };
    default:
      return null; // 忽略指数 / 期货 / 外汇等
  }
}

/// 用 Classify 字段做主过滤（比 SecurityTypeName 稳）：
///   AStock / HK / UsStock → stock
///   NEEQ（三板）/ Index / Bond / Future / Forex → 过滤
///   Fund → 走单独的基金搜索，这里不处理
/// SecurityTypeName 兜底：eastmoney 偶尔 Classify 缺失；判一把 ETF 关键字。
function mapClassify(
  classify?: string,
  securityTypeName?: string,
): AssetCategory | null {
  if (classify != null) {
    switch (classify) {
      case 'AStock':
      case 'HK':
      case 'UsStock':
      case 'UKStock':
        return 'stock';
      case 'Fund':
        return 'fund'; // 允许混搜时 fund 也返（虽然 fund 走另一条）
    }
    // 其他 Classify（NEEQ / Index / Bond / Future / Forex）直接过滤
    return null;
  }
  // Classify 缺失：回退用 SecurityTypeName
  const name = securityTypeName ?? '';
  if (name.includes('ETF')) return 'etf';
  if (
    name === '沪A' ||
    name === '深A' ||
    name === '沪B' ||
    name === '深B' ||
    name === '港股' ||
    name === '美股' ||
    name === '股票'
  ) {
    return 'stock';
  }
  return null;
}

/// 把 eastmoney 的 Code 改写成 Yahoo 兼容格式。
/// HK 特殊处理：eastmoney 返 5 位（"00700"），Yahoo 要 4 位（"0700.HK"）。
function toYahooSymbol(code: string, suffix: string): string {
  if (suffix === '') return code; // 美股保持原样
  if (suffix === '.HK') {
    // 去前导零然后补到 4 位
    const stripped = code.replace(/^0+/, '');
    const padded = stripped.padStart(4, '0');
    return `${padded}.HK`;
  }
  return `${code}${suffix}`;
}

export async function eastmoneyStockSearch(
  query: string,
): Promise<SearchResult[]> {
  // 1 小时桶：股票代码 + 中文名几乎不变
  const url =
    `${STOCK_SEARCH_ENDPOINT}?input=${encodeURIComponent(query)}` +
    `&type=14&count=15&_=${bucketTs(3600)}`;
  const res = await fetch(url, {
    cf: cfCacheOpts(3600),
    headers: {
      'user-agent': UA,
      'referer': 'https://quote.eastmoney.com/',
    },
  });
  if (!res.ok) {
    throw new Error(`eastmoney_stock_search_http_${res.status}`);
  }
  const text = await res.text();
  let data: EmStockSearchResponse;
  try {
    data = JSON.parse(text) as EmStockSearchResponse;
  } catch {
    data = stripJsonp(text, 'stock_search') as EmStockSearchResponse;
  }
  const items = data.QuotationCodeTable?.Data ?? [];
  const out: SearchResult[] = [];
  for (const it of items) {
    if (!it.Code || !it.Name || !it.MktNum) continue;
    const m = mapMarket(it.MktNum);
    if (m == null) continue; // 未知市场（指数 / 期货 / 三板...）过滤
    const cat = mapClassify(it.Classify, it.SecurityTypeName);
    if (cat == null) continue;
    out.push({
      symbol: toYahooSymbol(it.Code, m.suffix),
      displayName: it.Name,
      category: cat,
      currency: m.suffix === '.SZ' || m.suffix === '.SS'
          ? 'CNY'
          : m.suffix === '.HK'
              ? 'HKD'
              : 'USD',
      exchange: m.exchange,
      source: 'eastmoney',
    });
  }
  return out;
}

// ─── 基金历史净值 ───
//
// 端点：https://api.fund.eastmoney.com/f10/lsjz?fundCode=X&pageIndex=1&pageSize=N
// 或：  https://fundf10.eastmoney.com/F10DataApi.aspx?type=lsjz&code=X&per=N
//
// 第一个端点要 Referer + 返回 JSONP-like；第二个返回 HTML。用第一个。
// 响应示例：
//   { Data: { LSJZList: [
//       { FSRQ:'2024-01-26', DWJZ:'0.9240', JZZZL:'-0.02', ... },
//       ...
//   ] } }

interface EmFundHistoryResponse {
  Data?: {
    LSJZList?: Array<{
      FSRQ?: string; // 净值日期 yyyy-MM-dd
      DWJZ?: string; // 单位净值
    }>;
  };
}

function historyRangeToDays(range: string): number {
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

export async function fetchEastmoneyFundHistory(
  code: string,
  range: string,
): Promise<HistoryPoint[]> {
  if (!/^\d{6}$/.test(code)) {
    throw new Error(`eastmoney_history_invalid_code:${code}`);
  }
  // 多取 30% 余量覆盖非交易日
  const pageSize = Math.ceil(historyRangeToDays(range) * 1.3);
  // 24 小时桶 + 24h cache：基金历史净值是 T+1 日切，每天最多 1 次新数据。
  // 这条最关键 —— 之前 0% 命中 + 22.65s 平均耗时,缓存后 99% 命中,源站调用降为 1 / 天。
  const url =
    `https://api.fund.eastmoney.com/f10/lsjz?fundCode=${code}` +
    `&pageIndex=1&pageSize=${pageSize}&_=${bucketTs(86400)}`;
  const res = await fetch(url, {
    cf: cfCacheOpts(86400),
    headers: {
      'user-agent': UA,
      'referer': 'https://fundf10.eastmoney.com/',
    },
  });
  if (!res.ok) {
    throw new Error(`eastmoney_history_http_${res.status}`);
  }
  const text = await res.text();
  let data: EmFundHistoryResponse;
  try {
    data = JSON.parse(text) as EmFundHistoryResponse;
  } catch {
    data = stripJsonp(text, 'history') as EmFundHistoryResponse;
  }
  const items = data.Data?.LSJZList ?? [];
  const out: HistoryPoint[] = [];
  for (const it of items) {
    if (!it.FSRQ || !it.DWJZ) continue;
    const ts = Math.floor(new Date(it.FSRQ).getTime() / 1000);
    const close = Number(it.DWJZ);
    if (!Number.isFinite(ts) || !Number.isFinite(close)) continue;
    out.push({ ts, close });
  }
  // eastmoney 返最新在前；为和 Yahoo/CoinGecko 一致翻成"老→新"
  out.sort((a, b) => a.ts - b.ts);
  return out;
}
