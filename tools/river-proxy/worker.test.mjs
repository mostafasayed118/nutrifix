import assert from 'node:assert/strict';
import { createSign, generateKeyPairSync } from 'node:crypto';
import test from 'node:test';

import worker, {
  handleRequest,
  validateChatRequest,
  verifyAppCheckToken,
  verifyFirebaseIdToken,
} from './worker.js';

const PROJECT_ID = 'nutrifix-test';
const NOW = 1_800_000_000_000;
const NOW_SECONDS = Math.floor(NOW / 1000);
const DEFAULT_MODEL = 'deepseek-ai/DeepSeek-V4.1-Flash';
const JWKS_URL =
  'https://www.googleapis.com/service_accounts/v1/jwk/securetoken@system.gserviceaccount.com';

const { privateKey, publicKey } = generateKeyPairSync('rsa', {
  modulusLength: 2048,
});
const KID = 'test-kid';
const JWKS = {
  keys: [
    {
      ...publicKey.export({ format: 'jwk' }),
      kid: KID,
      alg: 'RS256',
      use: 'sig',
    },
  ],
};

const b64url = (value) => Buffer.from(value).toString('base64url');

function claims(overrides = {}) {
  return {
    iss: `https://securetoken.google.com/${PROJECT_ID}`,
    aud: PROJECT_ID,
    sub: 'firebase-uid-1',
    iat: NOW_SECONDS - 30,
    exp: NOW_SECONDS + 3600,
    ...overrides,
  };
}

function signToken(
  payload,
  { header = {}, key = privateKey, kid = KID } = {},
) {
  const encodedHeader = b64url(
    JSON.stringify({ alg: 'RS256', kid, typ: 'JWT', ...header }),
  );
  const encodedPayload = b64url(JSON.stringify(payload));
  const signature = createSign('RSA-SHA256')
    .update(`${encodedHeader}.${encodedPayload}`)
    .sign(key);
  return `${encodedHeader}.${encodedPayload}.${b64url(signature)}`;
}

const VALID_TOKEN = signToken(claims());

const env = (overrides = {}) => ({
  FIREBASE_PROJECT_ID: PROJECT_ID,
  RIVER_API_KEY: 'server-key',
  ...overrides,
});

const verifyToken = (token, projectId) =>
  verifyFirebaseIdToken(token, projectId, { jwks: JWKS, now: NOW });

const deps = (overrides = {}) => ({ verifyToken, ...overrides });

function chatBody(overrides = {}) {
  return {
    model: DEFAULT_MODEL,
    messages: [{ role: 'user', content: 'hello' }],
    ...overrides,
  };
}

function post(body = chatBody(), options = {}) {
  const { token = VALID_TOKEN, ip = '203.0.113.7', headers = {} } = options;
  const allHeaders = { ...headers };
  if (token !== null) {
    allHeaders.Authorization = `Bearer ${token}`;
  }
  if (ip !== null) {
    allHeaders['CF-Connecting-IP'] = ip;
  }
  return new Request('https://worker.example/v1/chat/completions', {
    method: 'POST',
    headers: allHeaders,
    body: typeof body === 'string' ? body : JSON.stringify(body),
  });
}

function okUpstream(calls) {
  return async (url, init) => {
    calls.push({ url, init });
    return new Response('{"ok":true}', {
      status: 200,
      headers: { 'Content-Type': 'application/json' },
    });
  };
}

function send(body, envOverrides = {}, depsOverrides = {}) {
  const calls = [];
  return handleRequest(
    post(body),
    env(envOverrides),
    deps({ fetchImpl: okUpstream(calls), ...depsOverrides }),
  ).then((response) => ({ response, calls }));
}

test('rejects anything that is not a POST', async () => {
  const response = await worker.fetch(
    new Request('https://worker.example/', { method: 'GET' }),
    env(),
  );

  assert.equal(response.status, 405);
});

