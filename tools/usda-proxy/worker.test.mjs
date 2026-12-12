import assert from 'node:assert/strict';
import test from 'node:test';

import worker, { handleRequest } from './worker.js';

const SECRET = 'test-usda-secret-must-never-leak';

function fakeFetch(responseBody = { foods: [] }, status = 200) {
  const calls = [];
  const fetchImpl = async (url, init) => {
    calls.push({ url: String(url), init });
    return new Response(JSON.stringify(responseBody), {
      status,
      headers: { 'Content-Type': 'application/json' },
    });
  };
  fetchImpl.calls = calls;
  return fetchImpl;
}

function env(overrides = {}) {
  return {
    USDA_API_KEY: SECRET,
    IP_RATE_LIMITER: {
      limit: async () => ({ success: true }),
    },
    ...overrides,
  };
}

function req(path, init = {}) {
  return new Request(`https://proxy.example${path}`, {
    method: 'GET',
    headers: { 'CF-Connecting-IP': '203.0.113.7' },
    ...init,
  });
}

test('search forwards to USDA with the server-held key and allowlisted params', async () => {
  const fetchImpl = fakeFetch({ totalHits: 1, foods: [{ fdcId: 1 }] });
  const res = await handleRequest(
    req('/search?query=white%20rice&pageSize=10&pageNumber=2&dataType=Branded'),
    env(),
    { fetchImpl },
  );
  assert.equal(res.status, 200);
  assert.deepEqual(await res.json(), { totalHits: 1, foods: [{ fdcId: 1 }] });

  assert.equal(fetchImpl.calls.length, 1);
  const upstream = new URL(fetchImpl.calls[0].url);
  assert.equal(upstream.protocol, 'https:');
  assert.equal(upstream.host, 'api.nal.usda.gov');
  assert.equal(upstream.pathname, '/fdc/v1/foods/search');
  assert.equal(upstream.searchParams.get('api_key'), SECRET);
  assert.equal(upstream.searchParams.get('query'), 'white rice');
  assert.equal(upstream.searchParams.get('pageSize'), '10');
  assert.equal(upstream.searchParams.get('pageNumber'), '2');
  assert.equal(upstream.searchParams.get('dataType'), 'Branded');
});

test('food detail forwards only a numeric fdc id', async () => {
  const fetchImpl = fakeFetch({ fdcId: 12345, description: 'Rice' });
  const res = await handleRequest(req('/food/12345'), env(), { fetchImpl });
  assert.equal(res.status, 200);
  const upstream = new URL(fetchImpl.calls[0].url);
  assert.equal(upstream.pathname, '/fdc/v1/food/12345');
  assert.equal(upstream.searchParams.get('api_key'), SECRET);
});

test('root path answers a plain health check without calling upstream', async () => {
  const fetchImpl = fakeFetch();
  const res = await handleRequest(req('/'), env(), { fetchImpl });
  assert.equal(res.status, 200);
  assert.deepEqual(await res.json(), { ok: true });
  assert.equal(fetchImpl.calls.length, 0);
});

test('unknown paths and non-numeric food ids are JSON 404 with no upstream call', async () => {
  const fetchImpl = fakeFetch();
  for (const path of ['/admin', '/food/abc', '/food/1/extra', '/foods/search']) {
    const res = await handleRequest(req(path), env(), { fetchImpl });
    assert.equal(res.status, 404, path);
    const body = await res.json();
    assert.ok(body.error.message, path);
  }
  assert.equal(fetchImpl.calls.length, 0);
});

test('only GET is allowed', async () => {
  const fetchImpl = fakeFetch();
  const res = await handleRequest(
    req('/search?query=rice', { method: 'POST' }),
    env(),
    { fetchImpl },
  );
  assert.equal(res.status, 405);
  assert.equal(fetchImpl.calls.length, 0);
});

test('a client-supplied api_key or any unknown param is rejected', async () => {
  const fetchImpl = fakeFetch();
  for (const path of [
    '/search?query=rice&api_key=stolen',
    '/search?query=rice&format=json',
    '/food/42?api_key=stolen',
    '/food/42?nutrients=1',
  ]) {
    const res = await handleRequest(req(path), env(), { fetchImpl });
    assert.equal(res.status, 400, path);
  }
  assert.equal(fetchImpl.calls.length, 0);
});

test('search validates query, paging and dataType bounds', async () => {
  const fetchImpl = fakeFetch();
  for (const path of [
    '/search',
    '/search?query=',
    '/search?query=rice&pageSize=0',
    '/search?query=rice&pageSize=51',
    '/search?query=rice&pageSize=abc',
    '/search?query=rice&pageNumber=0',
    '/search?query=rice&dataType=Everything',
  ]) {
    const res = await handleRequest(req(path), env(), { fetchImpl });
    assert.equal(res.status, 400, path);
  }
  assert.equal(fetchImpl.calls.length, 0);
});

test('missing USDA_API_KEY secret is a JSON 500 that never echoes a key', async () => {
  const fetchImpl = fakeFetch();
  const res = await handleRequest(
    req('/search?query=rice'),
    env({ USDA_API_KEY: undefined }),
    { fetchImpl },
  );
  assert.equal(res.status, 500);
  const text = await res.text();
  assert.ok(!text.includes(SECRET));
  assert.ok(!text.includes('at handleRequest'));
  assert.equal(fetchImpl.calls.length, 0);
});

test('per-IP rate limiting returns 429 with Retry-After before upstream', async () => {
  const fetchImpl = fakeFetch();
  const res = await handleRequest(
    req('/search?query=rice'),
    env({
      IP_RATE_LIMITER: { limit: async () => ({ success: false }) },
    }),
    { fetchImpl },
  );
  assert.equal(res.status, 429);
  assert.equal(res.headers.get('Retry-After'), '60');
  assert.equal(fetchImpl.calls.length, 0);
});

test('upstream failure is a generic JSON 502 with no stack trace or key', async () => {
  const fetchImpl = async () => {
    throw new Error(`boom ${SECRET}`);
  };
  const res = await handleRequest(req('/search?query=rice'), env(), { fetchImpl });
  assert.equal(res.status, 502);
  const text = await res.text();
  assert.ok(!text.includes(SECRET));
  assert.ok(!text.includes('boom'));
  assert.ok(!text.includes('Error:'));
});

test('upstream error status keeps the status but replaces the body', async () => {
  const fetchImpl = fakeFetch({ error: `echo ${SECRET}` }, 503);
  const res = await handleRequest(req('/food/9'), env(), { fetchImpl });
  assert.equal(res.status, 503);
  const text = await res.text();
  assert.ok(!text.includes(SECRET));
  assert.ok(!text.includes('echo'));
});

test('default export wires fetch to handleRequest', async () => {
  const res = await worker.fetch(req('/'), env());
  assert.equal(res.status, 200);
});
