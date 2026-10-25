import assert from 'node:assert/strict';
import test from 'node:test';

import worker from './worker.js';

const env = (overrides = {}) => ({
  PROXY_TOKEN: 'client-token',
  RIVER_API_KEY: 'server-key',
  ...overrides,
});

const post = (token) =>
  new Request('https://worker.example/v1/chat/completions', {
    method: 'POST',
    headers:
      token === undefined ? {} : { Authorization: `Bearer ${token}` },
    body: JSON.stringify({ model: 'm', messages: [] }),
  });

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

const postFrom = (ip, token = 'client-token') =>
  new Request('https://worker.example/v1/chat/completions', {
    method: 'POST',
    headers: {
      Authorization: `Bearer ${token}`,
      'CF-Connecting-IP': ip,
    },
    body: JSON.stringify({ model: 'm', messages: [] }),
  });

test('returns a JSON 429 when the rate limiter rejects the caller',
  async () => {
    const keys = [];
    const limiter = {
      limit: async ({ key }) => {
        keys.push(key);
        return { success: false };
      },
    };

    const response = await worker.fetch(
      postFrom('203.0.113.7'),
      env({ RATE_LIMITER: limiter }),
    );

    assert.equal(response.status, 429);
    assert.equal(response.headers.get('Retry-After'), '60');
    assert.equal(response.headers.get('Access-Control-Allow-Origin'), '*');
    assert.match(await response.text(), /Too many requests/);
    assert.deepEqual(keys, ['river:203.0.113.7']);
  });

test('passes the caller through when the rate limiter allows it',
  async (t) => {
    t.mock.method(globalThis, 'fetch', async () =>
      new Response('{"ok":true}', {
        status: 200,
        headers: { 'Content-Type': 'application/json' },
      }));
    const keys = [];
    const limiter = {
      limit: async ({ key }) => {
        keys.push(key);
        return { success: true };
      },
    };

    const response = await worker.fetch(
      postFrom('203.0.113.7'),
      env({ RATE_LIMITER: limiter }),
    );

    assert.equal(response.status, 200);
    assert.deepEqual(keys, ['river:203.0.113.7']);
  });

test('fails closed when PROXY_TOKEN is not configured', async () => {
  const response = await worker.fetch(
    post('client-token'),
    env({ PROXY_TOKEN: undefined }),
  );

  assert.equal(response.status, 500);
  assert.match(await response.text(), /PROXY_TOKEN is not set/);
});

test('rejects a request without a client token', async () => {
  const response = await worker.fetch(post(), env());

  assert.equal(response.status, 401);
});

test('rejects a wrong client token', async () => {
  const response = await worker.fetch(post('not-the-token'), env());

  assert.equal(response.status, 401);
});

test('fails closed when RIVER_API_KEY is not configured', async () => {
  const response = await worker.fetch(
    post('client-token'),
    env({ RIVER_API_KEY: undefined }),
  );

  assert.equal(response.status, 500);
  assert.match(await response.text(), /RIVER_API_KEY is not set/);
});

test('forwards the body with the server key and returns the upstream reply',
  async (t) => {
    const calls = [];
    t.mock.method(globalThis, 'fetch', async (url, init) => {
      calls.push({ url, init });
      return new Response('{"ok":true}', {
        status: 200,
        headers: { 'Content-Type': 'application/json' },
      });
    });

    const response = await worker.fetch(post('client-token'), env());

    assert.equal(response.status, 200);
    assert.equal(calls.length, 1);
    assert.equal(calls[0].url, 'https://api.river.ai/v1/chat/completions');
    assert.equal(calls[0].init.method, 'POST');
    assert.equal(calls[0].init.headers.Authorization, 'Bearer server-key');
    assert.equal(
      calls[0].init.body,
      JSON.stringify({ model: 'm', messages: [] }),
    );
    assert.equal(await response.text(), '{"ok":true}');
  });

test('honours RIVER_BASE_URL when it is set', async (t) => {
  const calls = [];
  t.mock.method(globalThis, 'fetch', async (url) => {
    calls.push(url);
    return new Response('{}', {
      status: 200,
      headers: { 'Content-Type': 'application/json' },
    });
  });

  await worker.fetch(
    post('client-token'),
    env({ RIVER_BASE_URL: 'https://upstream.example/v1/chat/completions' }),
  );

  assert.equal(calls[0], 'https://upstream.example/v1/chat/completions');
});

test('returns a JSON 504 when the upstream request times out', async (t) => {
  t.mock.method(globalThis, 'fetch', async () => {
    throw Object.assign(new Error('The operation was aborted due to timeout'), {
      name: 'TimeoutError',
    });
  });

  const response = await worker.fetch(post('client-token'), env());

  assert.equal(response.status, 504);
  assert.match(
    response.headers.get('Content-Type') || '',
    /application\/json/,
  );
  assert.equal(response.headers.get('Access-Control-Allow-Origin'), '*');
  const payload = await response.json();
  assert.equal(typeof payload.error.message, 'string');
});

