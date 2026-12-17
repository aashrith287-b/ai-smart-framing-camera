'use strict';
const http = require('http');
const fs = require('fs');
const path = require('path');

const PORT = Number(process.env.PORT) || 3333;
const root = __dirname;
const stateDir = path.join(root, 'state');

function readJson(p, fallback) {
  try { return JSON.parse(fs.readFileSync(p, 'utf8')); } catch { return fallback; }
}

function buildState() {
  const plan = readJson(path.join(root, 'plan.json'), { phase: 'FrameLab', agents: {} });
  const ids = new Set(Object.keys(plan.agents || {}));
  try {
    for (const f of fs.readdirSync(stateDir)) if (f.endsWith('.json')) ids.add(f.slice(0, -5));
  } catch {}
  const agents = [...ids].map((id) => {
    const checklist = (plan.agents && plan.agents[id]) || [];
    const cur = readJson(path.join(stateDir, `${id}.json`), {});
    const completed = (cur.completed || []).filter((x) => !checklist.length || checklist.includes(x));
    return {
      id,
      status: cur.status || 'idle',
      task: cur.task || '',
      done: completed.length,
      total: checklist.length,
      filesCount: (cur.files || []).length,
      logs: (cur.logs || []).slice(-8),
      updatedAt: cur.updatedAt || null
    };
  });
  return { phase: plan.phase || 'FrameLab', agents };
}

http.createServer((req, res) => {
  if (req.url === '/state') {
    res.writeHead(200, { 'Content-Type': 'application/json', 'Cache-Control': 'no-store' });
    return res.end(JSON.stringify(buildState()));
  }
  const html = fs.readFileSync(path.join(root, 'index.html'));
  res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' });
  res.end(html);
}).listen(PORT, '127.0.0.1', () => {
  console.log(`Liveboard listening on http://localhost:${PORT}`);
});
