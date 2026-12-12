# USDA FoodData Central proxy

A Cloudflare Worker that forwards food search and detail requests to USDA
FoodData Central while keeping the USDA API key on the server. The app talks
to this Worker; the Worker holds the key as a secret and adds it to the
upstream URL itself.

**The USDA API key must never be committed to this repository and must never
be shipped inside the app.** It exists in exactly one place: the Cloudflare
secret `USDA_API_KEY` on this Worker. If it ever appears in git history or in
an APK, treat it as leaked, revoke it at USDA, and issue a new one.

Files:

- `worker.js` — the Worker (module format, `export default { async fetch(request, env) }`).
- `worker.test.mjs` — `node:test` coverage of the route/parameter allowlist,
  rate limiting, and the upstream failure paths. No real network is used.
- `package.json` — marks the directory as ESM so `worker.js` and the test can
  be imported by Node and bundled by Wrangler.
- `wrangler.toml` — Worker name, entrypoint, `compatibility_date`, and the
  per-IP rate-limit binding. The API key is deliberately absent from this
  file; it belongs in a secret.

Endpoints the Worker allows (everything else is rejected):

- `GET /search?query=<text>&pageSize=<1-50>&pageNumber=<n>&dataType=<allowlisted>`
  forwards to `https://api.nal.usda.gov/fdc/v1/foods/search`.
- `GET /food/<fdcId>` forwards to `https://api.nal.usda.gov/fdc/v1/food/<fdcId>`.
- `GET /` answers `{"ok":true}` as a deploy health check.

Errors are always JSON (`{"error":{"message":"..."}}`) with a clear HTTP
status. Error responses never contain a stack trace and never echo the key
or the upstream body.

## Owner setup (one time)

You need a free USDA API key and a free Cloudflare account. The assistant
does not deploy this Worker and never sees the key; these steps are yours.

1. Get a free USDA FoodData Central API key: open
   <https://fdc.nal.usda.gov/api-key-signup.html>, submit the signup form,
   and USDA emails the key to you. Keep that email private.
2. Install Wrangler if needed and log in:

   ```bash
   npm install -g wrangler
   cd tools/usda-proxy
   npx wrangler login
   ```

3. Put the key into the Worker as a secret (paste it when prompted; do not
   paste it into any file, commit, or chat):

   ```bash
   npx wrangler secret put USDA_API_KEY
   ```

4. Deploy:

   ```bash
   npx wrangler deploy
   ```

   Wrangler prints the Worker URL, shaped like
   `https://nutrifix-usda-proxy.<your-account>.workers.dev`.
5. Verify the deploy from a terminal:

   ```bash
   curl https://nutrifix-usda-proxy.<your-account>.workers.dev/
   curl "https://nutrifix-usda-proxy.<your-account>.workers.dev/search?query=rice&pageSize=2"
   ```

   The first must return `{"ok":true}`; the second must return USDA JSON
   with a `foods` array. If the second returns a 500 saying `USDA_API_KEY`
   is not set, repeat step 3 and redeploy.
6. Point the app at the deployed Worker. The app reads a single named
   constant, `kUsdaProxyBaseUrl` in `lib/core/content/food_config.dart`,
   which is defined from the `USDA_PROXY_BASE_URL` environment value.
   Supply it at build time with dart-define (no trailing slash):

   ```bash
   flutter build apk --release --dart-define=USDA_PROXY_BASE_URL=https://nutrifix-usda-proxy.<your-account>.workers.dev
   ```

   Until a URL is supplied this way, the constant is empty and the app
   disables the USDA source gracefully: Open Food Facts search keeps
   working and no USDA request is attempted.

## Local tests

```bash
cd tools/usda-proxy
npm test
```

This runs `node --test worker.test.mjs` with a fake upstream fetch; it makes
no real network calls and needs no key.
