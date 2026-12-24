# BeeAssets · Quote Gateway (Cloudflare Worker)

[中文](README.zh-CN.md)

The quote gateway used by the BeeAssets app. The app never talks to the market-data
sources directly; it calls this Worker, which aggregates public APIs — Yahoo Finance,
Binance, CoinGecko, Eastmoney and Frankfurter (ECB reference rates) — behind **one
consistent response shape**, with automatic fallback between sources.

- **No keys**: every source is public, so the Worker needs no secrets. Deploy it and it works.
- **No user data**: requests carry only a ticker symbol and an asset category, never a user identifier.
- **Self-hostable**: the free tier is plenty for personal use, and it deploys in about two minutes.

> The app connects to the official public instance at `https://gw.beejz.com` by default.
> If you rely on it long term, redistribute the app, or want to change the data sources,
> deploy your own — see "One-click deploy" or "Command line" below.

## One-click deploy (recommended, no terminal)

[![Deploy to Cloudflare](https://deploy.workers.cloudflare.com/button)](https://deploy.workers.cloudflare.com/?url=https://github.com/TNT-Likely/BeeAsset/tree/main/workers)

1. Click the button and sign in to Cloudflare (create a free account if you don't have one).
2. Confirm the repository and Worker names (the Worker defaults to `bee-gateway`), then click **Deploy**.
3. When it finishes you get an address: `https://bee-gateway.<your-subdomain>.workers.dev`.

Cloudflare copies the `workers/` subdirectory of this repository into your own GitHub
account. To change the data sources later, edit that copy and Cloudflare redeploys it
automatically from the dashboard.

> The deploy button only works for public repositories. If it is unavailable, use the
> command line instead.

## Command line (for development)

Requires Node 18+.

```bash
git clone https://github.com/TNT-Likely/BeeAsset.git
cd BeeAsset/workers
pnpm install            # or: npm install
npx wrangler login      # authorize once in the browser
npx wrangler deploy
```

The last step prints your address: `https://bee-gateway.<your-subdomain>.workers.dev`. Check it:

```bash
curl https://bee-gateway.<your-subdomain>.workers.dev/health
# {"ok":true,"name":"bee-gateway","ts":"..."}
```

## Point the app at your gateway

**App installed from a store or a GitHub Release**:

`Settings → Data → Quote gateway` → paste the address → tap **Test connection** →
**Save and use**. Quote requests from both the foreground and the background switch to
your gateway immediately, with no restart. **Use the official gateway** switches back
at any time.

**Building from source**: besides the settings screen you can also change the default
at compile time:

```bash
flutter run --dart-define=BEE_QUOTE_GATEWAY=https://bee-gateway.<your-subdomain>.workers.dev
```

**Local debugging**: `pnpm dev` starts a local Worker on `http://localhost:8787`. Debug
builds accept `http://` on localhost and the Android emulator host (`http://10.0.2.2:8787`);
release builds only accept `https://`.

## Going further

### Edge caching (optional)

By default every request goes to the upstream source. Bind a KV namespace and quotes are
cached for 5 minutes at the edge, exchange rates for 6 hours:

```bash
npx wrangler kv namespace create BEE_QUOTE_CACHE
# Put the printed id into wrangler.toml and uncomment the [[kv_namespaces]] block
npx wrangler deploy
```

### Custom domain (optional)

`*.workers.dev` can be unreliable on some networks. You can attach your own domain
(it has to be hosted on the same Cloudflare account): Cloudflare dashboard →
**Workers & Pages** → `bee-gateway` → **Settings → Domains & Routes → Add → Custom Domain**.
Then enter `https://your-domain` in the app's quote gateway settings.

Do **not** put the domain under `routes` in `wrangler.toml` — it would break other
people's deployments. The official instance's domain is attached in the dashboard too.

### Rate limiting (recommended)

A public gateway is easy to hammer with scripts. In your Cloudflare account, add a
**Rate limiting rule** for the gateway's domain under **Security → WAF**.

## API

Every endpoint is a `GET` and allows cross-origin requests (`access-control-allow-origin: *`).

| Path | Description |
|------|-------------|
| `GET /health` | Health check; also what the app's **Test connection** calls |
| `GET /quote?symbol=NVDA&category=stock` | Latest quote |
| `GET /search?q=AAPL&category=stock` | Search instruments (`category` is optional) |
| `GET /history?symbol=NVDA&category=stock&range=3mo` | Price history |
| `GET /fx?base=CNY` | Exchange-rate table (about 30 major currencies) |
| `GET /fx-history?base=USD&target=CNY&range=3mo` | Rate history |

- `category`: `stock` / `etf` / `fund` / `crypto` / `commodity` / `cash` / `other`
- `range`: `1mo` / `3mo` / `6mo` / `1y` / `2y` / `5y` / `max` (default `3mo`)

`/quote` response:

```json
{
  "symbol": "NVDA",
  "category": "stock",
  "price": "1364.31",
  "currency": "USD",
  "dayChangePercent": "5.81",
  "fetchedAt": "2026-04-23T10:30:00.000Z",
  "source": "yahoo"
}
```

Amounts are always **strings** (the app parses them with `Decimal` to avoid floating-point drift).

## Local development

```bash
cd workers/
pnpm install
pnpm dev               # http://localhost:8787
pnpm run typecheck     # tsc --noEmit
```

Try <http://localhost:8787/quote?symbol=NVDA&category=stock>.

## Adding a data source

Each source lives in `src/sources/<name>.ts`; `src/router.ts` picks an adapter by
`category` and shapes the response with the types in `src/shape.ts`. To add one:

1. Add an adapter under `src/sources/`.
2. Wire it up in `src/router.ts`.
3. Run `pnpm run typecheck` and open a pull request.

## Official instance (maintainer notes)

- **Worker name**: `bee-gateway`
- **Production domain**: `https://gw.beejz.com` — a Custom Domain attached in the Cloudflare
  dashboard. `routes` is intentionally absent from `wrangler.toml`, so deployments never
  override it and anyone can deploy their own copy.
- **Deploys**: Cloudflare's Git integration; pushes to `main` under `workers/**` deploy
  automatically (root directory `workers`).
- **Environment**: `ENV=production`, `QUOTE_CACHE_TTL=300`. No secrets.