test('answers the CORS preflight with 204 and the allowed headers',
  async () => {
    const response = await worker.fetch(
      new Request('https://worker.example/v1/chat/completions', {
        method: 'OPTIONS',
        headers: {
          Origin: 'https://app.example',
          'Access-Control-Request-Method': 'POST',
        },
      }),
      env(),
    );

    assert.equal(response.status, 204);
    assert.equal(response.headers.get('Access-Control-Allow-Origin'), '*');
    assert.equal(
      response.headers.get('Access-Control-Allow-Headers'),
      'content-type, authorization',
    );
    assert.equal(
      response.headers.get('Access-Control-Allow-Methods'),
      'POST, OPTIONS',
    );
  });

test('fails closed when FIREBASE_PROJECT_ID is not configured', async () => {
  const response = await worker.fetch(
    post(),
    env({ FIREBASE_PROJECT_ID: undefined }),
  );

  assert.equal(response.status, 500);
  assert.match(await response.text(), /FIREBASE_PROJECT_ID is not set/);
});

test('fails closed when RIVER_API_KEY is not configured', async () => {
  const { response, calls } = await send(
    chatBody(),
    { RIVER_API_KEY: undefined },
  );

  assert.equal(response.status, 500);
  assert.match(await response.text(), /RIVER_API_KEY is not set/);
  assert.equal(calls.length, 0);
});

test('rejects a request without a bearer token', async () => {
  const response = await handleRequest(
    post(chatBody(), { token: null }),
    env(),
    deps(),
  );

  assert.equal(response.status, 401);
  assert.equal(response.headers.get('Access-Control-Allow-Origin'), '*');
  assert.match(await response.text(), /Unauthorized/);
});

test('rejects a token that is not a JWT', async () => {
  const response = await handleRequest(
    post(chatBody(), { token: 'not-a-jwt' }),
    env(),
    deps(),
  );

  assert.equal(response.status, 401);
});

test('rejects an expired token', async () => {
  const expired = signToken(claims({ exp: NOW_SECONDS - 3600 }));
  const response = await handleRequest(
    post(chatBody(), { token: expired }),
    env(),
    deps(),
  );

  assert.equal(response.status, 401);
});

test('rejects a token minted for another audience', async () => {
  const foreign = signToken(claims({ aud: 'someone-else' }));
  const response = await handleRequest(
    post(chatBody(), { token: foreign }),
    env(),
    deps(),
  );

  assert.equal(response.status, 401);
});

test('rejects a token minted by another issuer', async () => {
  const foreign = signToken(
    claims({ iss: 'https://securetoken.google.com/someone-else' }),
  );
  const response = await handleRequest(
    post(chatBody(), { token: foreign }),
    env(),
    deps(),
  );

  assert.equal(response.status, 401);
});

test('rejects an unsigned (alg none) token', async () => {
  const header = b64url(JSON.stringify({ alg: 'none', typ: 'JWT' }));
  const payload = b64url(JSON.stringify(claims()));
  const unsigned = `${header}.${payload}.`;

  const response = await handleRequest(
    post(chatBody(), { token: unsigned }),
    env(),
    deps(),
  );

  assert.equal(response.status, 401);
});

test('rejects a token signed with a different key', async () => {
  const attacker = generateKeyPairSync('rsa', { modulusLength: 2048 });
  const forged = signToken(claims(), { key: attacker.privateKey });

  const response = await handleRequest(
    post(chatBody(), { token: forged }),
    env(),
    deps(),
  );

  assert.equal(response.status, 401);
});

test('accepts a valid RS256 token and forwards with the server key',
  async () => {
    const { response, calls } = await send(chatBody());

    assert.equal(response.status, 200);
    assert.equal(calls.length, 1);
    assert.equal(calls[0].url, 'https://api.river.ai/v1/chat/completions');
    assert.equal(calls[0].init.method, 'POST');
    assert.equal(calls[0].init.headers.Authorization, 'Bearer server-key');
    assert.equal(await response.text(), '{"ok":true}');
  });

test('the verifier returns the payload of a valid token', async () => {
  const payload = await verifyFirebaseIdToken(VALID_TOKEN, PROJECT_ID, {
    jwks: JWKS,
    now: NOW,
  });

  assert.equal(payload.sub, 'firebase-uid-1');
});

test('the verifier rejects missing or oversized subjects', async () => {
  for (const sub of [undefined, '', 'a'.repeat(129)]) {
    const token = signToken(claims({ sub }));
    const payload = await verifyFirebaseIdToken(token, PROJECT_ID, {
      jwks: JWKS,
      now: NOW,
    });
    assert.equal(payload, null);
  }
});

