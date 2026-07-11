#!/usr/bin/env node
// Страж атласа (конституция §6, исполняемая форма): уникальность id узлов,
// целостность ссылок (l[] и data-go), синтаксис JS. Гоняется локально и в CI.
// Использование: node tool/check_atlas.mjs
import { readFileSync } from 'node:fs';
import vm from 'node:vm';

const html = readFileSync(new URL('../architecture_atlas.html', import.meta.url), 'utf8');

// 1) Синтаксис всего <script> (парсинг без выполнения)
const script = html.split('\n<script>\n')[1]?.split('\n</script>')[0];
if (!script) { console.error('FAIL: не найден <script>-блок'); process.exit(1); }
try { new vm.Script(script); } catch (e) { console.error('FAIL: JS-синтаксис:', e.message); process.exit(1); }

// 2) Извлечь DATA и проверить целостность
const m = script.match(/const DATA=\[[\s\S]*?\n\];/);
if (!m) { console.error('FAIL: не найден const DATA=[...]'); process.exit(1); }
const DATA = vm.runInNewContext(m[0] + '\nDATA', {});

const byId = {}, ids = [];
(function walk(list) { list.forEach(n => { ids.push(n.i); byId[n.i] = n; if (n.c) walk(n.c); }); })(DATA);
const dups = ids.filter((x, i) => ids.indexOf(x) !== i);
const broken = [];
(function walk(list) {
  list.forEach(n => {
    (n.l || []).forEach(([t]) => { if (!byId[t]) broken.push(`${n.i} -> ${t}`); });
    ((n.d || '').match(/data-go="([^"]+)"/g) || []).forEach(s => {
      const t = s.slice(9, -1); if (!byId[t]) broken.push(`${n.i} ~> ${t}`);
    });
    if (n.c) walk(n.c);
  });
})(DATA);

console.log(`nodes: ${ids.length} | dups: ${dups.length ? dups : 'none'} | broken: ${broken.length ? broken : 'none'} | JS OK`);
process.exit(dups.length || broken.length ? 1 : 0);
