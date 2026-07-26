#!/usr/bin/env node
// Страж «атлас ↔ диск» (ADR-015, docs/constitution/docs-rules.md §5) — двусторонняя сверка:
//   1) каждый резолвимый узел d/f атласа обязан существовать на диске (учитывая, что дерево атласа
//      опускает служебные lib/ и lib/src/ — кандидаты пути пробуются с этими вставками);
//   2) каждый член workspace корневого pubspec.yaml обязан иметь узел атласа с именем своего каталога.
// Пропускаются: узлы t:'x' (сквозные документы), узлы-сборники с '·'/пробелом в имени,
// id из tool/atlas_fs_whitelist.json. Использование: node tool/check_atlas_vs_fs.mjs
import { readFileSync, existsSync } from 'node:fs';
import { join } from 'node:path';
import vm from 'node:vm';

const root = new URL('..', import.meta.url).pathname;
const html = readFileSync(join(root, 'architecture_atlas.html'), 'utf8');
const whitelist = JSON.parse(readFileSync(join(root, 'tool/atlas_fs_whitelist.json'), 'utf8'));
const skipIds = new Set(whitelist.skipNodes ?? []);

const script = html.split('\n<script>\n')[1]?.split('\n</script>')[0];
const m = script?.match(/const DATA=\[[\s\S]*?\n\];/);
if (!m) { console.error('FAIL: не найден const DATA=[...]'); process.exit(1); }
const DATA = vm.runInNewContext(m[0] + '\nDATA', {});

const fails = []; let checked = 0, skipped = 0;
const dirNodeNames = new Set(); // нормализованные имена d-узлов — для обратной сверки

// Резолвим сверху вниз; parents — множество существующих путей-кандидатов родителя.
(function walk(list, parents) {
  for (const n of list) {
    const name = (n.n ?? '').replace(/\/$/, '');
    if (n.t === 'd') dirNodeNames.add(name);
    const unresolvable = n.t === 'x' || skipIds.has(n.i) || /[ ·]/.test(name);
    if (unresolvable) { skipped++; if (n.c) walk(n.c, parents); continue; }
    const candidates = [];
    for (const p of parents) for (const suffix of ['', 'lib', join('lib', 'src')]) {
      candidates.push(join(p, suffix, name));
    }
    const existing = candidates.filter(existsSync);
    checked++;
    if (!existing.length) {
      fails.push(`узел [${n.i}] «${n.n}» — пути на диске нет (пробовал от: ${parents.map(p => p.replace(root, '') || '/')})`);
      if (n.c) walk(n.c, parents);
    } else if (n.c) walk(n.c, existing);
  }
})(DATA, [root]);

// Обратная сверка: workspace-члены ↔ узлы атласа
const pubspec = readFileSync(join(root, 'pubspec.yaml'), 'utf8');
const wsSection = pubspec.split(/^workspace:/m)[1]?.split(/^\S/m)[0] ?? '';
const members = [...wsSection.matchAll(/^\s*-\s*(\S+)/gm)].map(x => x[1]);
for (const member of members) {
  const base = member.split('/').pop();
  if (!dirNodeNames.has(base)) fails.push(`workspace-пакет «${member}» не имеет узла атласа с именем «${base}»`);
}

console.log(`узлов сверено: ${checked} | пропущено (x/сборники/whitelist): ${skipped} | workspace-пакетов: ${members.length}`);
if (fails.length) { console.error('FAIL — рассинхрон атласа и диска:'); fails.forEach(f => console.error('  ' + f)); }
else console.log('атлас ↔ диск: OK (двусторонне)');
process.exit(fails.length ? 1 : 0);