test('the verifier rejects a tampered payload', async () => {
  const [header, , signature] = VALID_TOKEN.split('.');
  const tampered = `${header}.${b64url(
    JSON.stringify(claims({ sub: 'someone-else' })),
  )}.${signature}`;

  const payload = await verifyFirebaseIdToken(tampered, PROJECT_ID, {
    jwks: JWKS,
    now: NOW,
  });

  assert.equal(payload, null);
});

test('the verifier rejects a token issued in the future', async () => {
  const token = signToken(claims({ iat: NOW_SECONDS + 120 }));
  const payload = await verifyFirebaseIdToken(token, PROJECT_ID, {
    jwks: JWKS,
    now: NOW,
  });

  assert.equal(payload, null);
});

test('the verifier rejects an unknown key id when the JWKS is injected',
  async () => {
    const token = signToken(claims(), { kid: 'unknown-kid' });
    const payload = await verifyFirebaseIdToken(token, PROJECT_ID, {
      jwks: JWKS,
      now: NOW,
    });

    assert.equal(payload, null);
  });

test('refetches the JWKS once on an unknown key id and then caches it',
  async () => {
    // A query suffix gives this test a fresh module instance (and cache).
    const { verifyFirebaseIdToken: verifyFresh } = await import(
      './worker.js?jwks-refetch'
    );
    const rotated = generateKeyPairSync('rsa', { modulusLength: 2048 });
    const rotatedKey = {
      ...rotated.publicKey.export({ format: 'jwk' }),
      kid: 'rotated-kid',
      alg: 'RS256',
      use: 'sig',
    };
    const calls = [];
    const fetchImpl = async (url) => {
      calls.push(url);
      const keys = calls.length === 1 ? JWKS.keys : [rotatedKey];
      return new Response(JSON.stringify({ keys }), {
        status: 200,
        headers: { 'Content-Type': 'application/json' },
      });
    };
    const token = signToken(claims(), {
      key: rotated.privateKey,
      kid: 'rotated-kid',
    });

    const first = await verifyFresh(token, PROJECT_ID, { now: NOW, fetchImpl });
    assert.equal(first.sub, 'firebase-uid-1');
    assert.equal(calls.length, 2);
    assert.equal(calls[0], JWKS_URL);

    const second = await verifyFresh(token, PROJECT_ID, { now: NOW, fetchImpl });
    assert.equal(second.sub, 'firebase-uid-1');
    assert.equal(calls.length, 2);
  });

test('rate limits per IP with the documented key', async () => {
  const keys = [];
  const limiter = {
    limit: async ({ key }) => {
      keys.push(key);
      return { success: true };
    },
  };

  const { response } = await send(chatBody(), { IP_RATE_LIMITER: limiter });

  assert.equal(response.status, 200);
  assert.deepEqual(keys, ['river:ip:203.0.113.7']);
});

test('rate limits per user id with the documented key', async () => {
  const keys = [];
  const limiter = {
    limit: async ({ key }) => {
      keys.push(key);
      return { success: true };
    },
  };

  const { response } = await send(chatBody(), { USER_RATE_LIMITER: limiter });

  assert.equal(response.status, 200);
  assert.deepEqual(keys, ['river:user:firebase-uid-1']);
});

test('falls back to the unknown IP bucket when no IP header is present',
  async () => {
    const keys = [];
    const limiter = {
      limit: async ({ key }) => {
        keys.push(key);
        return { success: true };
      },
    };

    const response = await handleRequest(
      post(chatBody(), { ip: null }),
      env({ IP_RATE_LIMITER: limiter }),
      deps({ fetchImpl: okUpstream([]) }),
    );

    assert.equal(response.status, 200);
    assert.deepEqual(keys, ['river:ip:unknown']);
  });

test('returns 429 with Retry-After when the IP limiter rejects', async () => {
  const limiter = { limit: async () => ({ success: false }) };
  const { response, calls } = await send(chatBody(), {
    IP_RATE_LIMITER: limiter,
  });

  assert.equal(response.status, 429);
  assert.equal(response.headers.get('Retry-After'), '60');
  assert.equal(response.headers.get('Access-Control-Allow-Origin'), '*');
  assert.match(await response.text(), /Too many requests/);
  assert.equal(calls.length, 0);
});

