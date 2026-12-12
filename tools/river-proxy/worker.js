const DEFAULT_BASE_URL = 'https://api.river.ai/v1/chat/completions';
const JWKS_URL =
  'https://www.googleapis.com/service_accounts/v1/jwk/securetoken@system.gserviceaccount.com';
const APPCHECK_JWKS_URL = 'https://firebaseappcheck.googleapis.com/v1/jwks';
const APPCHECK_HEADER = 'X-Firebase-AppCheck';
const JWKS_TTL_MS = 60 * 60 * 1000;
const CLOCK_SKEW_MS = 60 * 1000;
const MAX_BODY_BYTES = 1_000_000;
const MAX_MESSAGES = 8;
const MAX_CONTENT_CHARS = 100_000;
const MAX_CONTENT_PARTS = 3;
const MAX_IMAGE_URL_CHARS = 800_000;
const MAX_TOKENS_LIMIT = 16_384;
const DEFAULT_MAX_TOKENS = 4_096;
const UPSTREAM_TIMEOUT_MS = 120_000;
const JWKS_TIMEOUT_MS = 10_000;
const RATE_LIMIT_RETRY_SECONDS = 60;

const DEFAULT_ALLOWED_MODELS = [
  'deepseek-ai/DeepSeek-V4.1-Flash',
  'deepseek-ai/DeepSeek-V4.1-Flash-1017',
  'zai-org/GLM-5.3-Flash',
  'nvidia/NVIDIA-Nemotron-3.5-Super-VL-120B-A12B-NVFP4',
];

const ALLOWED_TOP_LEVEL_KEYS = new Set([
  'model',
  'messages',
  'max_tokens',
  'reasoning_effort',
]);
const REASONING_EFFORTS = new Set(['low', 'medium', 'high']);
const IMAGE_DATA_URL = /^data:image\/(png|jpeg|webp);base64,[A-Za-z0-9+/=]+$/;

const CORS_HEADERS = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'content-type, authorization',
  'Access-Control-Allow-Methods': 'POST, OPTIONS',
};

const hasOwn = (object, key) => Object.prototype.hasOwnProperty.call(object, key);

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

function unauthorizedResponse() {
  return errorResponse('Unauthorized.', 401);
}

function rateLimitedResponse() {
  return errorResponse('Too many requests. Try again later.', 429, {
    'Retry-After': String(RATE_LIMIT_RETRY_SECONDS),
  });
}

async function readBody(request) {
  if (!request.body) {
    return '';
  }
  const reader = request.body.getReader();
  const decoder = new TextDecoder();
  let text = '';
  let total = 0;
  for (;;) {
    const { done, value } = await reader.read();
    if (done) {
      return text + decoder.decode();
    }
    total += value.byteLength;
    if (total > MAX_BODY_BYTES) {
      await reader.cancel().catch(() => {});
      return null;
    }
    text += decoder.decode(value, { stream: true });
  }
}

function bearerToken(request) {
  const header = request.headers.get('Authorization') || '';
  const match = header.match(/^Bearer\s+(.+)$/i);
  return match ? match[1].trim() : '';
}

function nowMs(now) {
  if (typeof now === 'function') {
    const value = Number(now());
    return Number.isFinite(value) ? value : Date.now();
  }
  if (typeof now === 'number' && Number.isFinite(now)) {
    return now;
  }
  return Date.now();
}

function base64UrlToBytes(value) {
  if (typeof value !== 'string' || value.length === 0) {
    return null;
  }
  if (!/^[A-Za-z0-9_-]+$/.test(value)) {
    return null;
  }
  const base64 = value.replace(/-/g, '+').replace(/_/g, '/');
  const padded = base64 + '='.repeat((4 - (base64.length % 4)) % 4);
  try {
    const binary = atob(padded);
    const bytes = new Uint8Array(binary.length);
    for (let index = 0; index < binary.length; index += 1) {
      bytes[index] = binary.charCodeAt(index);
    }
    return bytes;
  } catch {
    return null;
  }
}

function decodeJsonSegment(segment) {
  const bytes = base64UrlToBytes(segment);
  if (!bytes) {
    return null;
  }
  try {
    const parsed = JSON.parse(new TextDecoder().decode(bytes));
    if (parsed === null || typeof parsed !== 'object' || Array.isArray(parsed)) {
      return null;
    }
    return parsed;
  } catch {
    return null;
  }
}

