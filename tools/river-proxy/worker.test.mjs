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
