// Workers KV 封装 —— 行情边缘缓存。
// 客户端 Drift 层已有 24h TTL；Worker 层再加 5-15 分钟 KV 缓存以减少源站压力。

export interface Env {
  QUOTE_CACHE?: KVNamespace;
  QUOTE_CACHE_TTL?: string;
  FX_CACHE_TTL?: string;
  ENV?: string;
  POLYGON_API_KEY?: string;
  FINNHUB_KEY?: string;
}

const DEFAULT_TTL_SEC = 300; // 5 分钟

export async function getCached<T>(env: Env, key: string): Promise<T | null> {
  if (!env.QUOTE_CACHE) return null; // KV 未绑定则直接穿透
  const raw = await env.QUOTE_CACHE.get(key);
  if (!raw) return null;
  try {
    return JSON.parse(raw) as T;
  } catch {
    return null;
  }
}

export async function setCached(
  env: Env,
  key: string,
  value: unknown,
  ttlSec?: number,
): Promise<void> {
  if (!env.QUOTE_CACHE) return;
  const ttl = ttlSec ?? Number(env.QUOTE_CACHE_TTL ?? DEFAULT_TTL_SEC);
  await env.QUOTE_CACHE.put(key, JSON.stringify(value), {
    expirationTtl: Math.max(60, ttl), // Cloudflare KV 最小 60s
  });
}

export function cacheKey(prefix: string, ...parts: string[]): string {
  return [prefix, ...parts].join(':').toLowerCase();
}
