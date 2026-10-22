const DEFAULT_BASE_URL = 'https://api.river.ai/v1/chat/completions';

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
    const body = await request.text();

    const upstream = await fetch(baseUrl, {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${apiKey}`,
        'Content-Type': 'application/json',
      },
      body,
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
