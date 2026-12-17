'use strict';
const fs = require('fs');
const path = require('path');

const args = process.argv.slice(2);
const getAll = (flag) => {
  const out = [];
  for (let i = 0; i < args.length; i++) if (args[i] === flag && i + 1 < args.length) out.push(args[++i]);
  return out;
};
const agent = getAll('--agent')[0];
const status = getAll('--status')[0] || 'working';
const task = getAll('--task')[0] || '';
if (!agent) { console.error('--agent is required'); process.exit(1); }

const stateDir = path.join(__dirname, 'state');
fs.mkdirSync(stateDir, { recursive: true });
const file = path.join(stateDir, `${agent}.json`);
let prev = { agent, status: 'idle', task: '', completed: [], files: [], logs: [] };
try { prev = JSON.parse(fs.readFileSync(file, 'utf8')); } catch {}

const completed = new Set(prev.completed || []);
for (const d of getAll('--done')) completed.add(d);
const files = new Set(prev.files || []);
for (const f of getAll('--file')) files.add(f);

const ts = new Date().toISOString().slice(11, 19);
const logs = [...(prev.logs || []), `[${ts}] ${status}${task ? ': ' + task : ''}`].slice(-8);

fs.writeFileSync(file, JSON.stringify({
  agent, status, task, updatedAt: new Date().toISOString(),
  completed: [...completed], files: [...files], logs
}, null, 2) + '\n');
