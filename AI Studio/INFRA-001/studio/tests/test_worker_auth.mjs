// Security tests for the private Studio routes of worker/worker.js (run: node test_worker_auth.mjs)
import assert from 'node:assert/strict';
import worker from './worker.mjs';
const O = 'https://kaungmyatkyawhhhhh-hub.github.io', EVIL = 'https://evil.example';
const KEY = 'r'.repeat(64);
const PW = 'correct horse battery staple test', TOK = 'github_pat_TESTONLY_not_real';
const CODE = 'ceo-code-test-0123456789';
const env = { DASHBOARD_PASSWORD: PW, PRIVATE_REPO_TOKEN: TOK, CEO_RELAY_KEY: KEY, CEO_CODE: CODE };
const gh = [], puts = new Map();
import fs from 'node:fs';
globalThis.fetch = async (url, init) => {
  gh.push({ url: String(url), auth: init && init.headers && init.headers.authorization });
  if (init && init.method === 'PUT' && /\/contents\/ceo\/[0-9a-f-]{36}\.json$/.test(String(url))) {
    const id = String(url).split('/').pop().replace('.json', ''); const dup = puts.has(id); puts.set(id, JSON.parse(init.body));
    return new Response('{}', { status: dup ? 422 : 201 });
  }
  if (String(url).includes('/contents/ai.json?ref=data')) return new Response('{"sessions":[]}', { status: 200 });
  if (String(url).endsWith('/git/ref/heads/ceo')) {
    const inm = init && init.headers && init.headers['if-none-match'];
    return inm === '"e1"' ? new Response(null, { status: 304, headers: { etag: '"e1"' } }) : new Response('{"object":{"sha":"abc123"}}', { status: 200, headers: { etag: '"e1"' } });
  }
  if (String(url).includes('/contents/arc.json?ref=live')) {
    const inm = init && init.headers && init.headers['if-none-match'];
    return inm === '"a1"' ? new Response(null, { status: 304, headers: { etag: '"a1"' } }) : new Response('{"employees":[],"src":"live"}', { status: 200, headers: { etag: '"a1"' } });
  }
  if (String(url).includes('/contents/shots/0123456789abcdef.jpg')) return new Response(new Uint8Array([255, 216, 255]), { status: 200 });
  return new Response('nf', { status: 404 });
};
const req = (path, { method = 'GET', origin = O, token, body, ip = '1.1.1.1' } = {}) => {
  const h = { 'cf-connecting-ip': ip };
  if (origin) h.origin = origin;
  if (token) h.authorization = `Bearer ${token}`;
  if (body !== undefined) h['content-type'] = 'application/json';
  return worker.fetch(new Request(`https://w.example${path}`, { method, headers: h, body: body === undefined ? undefined : JSON.stringify(body) }), env);
};
const login = (pw, o) => req('/auth/login', { method: 'POST', body: { password: pw }, ...o });
const ceoLogin = (o) => req('/auth/login', { method: 'POST', body: { password: PW, ceo_code: CODE }, ...o });
let n = 0; const t = async (name, f) => { await f(); n++; console.log('PASS', name); };

