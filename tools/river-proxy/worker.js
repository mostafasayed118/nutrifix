const DEFAULT_BASE_URL = 'https://api.river.ai/v1/chat/completions';

export default {
  async fetch(request, env) {
    if (request.method !== 'POST') {
      return new Response(
        JSON.stringify({
          error: { message: 'Only POST is allowed.' },
        }),
        { status: 405, headers: { 'Content-Type': 'application/json' } },
      );
    }

    const apiKey = env.RIVER_API_KEY;
    if (!apiKey) {
      return new Response(
        JSON.stringify({
          error: {
            message:
              'RIVER_API_KEY is not set. Add it with: wrangler secret put RIVER_API_KEY',
          },
        }),
        { status: 500, headers: { 'Content-Type': 'application/json' } },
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