test('returns a JSON 502 when the upstream request fails', async (t) => {
  t.mock.method(globalThis, 'fetch', async () => {
    throw new TypeError('fetch failed');
  });

  const response = await worker.fetch(post('client-token'), env());

  assert.equal(response.status, 502);
  assert.match(
    response.headers.get('Content-Type') || '',
    /application\/json/,
  );
  assert.equal(response.headers.get('Access-Control-Allow-Origin'), '*');
  const payload = await response.json();
  assert.equal(typeof payload.error.message, 'string');
});

test('stops reading a chunked body once it passes the limit', async (t) => {
  const fetchMock = t.mock.method(globalThis, 'fetch', async () =>
    new Response('{}', { status: 200 }),
  );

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

  const response = await worker.fetch(
    new Request('https://worker.example/v1/chat/completions', {
      method: 'POST',
      headers: { Authorization: 'Bearer client-token' },
      body,
      duplex: 'half',
    }),
    env(),
  );

  assert.equal(response.status, 413);
  assert.ok(pulls < 10, `read the whole body (${pulls} chunks)`);
  assert.equal(fetchMock.mock.calls.length, 0);
});

test('rejects a declared Content-Length over the body limit', async (t) => {
  const fetchMock = t.mock.method(globalThis, 'fetch', async () =>
    new Response('{}', { status: 200 }),
  );

  const response = await worker.fetch(
    new Request('https://worker.example/v1/chat/completions', {
      method: 'POST',
      headers: { Authorization: 'Bearer client-token' },
      body: 'a'.repeat(1_000_001),
    }),
    env(),
  );

  assert.equal(response.status, 413);
  assert.equal(fetchMock.mock.calls.length, 0);
});

test('rejects a streamed body that exceeds the limit without a length header',
  async (t) => {
    const fetchMock = t.mock.method(globalThis, 'fetch', async () =>
      new Response('{}', { status: 200 }),
    );

    // 600k chars of a 2-byte UTF-8 character = 1.2 MB with no Content-Length.
    const chunk = new TextEncoder().encode('é'.repeat(600_000));
    const body = new ReadableStream({
      start(controller) {
        controller.enqueue(chunk);
        controller.close();
      },
    });

    const response = await worker.fetch(
      new Request('https://worker.example/v1/chat/completions', {
        method: 'POST',
        headers: { Authorization: 'Bearer client-token' },
        body,
        duplex: 'half',
      }),
      env(),
    );

    assert.equal(response.status, 413);
    assert.equal(fetchMock.mock.calls.length, 0);
  });

test('rejects a body that is not valid JSON', async (t) => {
  const fetchMock = t.mock.method(globalThis, 'fetch', async () =>
    new Response('{}', { status: 200 }),
  );

  const response = await worker.fetch(
    new Request('https://worker.example/v1/chat/completions', {
      method: 'POST',
      headers: { Authorization: 'Bearer client-token' },
      body: '{"model": "m",',
    }),
    env(),
  );

  assert.equal(response.status, 400);
  assert.match(await response.text(), /valid JSON/);
  assert.equal(fetchMock.mock.calls.length, 0);
});

test('rejects max_tokens above the allowed ceiling', async (t) => {
  const fetchMock = t.mock.method(globalThis, 'fetch', async () =>
    new Response('{}', { status: 200 }),
  );

  const response = await worker.fetch(
    new Request('https://worker.example/v1/chat/completions', {
      method: 'POST',
      headers: { Authorization: 'Bearer client-token' },
      body: JSON.stringify({
        model: 'm',
        messages: [],
        max_tokens: 32769,
      }),
    }),
    env(),
  );

  assert.equal(response.status, 400);
  assert.match(await response.text(), /max_tokens/);
  assert.equal(fetchMock.mock.calls.length, 0);
});

test('rejects a non-https RIVER_BASE_URL', async (t) => {
  const fetchMock = t.mock.method(globalThis, 'fetch', async () =>
    new Response('{}', { status: 200 }),
  );

  const response = await worker.fetch(
    post('client-token'),
    env({ RIVER_BASE_URL: 'http://upstream.example/v1/chat/completions' }),
  );

  assert.equal(response.status, 500);
  assert.match(await response.text(), /https/);
  assert.equal(fetchMock.mock.calls.length, 0);
});

test('forwards the exact original body byte-for-byte on a normal request',
  async (t) => {
    const calls = [];
    t.mock.method(globalThis, 'fetch', async (url, init) => {
      calls.push({ url, init });
      return new Response('{"ok":true}', {
        status: 200,
        headers: { 'Content-Type': 'application/json' },
      });
    });

    const originalBody = ' { "model" : "m", "messages" : [], "max_tokens" : 128 } ';
    const response = await worker.fetch(
      new Request('https://worker.example/v1/chat/completions', {
        method: 'POST',
        headers: { Authorization: 'Bearer client-token' },
        body: originalBody,
      }),
      env(),
    );

    assert.equal(response.status, 200);
    assert.equal(calls.length, 1);
    assert.equal(calls[0].init.body, originalBody);
    assert.ok(calls[0].init.signal instanceof AbortSignal);
    assert.equal(await response.text(), '{"ok":true}');
  });
