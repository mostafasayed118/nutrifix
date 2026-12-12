# River AI proxy

A Cloudflare Worker that forwards chat-completion requests to River while keeping
the River API key on the server. The app talks to the Worker; the Worker holds the
key as a secret and adds the `Authorization` header itself.

The Worker authenticates every call with the **Firebase ID token of the signed-in
user**. There is no shared client token: a token baked into an APK can be
extracted, and it carries no identity. Each request is verified against Google's
`securetoken` JWKS and rate-limited per user and per IP.

Files:

- `worker.js` — the Worker (module format, `export default { async fetch(request, env) }`).
- `worker.test.mjs` — `node:test` coverage of auth, rate limits, the payload
  allowlist, and the upstream failure paths.
- `package.json` — marks the directory as ESM so `worker.js` and the test can be
  imported by Node and bundled by Wrangler.
- `wrangler.toml` — Worker name, entrypoint, `compatibility_date`, the non-secret
  vars (`RIVER_BASE_URL`, `FIREBASE_PROJECT_ID`, `ALLOWED_MODELS`), and the two
  rate-limit bindings.

## Deploy

```bash
cd tools/river-proxy
npx wrangler login
npx wrangler secret put RIVER_API_KEY
npx wrangler deploy
```

`wrangler secret put` prompts for the value; the key is stored encrypted and is
never written to `wrangler.toml` or to the repository.

Project id and model allowlist are plain vars in `wrangler.toml`:

```toml
[vars]
RIVER_BASE_URL = "https://api.river.ai/v1/chat/completions"
FIREBASE_PROJECT_ID = "nutrifix-8650f"
ALLOWED_MODELS = "deepseek-ai/DeepSeek-V4.1-Flash,..."
```

The deploy output prints the worker host, for example
`https://nutrifix-river-proxy.<your-subdomain>.workers.dev`.

## Point the app at the proxy

Build-time configuration is the base URL only:

```bash
flutter run \
  --dart-define=RIVER_API_BASE_URL=https://nutrifix-river-proxy.<your-subdomain>.workers.dev/v1/chat/completions
```

or in `dart_defines.json`:

```json
{
  "RIVER_API_BASE_URL": "https://nutrifix-river-proxy.<your-subdomain>.workers.dev/v1/chat/completions"
}
```

The app sends the signed-in user's Firebase ID token as
`Authorization: Bearer <id token>`; the service refreshes it through the Firebase
SDK. AI calls therefore require a signed-in user, and an unsigned or signed-out
build gets `401`. No River key and no proxy token ever reach the device.

## Behaviour

Request pipeline, in order:

1. `OPTIONS` returns `204` with CORS headers; anything that is not `POST`
   returns `405`.
2. A missing `FIREBASE_PROJECT_ID` returns `500` (fail closed) and names the
   variable.
3. Per-IP limit: `river:ip:<CF-Connecting-IP or unknown>`, 60 requests / 60 s.
4. `Authorization: Bearer <Firebase ID token>` is verified: RS256 signature over
   the `header.payload` with the `kid` from Google's securetoken JWKS, `alg` must
   be `RS256`, `iss` must be
   `https://securetoken.google.com/<FIREBASE_PROJECT_ID>`, `aud` must equal the
   project id, `sub` must be a non-empty string of at most 128 chars, `exp` must
   be in the future and `iat` must not be more than 60 s in the future (60 s
   clock skew). Any failure returns `401`. The JWKS is cached in module scope for
   an hour and refetched once when a `kid` is unknown (key rotation).
5. Per-user limit: `river:user:<sub>`, 20 requests / 60 s.
6. A missing `RIVER_API_KEY` returns `500`, naming
   `wrangler secret put RIVER_API_KEY`.
7. The body is read with a 1 MB cap (declared `Content-Length` and streamed
   bytes) and must be a JSON object; otherwise `413` / `400`.
8. The payload is validated against the allowlist below, then **rebuilt** and
   serialised fresh — the caller's bytes are never forwarded.
9. The rebuilt body goes to `RIVER_BASE_URL` (HTTPS only, default
   `https://api.river.ai/v1/chat/completions`) with the server key, a 120 s
   timeout, and the upstream status and body are returned unchanged
   (`504` on timeout, `502` on transport failure).

A rate-limit rejection returns `429` with `Retry-After: 60`. When a limiter
binding is absent (local dev) that check is skipped; both bindings are configured
in `wrangler.toml`. A limiter that throws is treated as a rejection, so a broken
binding cannot silently remove the quota.

### Payload allowlist

Only these top-level keys are accepted: `model`, `messages`, `max_tokens`,
`reasoning_effort`.

- `model` must appear in `ALLOWED_MODELS` (comma-separated).
- `messages`: 1–8 entries, each an object with exactly `role` and `content`, and
  `role` must be `user`.
- `content` is either a string of 1–100,000 UTF-16 chars, or an array of 1–3
  parts:
  - `{"type":"text","text":"..."}` — exactly those keys, text 1–100,000 chars;
  - `{"type":"image_url","image_url":{"url":"data:image/..."}}` — the inner
    object contains exactly `url`; the URL must be a base64
    `data:image/(png|jpeg|webp)` URL of at most 800,000 chars.
- `max_tokens` is optional, an integer 1–16,384, default `4096`.
- `reasoning_effort` is optional, one of `low`, `medium`, `high`.

Anything else (extra fields, other roles, remote image URLs, other part types)
returns `400`.

## Local development

```bash
cd tools/river-proxy
printf 'RIVER_API_KEY=rv_...\n' > .dev.vars
npx wrangler dev
```

`.dev.vars` holds secrets locally — keep it out of version control.
`FIREBASE_PROJECT_ID` and `ALLOWED_MODELS` come from `[vars]` in `wrangler.toml`.
Requests still need a real Firebase ID token, so test through the app.

## Tests

```bash
node --test tools/river-proxy/worker.test.mjs
```

The suite generates its own RSA keypair and JWKS with `node:crypto`, so it needs
no network and no real token. It covers the method and CORS guards, the
fail-closed config checks, the full JWT failure matrix (`missing`, malformed,
expired, wrong audience, wrong issuer, `alg: none`, forged signature), the JWKS
refetch-on-rotation path, per-IP and per-UID limiter keys, the `429` shape, every
payload rule, body rebuilt-vs-forwarded, and the upstream failure paths.

## App Check verification (prepared, off by default)

Verified Firebase ID tokens give per-user identity and per-user quotas, but a
determined attacker can still create accounts. The Worker can also verify
**Firebase App Check** tokens: `verifyAppCheckToken` checks the
`X-Firebase-AppCheck` header as an RS256 JWT against Google's App Check JWKS
(`https://firebaseappcheck.googleapis.com/v1/jwks`), with the project number
as issuer/audience.

Enforcement is gated by the `REQUIRE_APP_CHECK` Worker variable and defaults
to off. Flip it to `"true"` in `wrangler.toml` (and redeploy) only after the
app reliably sends App Check tokens on every request; while it is off,
requests without the header keep working exactly as before. When it is on, a
missing or invalid token gets a clean JSON `403`, and a missing
`FIREBASE_PROJECT_NUMBER` fails closed with `500`.

Registering the app providers in the Firebase console (Play Integrity for
release builds, the debug provider for development) and turning on App Check
enforcement for Firestore/Authentication remain operator steps. See
`docs/nutrifix-firestore-rules-appcheck-runbook-2026-12-12.md`.