function usableKeys(source) {
  const keys = Array.isArray(source) ? source : source && source.keys;
  if (!Array.isArray(keys)) {
    return [];
  }
  return keys.filter(
    (key) =>
      key !== null &&
      typeof key === 'object' &&
      key.kty === 'RSA' &&
      typeof key.kid === 'string' &&
      typeof key.n === 'string' &&
      typeof key.e === 'string',
  );
}

function selectKey(keys, kid) {
  const key = keys.find((candidate) => candidate.kid === kid);
  return key || null;
}

// Module-scope JWKS cache. Cloudflare reuses a module instance across requests
// on the same isolate, so this saves a Google round trip for almost every call.
const jwksCache = { keys: null, fetchedAt: 0 };

async function fetchJwks({ fetchImpl, at }) {
  const response = await fetchImpl(JWKS_URL, {
    headers: { Accept: 'application/json' },
    signal: AbortSignal.timeout(JWKS_TIMEOUT_MS),
  });
  if (!response || response.ok !== true) {
    throw new Error('JWKS request failed.');
  }
  const body = await response.json();
  const keys = usableKeys(body);
  if (keys.length === 0) {
    throw new Error('JWKS response has no usable keys.');
  }
  jwksCache.keys = keys;
  jwksCache.fetchedAt = at;
  return keys;
}

async function jwksKeys({ fetchImpl, at, refresh = false }) {
  const fresh =
    jwksCache.keys !== null && at - jwksCache.fetchedAt < JWKS_TTL_MS;
  if (!refresh && fresh) {
    return jwksCache.keys;
  }
  return fetchJwks({ fetchImpl, at });
}

async function verifySignature(jwk, signingInput, signature) {
  try {
    const key = await crypto.subtle.importKey(
      'jwk',
      { kty: 'RSA', n: jwk.n, e: jwk.e, alg: 'RS256', ext: true },
      { name: 'RSASSA-PKCS1-v1_5', hash: 'SHA-256' },
      false,
      ['verify'],
    );
    return await crypto.subtle.verify(
      'RSASSA-PKCS1-v1_5',
      key,
      signature,
      new TextEncoder().encode(signingInput),
    );
  } catch {
    return false;
  }
}

/**
 * Verifies a Firebase ID token (RS256 against Google's securetoken JWKS).
 *
 * Returns the token payload on success and `null` on any failure, so callers
 * fail closed without branching on error kinds.
 *
 * `options.jwks` injects a static JWKS (`{ keys: [...] }` or an array) and
 * disables Google fetching and the module cache; tests use it. Without it the
 * production path fetches once, caches for an hour, and refetches once when a
 * `kid` is unknown (key rotation).
 */
export async function verifyFirebaseIdToken(
  token,
  projectId,
  { jwks, now, fetchImpl = fetch } = {},
) {
  if (typeof token !== 'string' || token.length === 0) {
    return null;
  }
  if (typeof projectId !== 'string' || projectId.length === 0) {
    return null;
  }

  const segments = token.split('.');
  if (segments.length !== 3) {
    return null;
  }
  const [encodedHeader, encodedPayload, encodedSignature] = segments;

  const header = decodeJsonSegment(encodedHeader);
  if (!header || header.alg !== 'RS256') {
    return null;
  }
  if (typeof header.kid !== 'string' || header.kid.length === 0) {
    return null;
  }

  const payload = decodeJsonSegment(encodedPayload);
  if (!payload) {
    return null;
  }

  if (payload.iss !== `https://securetoken.google.com/${projectId}`) {
    return null;
  }
  if (payload.aud !== projectId) {
    return null;
  }
  if (
    typeof payload.sub !== 'string' ||
    payload.sub.length === 0 ||
    payload.sub.length > 128
  ) {
    return null;
  }

  const currentTime = nowMs(now);
  if (typeof payload.exp !== 'number' || !Number.isFinite(payload.exp)) {
    return null;
  }
  if (payload.exp * 1000 <= currentTime - CLOCK_SKEW_MS) {
    return null;
  }
  if (typeof payload.iat !== 'number' || !Number.isFinite(payload.iat)) {
    return null;
  }
  if (payload.iat * 1000 > currentTime + CLOCK_SKEW_MS) {
    return null;
  }

  const signature = base64UrlToBytes(encodedSignature);
  if (!signature || signature.length === 0) {
    return null;
  }

  // Injected keys are authoritative; the production cache is the only source
  // that gets a rotation refetch.
  const injected = jwks === undefined || jwks === null ? null : usableKeys(jwks);
  let key = injected ? selectKey(injected, header.kid) : null;

  if (!key && !injected) {
    let keys;
    try {
      keys = await jwksKeys({ fetchImpl, at: currentTime });
      key = selectKey(keys, header.kid);
      if (!key) {
        keys = await fetchJwks({ fetchImpl, at: currentTime });
        key = selectKey(keys, header.kid);
      }
    } catch {
      return null;
    }
  }

  if (!key) {
    return null;
  }

  const signatureValid = await verifySignature(
    key,
    `${encodedHeader}.${encodedPayload}`,
    signature,
  );
  if (!signatureValid) {
    return null;
  }

  return payload;
}

