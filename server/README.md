# Punch server (`server/`)

Dart (`shelf`) proxy that hides Kick's APIs behind normalized v1 endpoints.
Reverse-engineered endpoint shapes were captured against the live site on
**2026-08-05** — Kick changes these, so re-verify before relying on them.

## Run

```sh
dart pub get
dart run bin/server.dart          # listens on 0.0.0.0:8081
```

Env vars: `PORT`, `HOST`, `CURL_PATH`, `LIVESTREAM_CACHE_TTL_SECONDS`,
`CHANNEL_CACHE_TTL_SECONDS`, `CATEGORY_CACHE_TTL_SECONDS`.

## Endpoints

| Route | Upstream | Notes |
|---|---|---|
| `GET /healthz` | — | liveness |
| `GET /v1/categories` | `kick.com/api/v1/categories/top` | top categories w/ viewers + banner. `?scope=flat` → `kick.com/api/v1/categories` (top-level 6) |
| `GET /v1/livestreams?limit=N` | `web.kick.com/api/v1/livestreams?limit=N&sort=featured` | home grid. `featured` is the only sort reachable unauthenticated; cursor pagination is ignored upstream |
| `GET /v1/channels/:slug` | `kick.com/api/v2/channels/:slug` | channel + `playback_url` (HLS) + `livestream` |

All responses are CORS-enabled for the Flutter web app.

## RE findings (unauthenticated, browser-UA curl)

- **HLS linchpin:** `GET https://kick.com/api/v2/channels/:slug` → `playback_url`
  (signed AWS IVS master manifest). Verified: master + variants load as
  `application/vnd.apple.mpegurl`. Offline channels return a stale/404 URL, so
  check the `livestream` object before playing.
- **Headers that matter:** `Accept: application/json`, `x-app-platform: web`,
  `Referer: https://kick.com`, browser `User-Agent`. `web.kick.com` is the app
  API host (`NEXT_PUBLIC_APP_WEB_URL`); most feed calls there are session-gated.
- **Feed:** `web.kick.com/api/v1/livestreams?sort=featured&limit=N` →
  `{data: {livestreams: [...], pagination}}`. `sort=viewers_high_to_low` /
  `recommended` return 400 without a session.
- **Categories:** `kick.com/api/v1/categories/top` (ignores `limit`, ~13 rows),
  `kick.com/api/v1/categories` (6 top-level), `kick.com/api/v1/subcategories`.
- **Other live data:** Typesense at `search.kick.com/collections/channel/documents/search?q=*&filter_by=is_live:=true`
  with header `X-TYPESENSE-API-KEY` (key is public in the site's JS) — returns
  live slugs only (no title/viewers/category).
- **Dead:** `kick.com/api/v1/livestreams`, `api/v1/recommendations/*` (404/403
  via curl).
- **Chat (future):** `api/v1/chat/{id}/history` and `wss://websockets.kick.com/viewer/v1/connect`
  (client token `e1393935a959b4020a4491574f64901…` visible in the site's JS).

## Architecture

```
lib/
├─ punch_server.dart          # createHandler: router + CORS + logging pipeline
└─ src/
   ├─ config.dart             # env config
   ├─ cache.dart              # TtlCache (in-memory, swappable for Redis)
   ├─ backoff.dart            # 429 → exponential backoff + jitter
   ├─ upstream/
   │  ├─ fetch.dart           # CurlFetcher (CF-evasion; swappable Fetcher)
   │  ├─ kick_re.dart         # RE endpoint client → DTOs
   │  └─ kick_official.dart   # stub for api.kick.com/public/v1 (needs creds)
   └─ handlers/               # one file per resource
```

- **Scaling:** one Dart process handles thousands of concurrent connections.
  The 15s TTL cache (single-flight) means thousands of users = a handful of
  upstream calls. `Fetcher` + `CacheStore` are interfaces so a headless-browser
  scraper or Redis can be swapped in later.

## Tests

```sh
dart test        # cache, backoff, handler integration (fake fetcher)
```

The official `api.kick.com/public/v1` bridge is stubbed (`kick_official.dart`);
it needs a Kick Developer App (`client_id`/`client_secret`) and unlocks only
send-chat/moderation/follows — out of v1 scope.
