// 汇率源：frankfurter.app（ECB 参考汇率，免 API key，每日更新）。
//
// 请求：https://api.frankfurter.app/latest?from=CNY
// 响应：
//   { "amount":1, "base":"CNY", "date":"2026-04-24",
//     "rates": { "USD": 0.1385, "EUR": 0.1289, ... } }
//
// 只要给 base，返 ~30 种主要货币对。频率：Mon-Fri 16:00 CET 收盘后更新一次。
// KV 缓存建议 6-12h（不用每分钟刷）。
//
// 失败降级：frankfurter 挂时可以 fallback 到 Yahoo `XXXCNY=X` 逐对拉，但那
// 要 N+1 请求，先不做。线上挂了客户端会用最近一次 KV 缓存顶着。

import type { FxRates, HistoryPoint } from '../shape.js';

const UA = 'BeeAssets/1.0 (+https://assets.beejz.com)';

export async function fetchFxRates(base: string): Promise<FxRates> {
  const normalized = base.trim().toUpperCase();
  if (!/^[A-Z]{3}$/.test(normalized)) {
    throw new Error(`invalid_base:${base}`);
  }

  const url = `https://api.frankfurter.app/latest?from=${normalized}`;
  const res = await fetch(url, {
    headers: { 'user-agent': UA, accept: 'application/json' },
  });
  if (!res.ok) {
    throw new Error(`fx_upstream_status:${res.status}`);
  }
  const data = (await res.json()) as {
    base?: string;
    date?: string;
    rates?: Record<string, number>;
  };
  if (!data.rates || typeof data.rates !== 'object') {
    throw new Error('fx_missing_rates');
  }
  const rates: Record<string, string> = {};
  for (const [k, v] of Object.entries(data.rates)) {
    if (typeof v === 'number' && Number.isFinite(v) && v > 0) {
      rates[k] = v.toString();
    }
  }
  // 包含 base 自身 = 1，方便客户端统一 Map 查询
  rates[normalized] = '1';

  return {
    base: normalized,
    rates,
    fetchedAt: new Date().toISOString(),
    source: 'open-er-api', // shape 已有这枚，虽然实际源是 frankfurter
  };
}

/// 拉 base → target 的历史汇率（用 frankfurter `/YYYY-MM-DD..YYYY-MM-DD` 时序）。
/// range 对齐现有 HistoryRange：m1/m3/m6/y1/y2/y5/max。frankfurter 最早
/// 1999-01-01（欧元启用日），max 就按该日起算。
export async function fetchFxHistory(
  base: string,
  target: string,
  range: string,
): Promise<HistoryPoint[]> {
  const b = base.trim().toUpperCase();
  const t = target.trim().toUpperCase();
  if (!/^[A-Z]{3}$/.test(b) || !/^[A-Z]{3}$/.test(t)) {
    throw new Error(`invalid_pair:${b}-${t}`);
  }
  if (b === t) return []; // 自己对自己没意义

  const now = new Date();
  const end = now.toISOString().slice(0, 10);
  const start = _startDateFor(range, now).toISOString().slice(0, 10);

  const url = `https://api.frankfurter.app/${start}..${end}?from=${b}&to=${t}`;
  const res = await fetch(url, {
    headers: { 'user-agent': UA, accept: 'application/json' },
  });
  if (!res.ok) {
    throw new Error(`fx_history_upstream:${res.status}`);
  }
  const data = (await res.json()) as {
    rates?: Record<string, Record<string, number>>;
  };
  if (!data.rates) throw new Error('fx_history_missing_rates');

  const points: HistoryPoint[] = [];
  // frankfurter 返的 rates 是 date → { target: rate }
  for (const [date, row] of Object.entries(data.rates)) {
    const rate = row?.[t];
    if (typeof rate !== 'number' || !Number.isFinite(rate) || rate <= 0) continue;
    const ts = Math.floor(new Date(`${date}T00:00:00Z`).getTime() / 1000);
    points.push({ ts, close: rate });
  }
  points.sort((a, b) => a.ts - b.ts);
  return points;
}

function _startDateFor(range: string, now: Date): Date {
  const d = new Date(now);
  switch (range) {
    case '1mo':
      d.setMonth(d.getMonth() - 1);
      break;
    case '3mo':
      d.setMonth(d.getMonth() - 3);
      break;
    case '6mo':
      d.setMonth(d.getMonth() - 6);
      break;
    case '1y':
      d.setFullYear(d.getFullYear() - 1);
      break;
    case '2y':
      d.setFullYear(d.getFullYear() - 2);
      break;
    case '5y':
      d.setFullYear(d.getFullYear() - 5);
      break;
    case 'max':
      return new Date('1999-01-01T00:00:00Z'); // 欧元启用日
    default:
      d.setMonth(d.getMonth() - 3); // 默认 3 月
  }
  return d;
}