await t('no secrets configured -> 503, nothing served', async () => {
  const r = await worker.fetch(new Request('https://w.example/private/ai.json', { headers: { origin: O } }), {});
  assert.equal(r.status, 503);
});
await t('unauthenticated data and image requests -> 401', async () => {
  for (const p of ['/private/ai.json', '/private/arc.json', '/private/shots/0123456789abcdef.jpg']) {
    const r = await req(p); assert.equal(r.status, 401); assert.equal(r.headers.get('cache-control'), 'no-store');
  }
  assert.equal(gh.length, 0, 'GitHub never contacted without a session');
});
await t('wrong password -> 401, no token', async () => {
  const r = await login('nope', { ip: '2.2.2.2' }); assert.equal(r.status, 401); assert.ok(!(await r.text()).includes('token'));
});
await t('rate limit: 5 wrong then 429, even with the right password', async () => {
  for (let i = 0; i < 4; i++) assert.equal((await login('x', { ip: '2.2.2.2' })).status, 401);
  assert.equal((await login(PW, { ip: '2.2.2.2' })).status, 429);
});
await t('login refused without Origin or from another site', async () => {
  assert.equal((await login(PW, { origin: null, ip: '3.3.3.3' })).status, 403);
  assert.equal((await login(PW, { origin: EVIL, ip: '3.3.3.3' })).status, 403);
});
let token;
await t('right password -> session token; response holds no secret', async () => {
  const r = await login(PW, { ip: '4.4.4.4' }); assert.equal(r.status, 200);
  const txt = await r.text(); assert.ok(!txt.includes(PW) && !txt.includes(TOK));
  const j = JSON.parse(txt); token = j.token; assert.ok(j.exp - Date.now() <= 4 * 3600e3 + 1000);
  assert.equal(r.headers.get('access-control-allow-origin'), O); assert.equal(r.headers.get('cache-control'), 'no-store');
});
await t('authenticated data and image requests work; token sent only to GitHub', async () => {
  const a = await req('/private/ai.json', { token }); assert.equal(a.status, 200); assert.equal(a.headers.get('content-type'), 'application/json');
  assert.equal(a.headers.get('cache-control'), 'no-store'); assert.equal(a.headers.get('access-control-allow-origin'), O);
  const i = await req('/private/shots/0123456789abcdef.jpg', { token }); assert.equal(i.status, 200); assert.equal(i.headers.get('content-type'), 'image/jpeg');
  assert.ok(gh.every((g) => g.url.startsWith('https://api.github.com/repos/kaungmyatkyawhhhhh-hub/roblox-dashboard-private/contents/') && g.auth === `Bearer ${TOK}`));
});
await t('wrong-origin data request -> 403 even with a valid token; no CORS header for others', async () => {
  const r = await req('/private/ai.json', { token, origin: EVIL }); assert.equal(r.status, 403); assert.equal(r.headers.get('access-control-allow-origin'), null);
  const p = await req('/private/ai.json', { method: 'OPTIONS', origin: EVIL }); assert.equal(p.status, 403);
  const ok = await req('/private/ai.json', { method: 'OPTIONS' }); assert.equal(ok.status, 204); assert.equal(ok.headers.get('access-control-allow-origin'), O);
});
await t('tampered / forged tokens -> 401', async () => {
  const [p, s] = token.split('.');
  const later = Buffer.from(JSON.stringify({ exp: Date.now() + 1e12, n: 'x' })).toString('base64url');
  for (const bad of [`${p}.${s.slice(0, -2)}AA`, `${later}.${s}`, 'abc', `${p}.`, token + 'x']) assert.equal((await req('/private/ai.json', { token: bad })).status, 401, bad);
});
await t('only whitelisted paths: traversal and other files -> 404', async () => {
  for (const p of ['/private/../worker.js', '/private/shots/../../x.json', '/private/README.md', '/private/shots/ZZ.jpg', '/private/ai.json/x', '/private/%2e%2e/ai.json'])
    assert.equal((await req(p, { token })).status, 404, p);
});
await t('session expiry -> 401', async () => {
  const real = Date.now; Date.now = () => real() + 4 * 3600e3 + 5000;
  try { assert.equal((await req('/private/ai.json', { token })).status, 401); } finally { Date.now = real; }
});
await t('logout revokes the session', async () => {
  const j = await (await login(PW, { ip: '5.5.5.5' })).json();
  assert.equal((await req('/private/ai.json', { token: j.token })).status, 200);
  assert.equal((await req('/auth/logout', { method: 'POST', token: j.token })).status, 200);
  assert.equal((await req('/private/ai.json', { token: j.token })).status, 401);
});
await t('changing the password signs everyone out', async () => {
  const j = await (await login(PW, { ip: '6.6.6.6' })).json();
  const r = await worker.fetch(new Request('https://w.example/private/ai.json', { headers: { origin: O, authorization: `Bearer ${j.token}` } }), { ...env, DASHBOARD_PASSWORD: 'new pass' });
  assert.equal(r.status, 401);
});
await t('private responses are sandboxed and not sniffable', async () => {
  const r = await req('/private/ai.json', { token: (await (await login(PW, { ip: '7.7.7.7' })).json()).token });
  assert.match(r.headers.get('content-security-policy'), /default-src 'none'; sandbox/); assert.equal(r.headers.get('x-content-type-options'), 'nosniff');
});
const send = (tok, body, o = {}) => req('/ceo/send', { method: 'POST', token: tok, body, ...o });
const uuid = () => crypto.randomUUID();
await t('CEO send: needs a session, the relay key, and this origin', async () => {
  assert.equal((await send(null, { client_id: uuid(), to: 'CL-001', body: 'x' })).status, 401);
  const tk = (await (await ceoLogin({ ip: '8.8.8.8' })).json()).token;
  const r = await worker.fetch(new Request('https://w.example/ceo/send', { method: 'POST', headers: { origin: O, authorization: `Bearer ${tk}`, 'content-type': 'application/json' }, body: JSON.stringify({ client_id: uuid(), to: 'CL-001', body: 'x' }) }), { ...env, CEO_RELAY_KEY: '' });
  assert.equal(r.status, 503);
  assert.equal((await send(tk, { client_id: uuid(), to: 'CL-001', body: 'x' }, { origin: EVIL })).status, 403);
});
await t('CEO send: create-only write, signed record, same id twice = duplicate (no second message)', async () => {
  const tk = (await (await ceoLogin({ ip: '9.9.9.9' })).json()).token;
  const id = uuid(), msg = { client_id: id, to: 'CL-003', kind: 'task', subject: 'Price check\nInjected: header', body: 'Review the shop prices. <script>x</script>' };
  const a = await (await send(tk, msg)).json(); assert.equal(a.status, 'queued'); assert.match(a.msg_id, /^CEO-\d{8}-[0-9a-f]{8}$/);
  const put = puts.get(id); assert.equal(put.branch, 'ceo'); assert.equal(put.sha, undefined, 'never overwrites');
  const rec = JSON.parse(Buffer.from(put.content, 'base64').toString('utf8'));
  assert.equal(rec.subject.includes('\n'), false); assert.ok(rec.sig && rec.to === 'CL-003' && rec.kind === 'task');
  fs.writeFileSync('ceo_record_fixture.json', JSON.stringify({ key: KEY, rec }));
  const b = await (await send(tk, msg)).json(); assert.equal(b.status, 'duplicate'); assert.equal(b.msg_id, a.msg_id);
});
await t('CEO send: validation (one owner per task, sizes, ids)', async () => {
  const tk = (await (await ceoLogin({ ip: '10.0.0.1' })).json()).token;
  for (const bad of [{ to: 'ALL', kind: 'task', body: 'x' }, { to: 'CL-009', body: 'x' }, { to: 'GPT-001', kind: 'task', body: 'x' }, { to: 'CL-001', body: '' }, { to: 'CL-001', body: 'x'.repeat(8001) }])
    assert.equal((await send(tk, { client_id: uuid(), ...bad })).status, 400, JSON.stringify(bad).slice(0, 60));
  assert.equal((await send(tk, { client_id: '../../x', to: 'CL-001', body: 'x' })).status, 400);
  assert.equal((await send(tk, { client_id: uuid(), to: 'ALL', kind: 'message', body: 'hello all' })).status, 200);
});
await t('CEO capability: viewers (password only) can read but never send; wrong code = failed login', async () => {
  const v = await (await login(PW, { ip: '11.0.0.1' })).json(); assert.equal(v.ceo, false);
  assert.equal((await req('/private/ai.json', { token: v.token })).status, 200, 'viewer can read');
  const r = await send(v.token, { client_id: uuid(), to: 'CL-001', body: 'x' }); assert.equal(r.status, 403);
  assert.equal(puts.size, [...puts.keys()].length); const before = puts.size;
  assert.equal((await req('/auth/login', { method: 'POST', body: { password: PW, ceo_code: 'wrong-code-wrong-code' }, ip: '11.0.0.2' })).status, 401);
  assert.equal((await req('/auth/login', { method: 'POST', body: { password: 'nope', ceo_code: CODE }, ip: '11.0.0.3' })).status, 401);
  const c = await (await ceoLogin({ ip: '11.0.0.4' })).json(); assert.equal(c.ceo, true);
  assert.equal((await send(c.token, { client_id: uuid(), to: 'CL-001', body: 'x' })).status, 200);
  assert.equal(puts.size, before + 1, 'only the CEO send was written');
  // a viewer can't forge the capability: editing the payload breaks the signature
  const [p, sig] = v.token.split('.'); const forged = Buffer.from(JSON.stringify({ ...JSON.parse(Buffer.from(p, 'base64url')), ceo: true })).toString('base64url');
  assert.equal((await send(`${forged}.${sig}`, { client_id: uuid(), to: 'CL-001', body: 'x' })).status, 401);
  // no CEO_CODE configured on the worker: nobody gets the capability
  const r2 = await worker.fetch(new Request('https://w.example/auth/login', { method: 'POST', headers: { origin: O, 'content-type': 'application/json', 'cf-connecting-ip': '11.0.0.5' }, body: JSON.stringify({ password: PW, ceo_code: CODE }) }), { ...env, CEO_CODE: '' });
  assert.equal(r2.status, 401);
});
import crypto from 'node:crypto';
const head = (ts, key = KEY, extra = {}) => worker.fetch(new Request('https://w.example/relay/head', { headers: { 'x-relay-ts': String(ts),
  'x-relay-sig': crypto.createHmac('sha256', key).update(`relay-head\n${ts}`).digest('base64url'), ...extra } }), env);
