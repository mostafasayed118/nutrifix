# River AI proxy

A Cloudflare Worker that forwards chat-completion requests to River while keeping
the River API key on the server. The app talks to the Worker; the Worker holds the
key as a secret and adds the `Authorization` header itself.

Files:

- `worker.js` — the Worker (module format, `export default { async fetch(request, env) }`).
- `wrangler.toml` — Worker name, entrypoint, `compatibility_date`, and the non-secret
  `RIVER_BASE_URL` upstream override.

## Deploy

```bash
cd tools/river-proxy
npx wrangler login
npx wrangler secret put RIVER_API_KEY
npx wrangler deploy
```

`wrangler secret put` prompts for the value; the key is stored as an encrypted
Worker secret and is never written to `wrangler.toml` or to the repository.

The deploy output prints the worker host, for example
`https://nutrifix-river-proxy.<your-subdomain>.workers.dev`.

## Point the app at the proxy

```bash
flutter run --dart-define=RIVER_API_BASE_URL=https://nutrifix-river-proxy.<your-subdomain>.workers.dev/v1/chat/completions
```

or in `dart_defines.json`:

```json
{"RIVER_API_BASE_URL": "https://nutrifix-river-proxy.<your-subdomain>.workers.dev/v1/chat/completions"}
```

With `RIVER_API_BASE_URL` set and `RIVER_API_KEY` absent, the app sends requests
without an `Authorization` header and the Worker adds it. The key never reaches
the device, so it cannot be extracted from the APK.

Set both only if you want the key on the device — when both are present the app
sends its own `Authorization` header to the Worker, which then overwrites it with
the server-side key.

## Behaviour

- Only `POST` is accepted; anything else returns `405`.
- A missing `RIVER_API_KEY` secret returns `500` with a message naming
  `wrangler secret put RIVER_API_KEY`.
- The request body is forwarded verbatim and the upstream status, status text and
  body are returned unchanged.
- The upstream URL is `env.RIVER_BASE_URL`, defaulting to
  `https://api.river.ai/v1/chat/completions`.

## Local development

```bash
cd tools/river-proxy
echo "RIVER_API_KEY=rv_..." > .dev.vars
npx wrangler dev
```

`.dev.vars` holds secrets locally — keep it out of version control.

## Production hardening

The Worker is unauthenticated: anyone who knows its URL can spend your River
credits. Before going live, add one of:

- a shared-secret check against a header the app sends, or
- Cloudflare Access / rate limiting on the route.