// App Check tokens are signed by a different Google service, so they get
// their own JWKS endpoint and cache; the helpers above are shared.
const appCheckJwksCache = { keys: null, fetchedAt: 0 };

async function fetchAppCheckJwks({ fetchImpl, at }) {
  const response = await fetchImpl(APPCHECK_JWKS_URL, {
    headers: { Accept: 'application/json' },
    signal: AbortSignal.timeout(JWKS_TIMEOUT_MS),
  });
  if (!response || response.ok !== true) {
    throw new Error('App Check JWKS request failed.');
  }
  const body = await response.json();
  const keys = usableKeys(body);
  if (keys.length === 0) {
    throw new Error('App Check JWKS response has no usable keys.');
  }
  appCheckJwksCache.keys = keys;
  appCheckJwksCache.fetchedAt = at;
  return keys;
}

async function appCheckJwksKeys({ fetchImpl, at, refresh = false }) {
  const fresh =
    appCheckJwksCache.keys !== null &&
    at - appCheckJwksCache.fetchedAt < JWKS_TTL_MS;
  if (!refresh && fresh) {
    return appCheckJwksCache.keys;
  }
  return fetchAppCheckJwks({ fetchImpl, at });
}

/**
 * Verifies a Firebase App Check token (RS256 against Google's App Check JWKS).
 *
 * The expected issuer and audience are the Firebase project *number* (the
 * aud claim is not the project id used for ID tokens). Returns the token
 * payload on success and `null` on any failure, mirroring
 * `verifyFirebaseIdToken`, including the injected-JWKS test seam and the
 * production fetch/cache/rotation-refetch behavior.
 */
export async function verifyAppCheckToken(
  token,
  projectNumber,
  { jwks, now, fetchImpl = fetch } = {},
) {
  if (typeof token !== 'string' || token.length === 0) {
    return null;
  }
  if (typeof projectNumber !== 'string' || projectNumber.length === 0) {
    return null;
  }

  const segments = token.split('.');
  if (segments.length !== 3) {
    return null;
  }
  const [encodedHeader, encodedPayload, encodedSignature] = segments;

  const header = decodeJsonSegment(encodedHeader);
  if (!header || header.alg !== 'RS256') {
    return null;
  }
  if (typeof header.kid !== 'string' || header.kid.length === 0) {
    return null;
  }

  const payload = decodeJsonSegment(encodedPayload);
  if (!payload) {
    return null;
  }

  if (
    payload.iss !==
    `https://firebaseappcheck.googleapis.com/${projectNumber}`
  ) {
    return null;
  }
  if (payload.aud !== projectNumber) {
    return null;
  }
  if (
    typeof payload.sub !== 'string' ||
    payload.sub.length === 0 ||
    payload.sub.length > 256
  ) {
    return null;
  }

  const currentTime = nowMs(now);
  if (typeof payload.exp !== 'number' || !Number.isFinite(payload.exp)) {
    return null;
  }
  if (payload.exp * 1000 <= currentTime - CLOCK_SKEW_MS) {
    return null;
  }
  if (typeof payload.iat !== 'number' || !Number.isFinite(payload.iat)) {
    return null;
  }
  if (payload.iat * 1000 > currentTime + CLOCK_SKEW_MS) {
    return null;
  }

  const signature = base64UrlToBytes(encodedSignature);
  if (!signature || signature.length === 0) {
    return null;
  }

  const injected = jwks === undefined || jwks === null ? null : usableKeys(jwks);
  let key = injected ? selectKey(injected, header.kid) : null;

  if (!key && !injected) {
    let keys;
    try {
      keys = await appCheckJwksKeys({ fetchImpl, at: currentTime });
      key = selectKey(keys, header.kid);
      if (!key) {
        keys = await fetchAppCheckJwks({ fetchImpl, at: currentTime });
        key = selectKey(keys, header.kid);
      }
    } catch {
      return null;
    }
  }

  if (!key) {
    return null;
  }

  const signatureValid = await verifySignature(
    key,
    `${encodedHeader}.${encodedPayload}`,
    signature,
  );
  if (!signatureValid) {
    return null;
  }

  return payload;
}