test('returns 429 with Retry-After when the user limiter rejects', async () => {
  const keys = [];
  const limiter = {
    limit: async ({ key }) => {
      keys.push(key);
      return { success: false };
    },
  };
  const { response, calls } = await send(chatBody(), {
    USER_RATE_LIMITER: limiter,
  });

  assert.equal(response.status, 429);
  assert.equal(response.headers.get('Retry-After'), '60');
  assert.deepEqual(keys, ['river:user:firebase-uid-1']);
  assert.equal(calls.length, 0);
});

test('rejects a model that is not allowlisted', async () => {
  const { response, calls } = await send(chatBody({ model: 'evil/model' }));

  assert.equal(response.status, 400);
  assert.match(await response.text(), /model/);
  assert.equal(calls.length, 0);
});

test('honours an ALLOWED_MODELS override', async () => {
  const overridden = await send(
    chatBody({ model: 'custom/model' }),
    { ALLOWED_MODELS: 'custom/model' },
  );
  assert.equal(overridden.response.status, 200);

  const defaultModel = await send(
    chatBody({ model: DEFAULT_MODEL }),
    { ALLOWED_MODELS: 'custom/model' },
  );
  assert.equal(defaultModel.response.status, 400);
});

test('rejects an empty messages array', async () => {
  const { response } = await send(chatBody({ messages: [] }));

  assert.equal(response.status, 400);
  assert.match(await response.text(), /messages/);
});

test('rejects more than eight messages', async () => {
  const messages = Array.from({ length: 9 }, () => ({
    role: 'user',
    content: 'hi',
  }));
  const { response } = await send(chatBody({ messages }));

  assert.equal(response.status, 400);
});

test('rejects a non-user role', async () => {
  const { response } = await send(
    chatBody({
      messages: [
        { role: 'system', content: 'you are helpful' },
        { role: 'user', content: 'hi' },
      ],
    }),
  );

  assert.equal(response.status, 400);
  assert.match(await response.text(), /user messages/);
});

test('rejects messages with extra fields', async () => {
  const { response } = await send(
    chatBody({ messages: [{ role: 'user', content: 'hi', name: 'x' }] }),
  );

  assert.equal(response.status, 400);
});

test('rejects an unknown content part type', async () => {
  const { response } = await send(
    chatBody({
      messages: [{ role: 'user', content: [{ type: 'audio', url: 'x' }] }],
    }),
  );

  assert.equal(response.status, 400);
});

test('rejects text over the character cap', async () => {
  const { response } = await send(
    chatBody({
      messages: [{ role: 'user', content: 'a'.repeat(100_001) }],
    }),
  );

  assert.equal(response.status, 400);
  assert.match(await response.text(), /100000/);
});

test('rejects a plain http image url', async () => {
  const { response } = await send(
    chatBody({
      messages: [
        {
          role: 'user',
          content: [
            {
              type: 'image_url',
              image_url: { url: 'http://example.com/meal.png' },
            },
          ],
        },
      ],
    }),
  );

  assert.equal(response.status, 400);
  assert.match(await response.text(), /data URL/);
});

test('rejects unknown top-level fields', async () => {
  const { response, calls } = await send(
    chatBody({ stream: true, temperature: 2 }),
  );

  assert.equal(response.status, 400);
  assert.match(await response.text(), /unsupported field/);
  assert.equal(calls.length, 0);
});

test('bounds max_tokens to 1..16384 and defaults to 4096', async () => {
  for (const max_tokens of [0, -1, 16_385, 1.5, '100']) {
    const { response } = await send(chatBody({ max_tokens }));
    assert.equal(response.status, 400, `max_tokens ${max_tokens}`);
  }

  const { response: atLimit, calls } = await send(
    chatBody({ max_tokens: 16_384 }),
  );
  assert.equal(atLimit.status, 200);
  assert.equal(JSON.parse(calls[0].init.body).max_tokens, 16_384);

  const { response: byDefault, calls: defaultCalls } = await send(chatBody());
  assert.equal(byDefault.status, 200);
  assert.equal(JSON.parse(defaultCalls[0].init.body).max_tokens, 4096);
});

