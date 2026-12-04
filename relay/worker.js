// Relay de relatórios do kit (Cloudflare Worker).
// O iniciador do kit manda o relatório para cá; a chave do GitHub fica só aqui (secret GITHUB_TOKEN),
// nunca no zip. Antes de abrir a issue, o relay confere o formato e limita envios por IP e por dia.
//
// POST /report  {"title": "...", "body": "..."}  ->  201 {"number": 12, "html_url": "..."}

const REPO = 'murilomattioli/openblops-kit';
const MAX_BYTES = 160 * 1024; // o kit corta o corpo em 40 mil caracteres; o JSON do PowerShell escapa < > e & em \u003c etc.
const PER_IP_HOUR = 3;
const PER_IP_DAY = 8;
const GLOBAL_DAY = 60;
const MARKER = 'Sent by the kit launcher.';

const json = (status, data) =>
  new Response(JSON.stringify(data), { status, headers: { 'content-type': 'application/json; charset=utf-8' } });

async function bump(kv, key, limit, ttl) {
  // Contador simples no KV. Não é atômico, mas basta para segurar abuso.
  const n = parseInt((await kv.get(key)) || '0', 10);
  if (n >= limit) return false;
  await kv.put(key, String(n + 1), { expirationTtl: ttl });
  return true;
}

function clean(text) {
  // Sem menções (@pessoa) nem referências a outras issues, para ninguém ser notificado por um relatório.
  return text.replace(/@/g, '@​').replace(/(^|\s)#(\d)/g, '$1#​$2');
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    if (url.pathname === '/' && request.method === 'GET') return json(200, { ok: true });
    if (url.pathname !== '/report') return json(404, { error: 'not found' });
    if (request.method !== 'POST') return json(405, { error: 'method not allowed' });
    const ua = request.headers.get('user-agent') || '';
    if (!ua.startsWith('openblops-kit') && !ua.startsWith('bo1-splitscreen-kit')) return json(403, { error: 'forbidden' });

    const raw = await request.text();
    if (raw.length > MAX_BYTES) return json(413, { error: 'too large' });
    let data;
    try { data = JSON.parse(raw); } catch { return json(400, { error: 'invalid json' }); }
    const title = typeof data.title === 'string' ? data.title.trim() : '';
    const body = typeof data.body === 'string' ? data.body : '';
    if (!title || title.length > 120 || !body.includes('Automatic summary') || !body.includes(MARKER)) {
      return json(400, { error: 'not a kit report' });
    }

    const ip = request.headers.get('cf-connecting-ip') || 'unknown';
    const hour = new Date().toISOString().slice(0, 13);
    const day = hour.slice(0, 10);
    if (!(await bump(env.LIMITS, `ip:${ip}:${hour}`, PER_IP_HOUR, 3700)) ||
        !(await bump(env.LIMITS, `ip:${ip}:${day}`, PER_IP_DAY, 90000)) ||
        !(await bump(env.LIMITS, `all:${day}`, GLOBAL_DAY, 90000))) {
      return json(429, { error: 'rate limited' });
    }

    const gh = await fetch(`https://api.github.com/repos/${REPO}/issues`, {
      method: 'POST',
      headers: {
        authorization: `Bearer ${env.GITHUB_TOKEN}`,
        accept: 'application/vnd.github+json',
        'user-agent': 'openblops-kit-relay',
        'content-type': 'application/json',
      },
      body: JSON.stringify({ title: clean(title), body: clean(body), labels: ['crash', 'auto-report'] }),
    });
    if (!gh.ok) return json(502, { error: `github ${gh.status}` });
    const issue = await gh.json();
    return json(201, { number: issue.number, html_url: issue.html_url });
  },
};