async function isLimited(binding, key) {
  if (!binding || typeof binding.limit !== 'function') {
    return false;
  }
  try {
    const result = await binding.limit({ key });
    return !(result && result.success === true);
  } catch {
    // A broken limiter must not turn into an unbounded spend path.
    return true;
  }
}

function parseAllowedModels(raw) {
  if (typeof raw !== 'string') {
    return DEFAULT_ALLOWED_MODELS;
  }
  const models = raw
    .split(',')
    .map((model) => model.trim())
    .filter((model) => model.length > 0);
  return models.length > 0 ? models : DEFAULT_ALLOWED_MODELS;
}

function isPlainObject(value) {
  return value !== null && typeof value === 'object' && !Array.isArray(value);
}

function normalizeContent(content) {
  if (typeof content === 'string') {
    if (content.length === 0) {
      return { ok: false, message: 'content must not be empty.' };
    }
    if (content.length > MAX_CONTENT_CHARS) {
      return {
        ok: false,
        message: `content must be at most ${MAX_CONTENT_CHARS} characters.`,
      };
    }
    return { ok: true, value: content };
  }

  if (!Array.isArray(content)) {
    return {
      ok: false,
      message: 'content must be a string or an array of parts.',
    };
  }
  if (content.length === 0 || content.length > MAX_CONTENT_PARTS) {
    return {
      ok: false,
      message: `content must contain between 1 and ${MAX_CONTENT_PARTS} parts.`,
    };
  }

  const parts = [];
  for (const part of content) {
    if (!isPlainObject(part) || typeof part.type !== 'string') {
      return {
        ok: false,
        message: 'Each content part must be an object with a type.',
      };
    }

    if (part.type === 'text') {
      if (Object.keys(part).length !== 2 || !hasOwn(part, 'text')) {
        return {
          ok: false,
          message: 'A text part must contain exactly type and text.',
        };
      }
      if (typeof part.text !== 'string' || part.text.length === 0) {
        return {
          ok: false,
          message: 'A text part must contain a non-empty text string.',
        };
      }
      if (part.text.length > MAX_CONTENT_CHARS) {
        return {
          ok: false,
          message: `text must be at most ${MAX_CONTENT_CHARS} characters.`,
        };
      }
      parts.push({ type: 'text', text: part.text });
      continue;
    }

    if (part.type === 'image_url') {
      if (Object.keys(part).length !== 2 || !hasOwn(part, 'image_url')) {
        return {
          ok: false,
          message: 'An image_url part must contain exactly type and image_url.',
        };
      }
      const image = part.image_url;
      if (
        !isPlainObject(image) ||
        Object.keys(image).length !== 1 ||
        !hasOwn(image, 'url')
      ) {
        return {
          ok: false,
          message: 'image_url must contain exactly a url.',
        };
      }
      const url = image.url;
      if (typeof url !== 'string') {
        return { ok: false, message: 'image_url.url must be a string.' };
      }
      if (url.length > MAX_IMAGE_URL_CHARS) {
        return {
          ok: false,
          message: `image_url.url must be at most ${MAX_IMAGE_URL_CHARS} characters.`,
        };
      }
      if (!IMAGE_DATA_URL.test(url)) {
        return {
          ok: false,
          message:
            'image_url.url must be a base64 png, jpeg, or webp data URL.',
        };
      }
      parts.push({ type: 'image_url', image_url: { url } });
      continue;
    }

    return { ok: false, message: 'Unsupported content part type.' };
  }

  return { ok: true, value: parts };
}