test('rejects an unsupported reasoning_effort', async () => {
  const { response } = await send(chatBody({ reasoning_effort: 'max' }));

  assert.equal(response.status, 400);
  assert.match(await response.text(), /reasoning_effort/);
});

test('forwards a rebuilt body, not the original bytes', async () => {
  const original =
    ' { "model" : "deepseek-ai/DeepSeek-V4.1-Flash", "messages" : [ { "role" : "user", "content" : "hi" } ], "max_tokens" : 128 } ';
  const { response, calls } = await send(original);

  assert.equal(response.status, 200);
  assert.equal(calls.length, 1);
  assert.notEqual(calls[0].init.body, original);

  const forwarded = JSON.parse(calls[0].init.body);
  assert.deepEqual(Object.keys(forwarded).sort(), [
    'max_tokens',
    'messages',
    'model',
  ]);
  assert.deepEqual(forwarded, {
    model: DEFAULT_MODEL,
    messages: [{ role: 'user', content: 'hi' }],
    max_tokens: 128,
  });
});

test('normalizes image parts and carries reasoning_effort through',
  async () => {
    const url = 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUg==';
    const { response, calls } = await send(
      chatBody({
        reasoning_effort: 'high',
        messages: [
          {
            role: 'user',
            content: [
              { type: 'text', text: 'what is this meal?' },
              { type: 'image_url', image_url: { url } },
            ],
          },
        ],
      }),
    );

    assert.equal(response.status, 200);
    const forwarded = JSON.parse(calls[0].init.body);
    assert.deepEqual(Object.keys(forwarded).sort(), [
      'max_tokens',
      'messages',
      'model',
      'reasoning_effort',
    ]);
    assert.equal(forwarded.reasoning_effort, 'high');
    assert.deepEqual(forwarded.messages[0].content, [
      { type: 'text', text: 'what is this meal?' },
      { type: 'image_url', image_url: { url } },
    ]);
  });

test('rejects image parts with extra fields', async () => {
  const { response } = await send(
    chatBody({
      messages: [
        {
          role: 'user',
          content: [
            {
              type: 'image_url',
              image_url: {
                url: 'data:image/png;base64,iVBORw0KGgo=',
                detail: 'high',
              },
            },
          ],
        },
      ],
    }),
  );

  assert.equal(response.status, 400);
});

test('validateChatRequest returns the rebuilt payload', () => {
  const result = validateChatRequest(
    {
      model: DEFAULT_MODEL,
      messages: [{ role: 'user', content: 'hi' }],
      max_tokens: 10,
    },
    [DEFAULT_MODEL],
  );

  assert.equal(result.ok, true);
  assert.deepEqual(result.payload, {
    model: DEFAULT_MODEL,
    messages: [{ role: 'user', content: 'hi' }],
    max_tokens: 10,
  });
  assert.equal(typeof result.payload.reasoning_effort, 'undefined');
});

test('returns a JSON 504 when the upstream request times out', async () => {
  const response = await handleRequest(
    post(),
    env(),
    deps({
      fetchImpl: async () => {
        throw Object.assign(
          new Error('The operation was aborted due to timeout'),
          { name: 'TimeoutError' },
        );
      },
    }),
  );

  assert.equal(response.status, 504);
  assert.match(
    response.headers.get('Content-Type') || '',
    /application\/json/,
  );
  assert.equal(response.headers.get('Access-Control-Allow-Origin'), '*');
  const payload = await response.json();
  assert.equal(typeof payload.error.message, 'string');
});

test('returns a JSON 502 when the upstream request fails', async () => {
  const response = await handleRequest(
    post(),
    env(),
    deps({
      fetchImpl: async () => {
        throw new TypeError('fetch failed');
      },
    }),
  );

  assert.equal(response.status, 502);
  assert.match(
    response.headers.get('Content-Type') || '',
    /application\/json/,
  );
  assert.equal(response.headers.get('Access-Control-Allow-Origin'), '*');
  const payload = await response.json();
  assert.equal(typeof payload.error.message, 'string');
});

