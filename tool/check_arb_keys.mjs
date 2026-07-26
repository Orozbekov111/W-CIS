#!/usr/bin/env node
// Страж локализации (узел r-ci атласа): ky — template-эталон полноты;
// наборы ключей ru/en обязаны совпадать с ky в каждом l10n-комплекте.
// Расхождение валит CI — пользователь не должен увидеть пустой ключ.
// Порог содержимого (ADR-015): у зон done|partial из матрицы docs/STATUS.md ARB не могут быть
// пустыми — «страж, который не может упасть, хуже отсутствия стража».
// Использование: node tool/check_arb_keys.mjs
import { readFileSync, readdirSync } from 'node:fs';
import { join, relative, dirname, basename } from 'node:path';

const root = new URL('..', import.meta.url).pathname;
const SKIP = new Set(['.git', '.dart_tool', 'build', 'node_modules']);
const kyFiles = [];
(function walk(dir) {
  for (const e of readdirSync(dir, { withFileTypes: true })) {
    if (e.isDirectory()) { if (!SKIP.has(e.name)) walk(join(dir, e.name)); }
    else if (e.name.endsWith('_ky.arb')) kyFiles.push(join(dir, e.name));
  }
})(root);

if (!kyFiles.length) { console.error('FAIL: не найдено ни одного *_ky.arb (template)'); process.exit(1); }

const keysOf = p => new Set(
  Object.keys(JSON.parse(readFileSync(p, 'utf8'))).filter(k => !k.startsWith('@'))
);

let bad = 0;
for (const ky of kyFiles) {
  const prefix = basename(ky).replace(/_ky\.arb$/, '');
  const template = keysOf(ky);
  for (const loc of ['ru', 'en']) {
    const p = join(dirname(ky), `${prefix}_${loc}.arb`);
    let other;
    try { other = keysOf(p); }
    catch { console.error(`FAIL: отсутствует ${relative(root, p)}`); bad++; continue; }
    const missing = [...template].filter(k => !other.has(k));   // есть в ky, нет в loc
    const extra = [...other].filter(k => !template.has(k));     // есть в loc, нет в ky
    if (missing.length) { console.error(`FAIL ${relative(root, p)} — нет ключей из ky: ${missing}`); bad++; }
    if (extra.length) { console.error(`FAIL ${relative(root, p)} — лишние ключи (добавь сначала в ky): ${extra}`); bad++; }
  }
}
// Порог содержимого: ARB зон done|partial (матрица docs/STATUS.md) обязаны быть непустыми.
const statusMd = readFileSync(join(root, 'docs/STATUS.md'), 'utf8');
const yamlBlock = statusMd.match(/```yaml\n([\s\S]*?)```/)?.[1] ?? '';
const matureZones = [...yamlBlock.matchAll(/-\s*\{\s*path:\s*(\S+?),\s*tier:\s*\d+,\s*status:\s*(done|partial)\b/g)]
  .map(m => m[1]);
for (const ky of kyFiles) {
  const rel = relative(root, ky);
  const zone = matureZones.find(z => rel.startsWith(z + '/'));
  if (zone && keysOf(ky).size === 0) {
    console.error(`FAIL ${rel} — зона «${zone}» имеет статус done/partial, но template-ARB пуст`);
    bad++;
  }
}

console.log(`l10n-комплектов: ${kyFiles.length} | ${bad ? 'РАСХОЖДЕНИЯ: ' + bad : 'ключи ky/ru/en: OK (+непустые ARB в done/partial-зонах)'}`);
process.exit(bad ? 1 : 0);