await t('relay head: only the PC (relay key, fresh time) learns the ceo head; unchanged = 304', async () => {
  const r = await head(Date.now()); assert.equal(r.status, 200); assert.deepEqual(await r.json(), { sha: 'abc123' }); assert.equal(r.headers.get('etag'), '"e1"');
  assert.equal((await head(Date.now(), KEY, { 'if-none-match': '"e1"' })).status, 304);
  assert.equal((await head(Date.now(), 'x'.repeat(64))).status, 403, 'wrong key');
  assert.equal((await head(Date.now() - 600000)).status, 403, 'replayed old request');
  assert.equal((await worker.fetch(new Request('https://w.example/relay/head'), env)).status, 403, 'unsigned');
  const v = await (await login(PW, { ip: '12.0.0.1' })).json();
  assert.equal((await req('/relay/head', { token: v.token })).status, 403, 'a site session is not the PC');
});
await t('chat files: from the live branch first, conditional 304 passes through, still needs a session', async () => {
  const v = await (await login(PW, { ip: '12.0.0.2' })).json();
  assert.equal((await req('/private/arc.json')).status, 401);
  const r = await req('/private/arc.json', { token: v.token }); assert.equal(r.status, 200); assert.equal((await r.json()).src, 'live');
  assert.equal(r.headers.get('access-control-expose-headers'), 'etag');
  const r2 = await worker.fetch(new Request('https://w.example/private/arc.json', { headers: { origin: O, authorization: `Bearer ${v.token}`, 'if-none-match': '"a1"' } }), env);
  assert.equal(r2.status, 304);
});
console.log(`\n${n} worker security tests passed`);
