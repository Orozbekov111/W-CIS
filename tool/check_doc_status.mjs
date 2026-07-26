#!/usr/bin/env node
// Страж жизненного цикла документов (ADR-015, docs/constitution/docs-rules.md §2):
// у каждого *.md — YAML-фронтматтер со status из {active,draft,historical,superseded};
// superseded без superseded_by — ошибка; active с verified старше 90 дней — предупреждение (не fail).
// Шаблоны .github/ и конфигурация агентов .claude/ (свой фронтматтер name/tools) — не документы
// системы, исключены. Использование: node tool/check_doc_status.mjs
import { readFileSync, readdirSync } from 'node:fs';
import { join, relative, sep } from 'node:path';

const root = new URL('..', import.meta.url).pathname;
const SKIP_DIRS = new Set(['.git', '.dart_tool', 'build', 'node_modules', '.fvm', '.github', '.claude']);
const STATUSES = new Set(['active', 'draft', 'historical', 'superseded']);
const STALE_DAYS = 90;

const mdFiles = [];
(function walk(dir) {
  for (const e of readdirSync(dir, { withFileTypes: true })) {
    if (e.isDirectory()) { if (!SKIP_DIRS.has(e.name)) walk(join(dir, e.name)); }
    else if (e.name.endsWith('.md')) mdFiles.push(join(dir, e.name));
  }
})(root);

const fails = [], warns = [];
for (const file of mdFiles) {
  const rel = relative(root, file);
  if (rel.split(sep)[0] === '.github') continue; // страховка от symlink-обхода
  const text = readFileSync(file, 'utf8');
  const m = text.match(/^---\n([\s\S]*?)\n---\n/);
  if (!m) { fails.push(`${rel}: нет YAML-фронтматтера (документ без статуса не существует)`); continue; }
  const fm = Object.fromEntries(
    m[1].split('\n')
      .filter(l => l.includes(':'))
      .map(l => [l.slice(0, l.indexOf(':')).trim(), l.slice(l.indexOf(':') + 1).trim()])
  );
  if (!STATUSES.has(fm.status)) { fails.push(`${rel}: status «${fm.status ?? '—'}» не из {${[...STATUSES]}}`); continue; }
  if (fm.status === 'superseded' && !fm.superseded_by) fails.push(`${rel}: superseded без superseded_by`);
  if (!/^\d{4}-\d{2}-\d{2}$/.test(fm.verified ?? '')) { fails.push(`${rel}: verified отсутствует или не YYYY-MM-DD`); continue; }
  if (fm.status === 'active') {
    const age = (Date.now() - new Date(fm.verified).getTime()) / 86400000;
    if (age > STALE_DAYS) warns.push(`${rel}: active, но verified ${fm.verified} старше ${STALE_DAYS} дней — пересверь`);
  }
}

console.log(`md-документов: ${mdFiles.length}`);
warns.forEach(w => console.warn('WARN ' + w));
if (fails.length) { console.error('FAIL — жизненный цикл документов:'); fails.forEach(f => console.error('  ' + f)); }
else console.log(`фронтматтер: OK${warns.length ? ` (предупреждений: ${warns.length})` : ''}`);
process.exit(fails.length ? 1 : 0);
