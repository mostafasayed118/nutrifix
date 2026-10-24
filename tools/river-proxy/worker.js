const DEFAULT_BASE_URL = 'https://api.river.ai/v1/chat/completions';
const MAX_BODY_BYTES = 1_000_000;
const MAX_TOKENS_LIMIT = 32768;
const UPSTREAM_TIMEOUT_MS = 120_000;
const encoder = new TextEncoder();

function jsonResponse(body, status) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'Content-Type': 'application/json' },
  });
}

function bearerToken(request) {
  const header = request.headers.get('Authorization') || '';
  const match = header.match(/^Bearer\s+(.+)$/i);
  return match ? match[1].trim() : '';
}

function secureEqual(a, b) {
  if (a.length !== b.length) {
    return false;
  }
  let diff = 0;
  for (let i = 0; i < a.length; i += 1) {
    diff |= a.charCodeAt(i) ^ b.charCodeAt(i);
  }
  return diff === 0;
}

export default {
  async fetch(request, env) {
    if (request.method !== 'POST') {
      return jsonResponse({ error: { message: 'Only POST is allowed.' } }, 405);
    }

    const proxyToken = env.PROXY_TOKEN;
    if (!proxyToken) {
      return jsonResponse(
        {
          error: {
            message:
              'PROXY_TOKEN is not set. Add it with: wrangler secret put PROXY_TOKEN',
          },
        },
        500,
      );
    }

    if (!secureEqual(bearerToken(request), proxyToken)) {
      return jsonResponse({ error: { message: 'Unauthorized.' } }, 401);
    }

    const apiKey = env.RIVER_API_KEY;
    if (!apiKey) {
      return jsonResponse(
        {
          error: {
            message:
              'RIVER_API_KEY is not set. Add it with: wrangler secret put RIVER_API_KEY',
          },
        },
        500,
      );
    }

    const baseUrl = env.RIVER_BASE_URL || DEFAULT_BASE_URL;
    let parsedBaseUrl;
    try {
      parsedBaseUrl = new URL(baseUrl);
    } catch {
      return jsonResponse(
        { error: { message: 'RIVER_BASE_URL is not a valid URL.' } },
        500,
      );
    }
    if (parsedBaseUrl.protocol !== 'https:') {
      return jsonResponse(
        { error: { message: 'RIVER_BASE_URL must use the https protocol.' } },
        500,
      );
    }

    const declaredLength = request.headers.get('Content-Length');
    if (declaredLength !== null && Number(declaredLength) > MAX_BODY_BYTES) {
      return jsonResponse({ error: { message: 'Request body is too large.' } }, 413);
    }

    const body = await request.text();
    if (encoder.encode(body).byteLength > MAX_BODY_BYTES) {
      return jsonResponse({ error: { message: 'Request body is too large.' } }, 413);
    }

    let parsed;
    try {
      parsed = JSON.parse(body);
    } catch {
      return jsonResponse(
        { error: { message: 'Request body must be valid JSON.' } },
        400,
      );
    }
    if (parsed === null || typeof parsed !== 'object' || Array.isArray(parsed)) {
      return jsonResponse(
        { error: { message: 'Request body must be a JSON object.' } },
        400,
      );
    }
    if (Object.prototype.hasOwnProperty.call(parsed, 'max_tokens')) {
      const maxTokens = parsed.max_tokens;
      if (
        !Number.isInteger(maxTokens) ||
        maxTokens < 1 ||
        maxTokens > MAX_TOKENS_LIMIT
      ) {
        return jsonResponse(
          {
            error: {
              message: `max_tokens must be an integer between 1 and ${MAX_TOKENS_LIMIT}.`,
            },
          },
          400,
        );
      }
    }

    // This Worker is stateless and runs on many isolates, so an in-memory
    // rate limiter would be both trivially bypassed and per-isolate. Abuse
    // protection (rate limiting, bot detection, App Check/attestation) must
    // be configured at the Cloudflare edge for this route: WAF rate-limiting
    // rules and a Turnstile or managed-challenge check in front of the proxy.
    const upstream = await fetch(baseUrl, {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${apiKey}`,
        'Content-Type': 'application/json',
      },
      body,
      signal: AbortSignal.timeout(UPSTREAM_TIMEOUT_MS),
    });

    return new Response(upstream.body, {
      status: upstream.status,
      statusText: upstream.statusText,
      headers: {
        'Content-Type':
          upstream.headers.get('Content-Type') || 'application/json',
      },
    });
  },
};