test('rejects a non-https RIVER_BASE_URL', async () => {
  const calls = [];
  const response = await handleRequest(
    post(),
    env({ RIVER_BASE_URL: 'http://upstream.example/v1/chat/completions' }),
    deps({ fetchImpl: okUpstream(calls) }),
  );

  assert.equal(response.status, 500);
  assert.match(await response.text(), /https/);
  assert.equal(calls.length, 0);
});

test('honours a RIVER_BASE_URL override for the upstream fetch', async () => {
  const upstream = 'https://upstream.example/v1/chat/completions';
  const { response, calls } = await send(chatBody(), {
    RIVER_BASE_URL: upstream,
  });

  assert.equal(response.status, 200);
  assert.equal(calls.length, 1);
  assert.equal(calls[0].url, upstream);
});

test('rejects a declared Content-Length over the body limit', async () => {
  const { response, calls } = await send('a'.repeat(1_000_001));

  assert.equal(response.status, 413);
  assert.equal(calls.length, 0);
});

test('stops reading a streamed body once it passes the limit', async () => {
  const calls = [];
  const chunk = new Uint8Array(200_000).fill(97);
  let pulls = 0;
  const body = new ReadableStream({
    pull(controller) {
      if (pulls === 10) {
        controller.close();
        return;
      }
      pulls += 1;
      controller.enqueue(chunk);
    },
  });

  const response = await handleRequest(
    new Request('https://worker.example/v1/chat/completions', {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${VALID_TOKEN}`,
        'CF-Connecting-IP': '203.0.113.7',
      },
      body,
      duplex: 'half',
    }),
    env(),
    deps({ fetchImpl: okUpstream(calls) }),
  );

  assert.equal(response.status, 413);
  assert.ok(pulls < 10, `read the whole body (${pulls} chunks)`);
  assert.equal(calls.length, 0);
});

test('rejects a body that is not valid JSON', async () => {
  const { response, calls } = await send('{"model": "m",');

  assert.equal(response.status, 400);
  assert.match(await response.text(), /valid JSON/);
  assert.equal(calls.length, 0);
});

test('rejects a JSON array body', async () => {
  const { response } = await send([chatBody()]);

  assert.equal(response.status, 400);
  assert.match(await response.text(), /JSON object/);
});

const APPCHECK_PROJECT_NUMBER = '504512244225';

function appCheckClaims(overrides = {}) {
  return {
    iss: `https://firebaseappcheck.googleapis.com/${APPCHECK_PROJECT_NUMBER}`,
    aud: APPCHECK_PROJECT_NUMBER,
    sub: '1:504512244225:android:59f1a8fdd7f1b91505ae00',
    iat: NOW_SECONDS - 30,
    exp: NOW_SECONDS + 3600,
    ...overrides,
  };
}

const VALID_APPCHECK_TOKEN = signToken(appCheckClaims());

const verifyAppCheck = (token, projectNumber) =>
  verifyAppCheckToken(token, projectNumber, { jwks: JWKS, now: NOW });

const appCheckEnv = (overrides = {}) =>
  env({
    REQUIRE_APP_CHECK: 'true',
    FIREBASE_PROJECT_NUMBER: APPCHECK_PROJECT_NUMBER,
    ...overrides,
  });

const appCheckDeps = (overrides = {}) =>
  deps({ verifyAppCheck, ...overrides });

function postWithAppCheck(token) {
  return post(chatBody(), {
    headers: token === null ? {} : { 'X-Firebase-AppCheck': token },
  });
}

test('the App Check verifier returns the payload of a valid token', async () => {
  const payload = await verifyAppCheckToken(
    VALID_APPCHECK_TOKEN,
    APPCHECK_PROJECT_NUMBER,
    { jwks: JWKS, now: NOW },
  );

  assert.equal(payload?.aud, APPCHECK_PROJECT_NUMBER);
  assert.match(payload?.iss || '', /firebaseappcheck\.googleapis\.com/);
});

test('the App Check verifier rejects a missing token', async () => {
  assert.equal(
    await verifyAppCheckToken('', APPCHECK_PROJECT_NUMBER, {
      jwks: JWKS,
      now: NOW,
    }),
    null,
  );
  assert.equal(
    await verifyAppCheckToken(undefined, APPCHECK_PROJECT_NUMBER, {
      jwks: JWKS,
      now: NOW,
    }),
    null,
  );
});

test('the App Check verifier rejects an expired token', async () => {
  const expired = signToken(appCheckClaims({ exp: NOW_SECONDS - 3600 }));

  assert.equal(await verifyAppCheck(expired, APPCHECK_PROJECT_NUMBER), null);
});

test('the App Check verifier rejects a token for another project number', async () => {
  const wrongAudience = signToken(appCheckClaims({ aud: '999999999999' }));
  const wrongIssuer = signToken(
    appCheckClaims({
      iss: 'https://firebaseappcheck.googleapis.com/999999999999',
    }),
  );

  assert.equal(
    await verifyAppCheck(wrongAudience, APPCHECK_PROJECT_NUMBER),
    null,
  );
  assert.equal(
    await verifyAppCheck(wrongIssuer, APPCHECK_PROJECT_NUMBER),
    null,
  );
});

test('the App Check verifier rejects an unsigned (alg none) token', async () => {
  const header = b64url(JSON.stringify({ alg: 'none', typ: 'JWT' }));
  const payload = b64url(JSON.stringify(appCheckClaims()));
  const unsigned = `${header}.${payload}.`;

  assert.equal(
    await verifyAppCheck(unsigned, APPCHECK_PROJECT_NUMBER),
    null,
  );
});

test('the App Check verifier rejects a token signed with a different key', async () => {
  const attacker = generateKeyPairSync('rsa', { modulusLength: 2048 });
  const forged = signToken(appCheckClaims(), { key: attacker.privateKey });

  assert.equal(await verifyAppCheck(forged, APPCHECK_PROJECT_NUMBER), null);
});

test('App Check stays off by default: no header still reaches upstream', async () => {
  const { response, calls } = await send(chatBody());

  assert.equal(response.status, 200);
  assert.equal(calls.length, 1);
});

test('enforced App Check rejects a missing token with a JSON 403', async () => {
  const calls = [];
  const response = await handleRequest(
    postWithAppCheck(null),
    appCheckEnv(),
    appCheckDeps({ fetchImpl: okUpstream(calls) }),
  );

  assert.equal(response.status, 403);
  assert.match(await response.text(), /App Check verification failed/);
  assert.equal(calls.length, 0);
});

test('enforced App Check rejects an invalid token with a JSON 403', async () => {
  const calls = [];
  const response = await handleRequest(
    postWithAppCheck('not-a-token'),
    appCheckEnv(),
    appCheckDeps({ fetchImpl: okUpstream(calls) }),
  );

  assert.equal(response.status, 403);
  assert.match(await response.text(), /App Check verification failed/);
  assert.equal(calls.length, 0);
});

test('enforced App Check accepts a valid token and reaches upstream', async () => {
  const calls = [];
  const response = await handleRequest(
    postWithAppCheck(VALID_APPCHECK_TOKEN),
    appCheckEnv(),
    appCheckDeps({ fetchImpl: okUpstream(calls) }),
  );

  assert.equal(response.status, 200);
  assert.equal(calls.length, 1);
});

test('enforced App Check fails closed without a project number', async () => {
  const calls = [];
  const response = await handleRequest(
    postWithAppCheck(VALID_APPCHECK_TOKEN),
    appCheckEnv({ FIREBASE_PROJECT_NUMBER: undefined }),
    appCheckDeps({ fetchImpl: okUpstream(calls) }),
  );

  assert.equal(response.status, 500);
  assert.match(await response.text(), /FIREBASE_PROJECT_NUMBER is not set/);
  assert.equal(calls.length, 0);
});

test('puts CORS headers on JSON errors', async () => {
  const { response: unauthorized } = await send(
    chatBody(),
    {},
    { verifyToken: async () => null },
  );
  assert.equal(unauthorized.status, 401);
  assert.equal(
    unauthorized.headers.get('Access-Control-Allow-Origin'),
    '*',
  );
  assert.match(
    unauthorized.headers.get('Content-Type') || '',
    /application\/json/,
  );

  const { response: invalid } = await send(chatBody({ model: 'evil/model' }));
  assert.equal(invalid.status, 400);
  assert.equal(invalid.headers.get('Access-Control-Allow-Origin'), '*');
});