/**
 * Validates a parsed chat request against the proxy allowlist and returns a
 * freshly built payload. Nothing from the original body is forwarded verbatim:
 * the caller serialises `payload` and never the caller's bytes.
 */
export function validateChatRequest(parsed, allowedModels) {
  if (!isPlainObject(parsed)) {
    return { ok: false, message: 'Request body must be a JSON object.' };
  }

  for (const key of Object.keys(parsed)) {
    if (!ALLOWED_TOP_LEVEL_KEYS.has(key)) {
      return { ok: false, message: 'Request body contains an unsupported field.' };
    }
  }

  const models = Array.isArray(allowedModels) ? allowedModels : [];
  const { model, messages } = parsed;
  if (typeof model !== 'string' || models.indexOf(model) < 0) {
    return { ok: false, message: 'model is not allowed.' };
  }

  if (!Array.isArray(messages) || messages.length === 0) {
    return { ok: false, message: 'messages must be a non-empty array.' };
  }
  if (messages.length > MAX_MESSAGES) {
    return {
      ok: false,
      message: `messages must contain at most ${MAX_MESSAGES} entries.`,
    };
  }

  const normalizedMessages = [];
  for (const message of messages) {
    if (!isPlainObject(message)) {
      return { ok: false, message: 'Each message must be an object.' };
    }
    if (
      Object.keys(message).length !== 2 ||
      !hasOwn(message, 'role') ||
      !hasOwn(message, 'content')
    ) {
      return {
        ok: false,
        message: 'Each message must contain exactly role and content.',
      };
    }
    if (message.role !== 'user') {
      return { ok: false, message: 'Only user messages are allowed.' };
    }
    const content = normalizeContent(message.content);
    if (!content.ok) {
      return content;
    }
    normalizedMessages.push({ role: 'user', content: content.value });
  }

  let maxTokens = DEFAULT_MAX_TOKENS;
  if (hasOwn(parsed, 'max_tokens')) {
    const requested = parsed.max_tokens;
    if (
      !Number.isInteger(requested) ||
      requested < 1 ||
      requested > MAX_TOKENS_LIMIT
    ) {
      return {
        ok: false,
        message: `max_tokens must be an integer between 1 and ${MAX_TOKENS_LIMIT}.`,
      };
    }
    maxTokens = requested;
  }

  let reasoningEffort = null;
  if (hasOwn(parsed, 'reasoning_effort')) {
    if (!REASONING_EFFORTS.has(parsed.reasoning_effort)) {
      return {
        ok: false,
        message: 'reasoning_effort must be low, medium, or high.',
      };
    }
    reasoningEffort = parsed.reasoning_effort;
  }

  const payload = {
    model,
    messages: normalizedMessages,
    max_tokens: maxTokens,
  };
  if (reasoningEffort !== null) {
    payload.reasoning_effort = reasoningEffort;
  }

  return { ok: true, payload };
}

/**
 * Request pipeline, separate from the Worker entrypoint so tests can inject
 * `{ verifyToken, verifyAppCheck, appCheckJwks, fetchImpl, now }`.
 * Production (`export default`) passes no deps and therefore always uses the
 * real verifiers, the real fetch and the real clock.
 *
 * Ordering: method -> config -> per-IP limit -> auth -> App Check (only when
 * REQUIRE_APP_CHECK=true) -> per-UID limit -> payload -> upstream. The IP
 * limit runs before verification so junk tokens cannot drive JWKS traffic
 * for free; nothing reaches River without a verified Firebase ID token.
 */
