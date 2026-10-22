# River AI proxy

A Cloudflare Worker that forwards chat-completion requests to River while keeping
the River API key on the server. The app talks to the Worker; the Worker holds the
key as a secret and adds the `Authorization` header itself.

The Worker also requires a **client token** (`PROXY_TOKEN`). Without it the route
would be open to anyone who learns its URL.

Files:

- `worker.js` — the Worker (module format, `export default { async fetch(request, env) }`).
- `worker.test.mjs` — `node:test` coverage of the auth/config guard rails.
- `package.json` — marks the directory as ESM so `worker.js` and the test can be
  imported by Node and bundled by Wrangler.
- `wrangler.toml` — Worker name, entrypoint, `compatibility_date`, and the non-secret
  `RIVER_BASE_URL` upstream override.

## Deploy

```bash
cd tools/river-proxy
npx wrangler login
npx wrangler secret put RIVER_API_KEY
npx wrangler secret put PROXY_TOKEN
npx wrangler deploy
```

`wrangler secret put` prompts for the value; both secrets are stored encrypted and
are never written to `wrangler.toml` or to the repository.

`PROXY_TOKEN` is a shared secret you invent (for example the output of
`openssl rand -hex 32`). Every client must send it as a bearer token, so treat it
as a credential: rotate it by running `wrangler secret put PROXY_TOKEN` again and
rebuilding the app with the new value.

The deploy output prints the worker host, for example
`https://nutrifix-river-proxy.<your-subdomain>.workers.dev`.

## Point the app at the proxy

```bash
flutter run \
  --dart-define=RIVER_API_BASE_URL=https://nutrifix-river-proxy.<your-subdomain>.workers.dev/v1/chat/completions \
  --dart-define=RIVER_PROXY_TOKEN=<the PROXY_TOKEN value>
```

or in `dart_defines.json`:

```json
{
  "RIVER_API_BASE_URL": "https://nutrifix-river-proxy.<your-subdomain>.workers.dev/v1/chat/completions",
  "RIVER_PROXY_TOKEN": "<the PROXY_TOKEN value>"
}
```

With `RIVER_API_BASE_URL` set and `RIVER_API_KEY` absent, the River key never
reaches the device, so it cannot be extracted from the APK. The app sends
`PROXY_TOKEN` instead; that token can be extracted from the binary, so it keeps
casual URL sharing out but is not a substitute for rate limiting or attestation.

Set `RIVER_API_KEY` only if you want the key on the device. When both a proxy
token and an API key are present the app sends the proxy token, and the Worker
always overwrites the header with the server-side key.

## Behaviour

- Only `POST` is accepted; anything else returns `405`.
- A missing `PROXY_TOKEN` secret returns `500` (fail closed) with a message
  naming `wrangler secret put PROXY_TOKEN`.
- A missing or wrong bearer token returns `401`.
- A missing `RIVER_API_KEY` secret returns `500` with a message naming
  `wrangler secret put RIVER_API_KEY`.
- The request body is forwarded verbatim and the upstream status, status text and
  body are returned unchanged.
- The upstream URL is `env.RIVER_BASE_URL`, defaulting to
  `https://api.river.ai/v1/chat/completions`.

## Local development

```bash
cd tools/river-proxy
printf 'RIVER_API_KEY=rv_...\nPROXY_TOKEN=local-dev-token\n' > .dev.vars
npx wrangler dev
```

`.dev.vars` holds secrets locally — keep it out of version control.

## Tests

```bash
node --test tools/river-proxy/worker.test.mjs
```

The suite covers the method guard, the fail-closed config checks, the token
check, the forwarded body/header, and the upstream URL override.

## Remaining hardening

The shared secret stops anonymous use of the URL. It does not stop a determined
attacker from extracting the token out of an APK, so before scaling spend add one
of:

- Cloudflare rate limiting on the route (per IP),
- Cloudflare Access in front of the Worker,
- a per-user attestation check (Firebase App Check / DeviceCheck) instead of a
  static token.
