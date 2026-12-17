// Local test harness: page on :8790, the real worker code on :8791 (GitHub mocked from fixtures/).
import http from 'node:http'; import fs from 'node:fs'; import path from 'node:path';
import worker from './worker.mjs';
const T = path.dirname(new URL(import.meta.url).pathname).replace(/^\/([A-Z]:)/, '$1');
const PAGE = process.argv[2];
const realFetch = globalThis.fetch;
globalThis.fetch = async (url, init) => {
  const m = /api\.github\.com\/repos\/kaungmyatkyawhhhhh-hub\/roblox-dashboard-private\/contents\/(.+)\?ref=data$/.exec(String(url));
  if (m) { const f = path.join(T, 'fx', m[1]); return fs.existsSync(f) ? new Response(fs.readFileSync(f)) : new Response('nf', { status: 404 }); }
  if (init && init.method === 'PUT') { const id = String(url).split('/').pop(); const f = path.join(T, 'fx', 'put-' + id); if (fs.existsSync(f)) return new Response('{}', { status: 422 }); fs.writeFileSync(f, init.body); return new Response('{}', { status: 201 }); }
  return realFetch(url, init);
};
const env = { DASHBOARD_PASSWORD: fs.readFileSync(path.join(T, 'test_password.txt'), 'utf8').trim(), PRIVATE_REPO_TOKEN: 'github_pat_LOCALTEST', CEO_RELAY_KEY: 'r'.repeat(64), CEO_CODE: 'local-ceo-code-0123456789', TEST_ORIGIN: 'http://localhost:8790' };
http.createServer(async (req, res) => {
  const body = ['GET', 'HEAD', 'OPTIONS'].includes(req.method) ? undefined : await new Promise((r) => { let b = ''; req.on('data', (c) => (b += c)); req.on('end', () => r(b)); });
  const h = { ...req.headers, 'cf-connecting-ip': req.socket.remoteAddress };
  const r = await worker.fetch(new Request(`http://localhost:8791${req.url}`, { method: req.method, headers: h, body }), env);
  res.writeHead(r.status, Object.fromEntries(r.headers)); res.end(Buffer.from(await r.arrayBuffer()));
}).listen(8791, '127.0.0.1');
http.createServer((req, res) => {
  const u = req.url.split('?')[0];
  const f = u === '/' ? path.join(PAGE, 'index.html') : u === '/data.json' ? path.join(T, 'fx', 'data.json') : null;
  if (!f || !fs.existsSync(f)) { res.writeHead(404); return res.end(); }
  res.writeHead(200, { 'content-type': f.endsWith('.html') ? 'text/html' : 'application/json', 'cache-control': 'no-store' }); res.end(fs.readFileSync(f));
}).listen(8790, '127.0.0.1');
console.log('serving');