export async function handleRequest(request, env, deps = {}) {
  const environment = env || {};
  const fetchImpl = typeof deps.fetchImpl === 'function' ? deps.fetchImpl : fetch;
  const clock = deps.now;

  if (request.method === 'OPTIONS') {
    return new Response(null, { status: 204, headers: CORS_HEADERS });
  }

  if (request.method !== 'POST') {
    return errorResponse('Only POST is allowed.', 405);
  }

  const projectId = environment.FIREBASE_PROJECT_ID;
  if (!projectId) {
    return errorResponse(
      'FIREBASE_PROJECT_ID is not set. Add it under [vars] in tools/river-proxy/wrangler.toml.',
      500,
    );
  }

  const ip = request.headers.get('CF-Connecting-IP') || 'unknown';
  if (await isLimited(environment.IP_RATE_LIMITER, `river:ip:${ip}`)) {
    return rateLimitedResponse();
  }

  const token = bearerToken(request);
  if (!token) {
    return unauthorizedResponse();
  }

  let claims = null;
  try {
    claims =
      typeof deps.verifyToken === 'function'
        ? await deps.verifyToken(token, projectId)
        : await verifyFirebaseIdToken(token, projectId, { now: clock });
  } catch {
    claims = null;
  }
  if (
    !claims ||
    typeof claims !== 'object' ||
    typeof claims.sub !== 'string' ||
    claims.sub.length === 0
  ) {
    return unauthorizedResponse();
  }

  // App Check enforcement is opt-in until the app reliably sends tokens on
  // every request. The ID-token check above always runs first, so junk
  // tokens still cannot drive App Check JWKS traffic for free.
  if (String(environment.REQUIRE_APP_CHECK || '').toLowerCase() === 'true') {
    const projectNumber = environment.FIREBASE_PROJECT_NUMBER;
    if (typeof projectNumber !== 'string' || projectNumber.length === 0) {
      return errorResponse(
        'FIREBASE_PROJECT_NUMBER is not set. Add it under [vars] in tools/river-proxy/wrangler.toml.',
        500,
      );
    }
    const appCheckToken = request.headers.get(APPCHECK_HEADER) || '';
    let appCheckClaims = null;
    try {
      appCheckClaims =
        typeof deps.verifyAppCheck === 'function'
          ? await deps.verifyAppCheck(appCheckToken, projectNumber)
          : appCheckToken
            ? await verifyAppCheckToken(appCheckToken, projectNumber, {
                now: clock,
                fetchImpl,
                jwks: deps.appCheckJwks,
              })
            : null;
    } catch {
      appCheckClaims = null;
    }
    if (!appCheckClaims) {
      return errorResponse('App Check verification failed.', 403);
    }
  }

  if (await isLimited(environment.USER_RATE_LIMITER, `river:user:${claims.sub}`)) {
    return rateLimitedResponse();
  }

  const apiKey = environment.RIVER_API_KEY;
  if (!apiKey) {
    return errorResponse(
      'RIVER_API_KEY is not set. Add it with: wrangler secret put RIVER_API_KEY',
      500,
    );
  }

  const baseUrl = environment.RIVER_BASE_URL || DEFAULT_BASE_URL;
  let parsedBaseUrl;
  try {
    parsedBaseUrl = new URL(baseUrl);
  } catch {
    return errorResponse('RIVER_BASE_URL is not a valid URL.', 500);
  }
  if (parsedBaseUrl.protocol !== 'https:') {
    return errorResponse('RIVER_BASE_URL must use the https protocol.', 500);
  }

  const allowedModels = parseAllowedModels(environment.ALLOWED_MODELS);

  const declaredLength = request.headers.get('Content-Length');
  if (declaredLength !== null && Number(declaredLength) > MAX_BODY_BYTES) {
    return errorResponse('Request body is too large.', 413);
  }

  const body = await readBody(request);
  if (body === null) {
    return errorResponse('Request body is too large.', 413);
  }

  let parsed;
  try {
    parsed = JSON.parse(body);
  } catch {
    return errorResponse('Request body must be valid JSON.', 400);
  }

  const validation = validateChatRequest(parsed, allowedModels);
  if (!validation.ok) {
    return errorResponse(validation.message, 400);
  }

  let upstream;
  try {
    upstream = await fetchImpl(baseUrl, {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${apiKey}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify(validation.payload),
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

  return new Response(upstream.body, {
    status: upstream.status,
    statusText: upstream.statusText,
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
