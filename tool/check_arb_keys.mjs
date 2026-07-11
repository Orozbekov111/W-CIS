#!/usr/bin/env node
// Страж локализации (узел r-ci атласа): ky — template-эталон полноты;
// наборы ключей ru/en обязаны совпадать с ky в каждом l10n-комплекте.
// Расхождение валит CI — пользователь не должен увидеть пустой ключ.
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
console.log(`l10n-комплектов: ${kyFiles.length} | ${bad ? 'РАСХОЖДЕНИЯ: ' + bad : 'ключи ky/ru/en: OK'}`);
process.exit(bad ? 1 : 0);
