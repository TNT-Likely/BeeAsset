// Cloudflare Worker 入口。
// 根据 URL 分发到 /health | /quote 处理器。

import type { Env } from './cache.js';
import {
  handleFx,
  handleFxHistory,
  handleHealth,
  handleHistory,
  handleQuote,
  handleSearch,
} from './router.js';
import { errorResponse } from './shape.js';

export default {
  async fetch(request: Request, env: Env): Promise<Response> {
    if (request.method === 'OPTIONS') {
      return new Response(null, {
        status: 204,
        headers: {
          'access-control-allow-origin': '*',
          'access-control-allow-methods': 'GET,OPTIONS',
          'access-control-allow-headers': 'content-type',
          'access-control-max-age': '86400',
        },
      });
    }

    if (request.method !== 'GET') {
      return errorResponse('method_not_allowed', 405);
    }

    const { pathname } = new URL(request.url);

    switch (pathname) {
      case '/health':
        return handleHealth();
      case '/quote':
        return handleQuote(request, env);
      case '/search':
        return handleSearch(request);
      case '/history':
        return handleHistory(request);
      case '/fx':
        return handleFx(request, env);
      case '/fx-history':
        return handleFxHistory(request, env);
      default:
        return errorResponse('not_found', 404);
    }
  },
} satisfies ExportedHandler<Env>;
