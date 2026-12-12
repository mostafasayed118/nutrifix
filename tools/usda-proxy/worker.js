const USDA_BASE_URL = 'https://api.nal.usda.gov/fdc/v1';
const UPSTREAM_TIMEOUT_MS = 15_000;
const RATE_LIMIT_RETRY_SECONDS = 60;
const MAX_QUERY_CHARS = 200;
const MAX_PAGE_SIZE = 50;
const DEFAULT_PAGE_SIZE = 25;

const ALLOWED_DATA_TYPES = new Set([
  'Foundation',
  'SR Legacy',
  'Survey (FNDDS)',
  'Branded',
  'Experimental',
]);

const SEARCH_PARAMS = new Set(['query', 'pageSize', 'pageNumber', 'dataType']);
const FOOD_ID_PATTERN = /^\/food\/(\d{1,12})$/;

const CORS_HEADERS = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'content-type',
  'Access-Control-Allow-Methods': 'GET, OPTIONS',
};

function jsonResponse(body, status, extraHeaders = {}) {
  return new Response(JSON.stringify(body), {
    status,
    headers: {
      ...CORS_HEADERS,
      'Content-Type': 'application/json',
      ...extraHeaders,
    },
  });
}

function errorResponse(message, status, extraHeaders = {}) {
  return jsonResponse({ error: { message } }, status, extraHeaders);
}

function rateLimitedResponse() {
  return errorResponse('Too many requests. Try again later.', 429, {
    'Retry-After': String(RATE_LIMIT_RETRY_SECONDS),
  });
}

async function isLimited(binding, key) {
  if (!binding || typeof binding.limit !== 'function') {
    return false;
  }
  try {
    const result = await binding.limit({ key });
    return !(result && result.success === true);
  } catch {
    // A broken limiter must not turn into an unbounded upstream path.
    return true;
  }
}

function parseBoundedInt(raw, fallback, min, max) {
  if (raw === null) {
    return fallback;
  }
  if (!/^\d+$/.test(raw)) {
    return null;
  }
  const value = Number(raw);
  if (!Number.isSafeInteger(value) || value < min || value > max) {
    return null;
  }
  return value;
}

/**
 * Validates the /search query string against the allowlist and returns the
 * normalized params. Anything not listed here is rejected, so the Worker
 * can never be used as an open proxy to arbitrary USDA endpoints.
 */
export function validateSearchParams(searchParams) {
  for (const key of searchParams.keys()) {
    if (!SEARCH_PARAMS.has(key)) {
      return { ok: false, message: 'Unsupported query parameter.' };
    }
  }

  const query = searchParams.get('query');
  if (typeof query !== 'string' || query.trim().length === 0) {
    return { ok: false, message: 'query is required.' };
  }
  if (query.length > MAX_QUERY_CHARS) {
    return {
      ok: false,
      message: `query must be at most ${MAX_QUERY_CHARS} characters.`,
    };
  }

  const pageSize = parseBoundedInt(
    searchParams.get('pageSize'),
    DEFAULT_PAGE_SIZE,
    1,
    MAX_PAGE_SIZE,
  );
  if (pageSize === null) {
    return {
      ok: false,
      message: `pageSize must be an integer between 1 and ${MAX_PAGE_SIZE}.`,
    };
  }

  const pageNumber = parseBoundedInt(searchParams.get('pageNumber'), 1, 1, 100000);
  if (pageNumber === null) {
    return { ok: false, message: 'pageNumber must be a positive integer.' };
  }

  const dataTypes = searchParams.getAll('dataType');
  for (const dataType of dataTypes) {
    if (!ALLOWED_DATA_TYPES.has(dataType)) {
      return { ok: false, message: 'dataType is not allowed.' };
    }
  }

  return {
    ok: true,
    params: { query: query.trim(), pageSize, pageNumber, dataTypes },
  };
}

/**
 * Request pipeline, separate from the Worker entrypoint so tests can inject
 * a fake fetch. Ordering: method -> per-IP limit -> secret presence -> route
 * and params -> upstream. The USDA key only ever leaves the Worker inside
 * the upstream URL; it is never echoed back in a response body.
 */
export async function handleRequest(request, env, deps = {}) {
  const environment = env || {};
  const fetchImpl = typeof deps.fetchImpl === 'function' ? deps.fetchImpl : fetch;

  if (request.method === 'OPTIONS') {
    return new Response(null, { status: 204, headers: CORS_HEADERS });
  }

  if (request.method !== 'GET') {
    return errorResponse('Only GET is allowed.', 405);
  }

  let url;
  try {
    url = new URL(request.url);
  } catch {
    return errorResponse('Invalid request URL.', 400);
  }

  const pathname = url.pathname === '/' ? '/' : url.pathname.replace(/\/+$/, '');

  if (pathname === '/') {
    return jsonResponse({ ok: true }, 200);
  }

  const ip = request.headers.get('CF-Connecting-IP') || 'unknown';
  if (await isLimited(environment.IP_RATE_LIMITER, `usda:ip:${ip}`)) {
    return rateLimitedResponse();
  }

  const apiKey = environment.USDA_API_KEY;
  if (!apiKey) {
    return errorResponse(
      'USDA_API_KEY is not set. Add it with: wrangler secret put USDA_API_KEY',
      500,
    );
  }

  let upstreamUrl;
  if (pathname === '/search') {
    const validation = validateSearchParams(url.searchParams);
    if (!validation.ok) {
      return errorResponse(validation.message, 400);
    }
    const { query, pageSize, pageNumber, dataTypes } = validation.params;
    const upstreamParams = new URLSearchParams({
      api_key: apiKey,
      query,
      pageSize: String(pageSize),
      pageNumber: String(pageNumber),
    });
    for (const dataType of dataTypes) {
      upstreamParams.append('dataType', dataType);
    }
    upstreamUrl = `${USDA_BASE_URL}/foods/search?${upstreamParams.toString()}`;
  } else {
    const match = pathname.match(FOOD_ID_PATTERN);
    if (!match) {
      return errorResponse('Not found.', 404);
    }
    for (const key of url.searchParams.keys()) {
      return errorResponse('Unsupported query parameter.', 400);
    }
    const upstreamParams = new URLSearchParams({ api_key: apiKey });
    upstreamUrl = `${USDA_BASE_URL}/food/${match[1]}?${upstreamParams.toString()}`;
  }

  let upstream;
  try {
    upstream = await fetchImpl(upstreamUrl, {
      method: 'GET',
      headers: { Accept: 'application/json' },
      signal: AbortSignal.timeout(UPSTREAM_TIMEOUT_MS),
    });
  } catch (error) {
    const timedOut =
      error !== null &&
      typeof error === 'object' &&
      (error.name === 'TimeoutError' || error.name === 'AbortError');
    return errorResponse(
      timedOut ? 'Upstream request timed out.' : 'Upstream request failed.',
      timedOut ? 504 : 502,
    );
  }

  if (upstream.status < 200 || upstream.status >= 300) {
    // Keep the upstream status for the caller, but never forward its body:
    // upstream error payloads may echo request details.
    return errorResponse('Upstream request failed.', upstream.status);
  }

  return new Response(upstream.body, {
    status: upstream.status,
    headers: {
      ...CORS_HEADERS,
      'Content-Type':
        upstream.headers.get('Content-Type') || 'application/json',
    },
  });
}

export default {
  async fetch(request, env) {
    return handleRequest(request, env);
  },
};
