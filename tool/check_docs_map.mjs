#!/usr/bin/env node
// Страж карты документации (конституция, раздел 10): таблица путей CLAUDE.md
// в конституции обязана 1:1 совпадать с реальными файлами на диске.
// Использование: node tool/check_docs_map.mjs
import { readFileSync, readdirSync } from 'node:fs';
import { join, relative } from 'node:path';

const root = new URL('..', import.meta.url).pathname;
const constitution = readFileSync(join(root, 'CLAUDE.md'), 'utf8');

// Пути из таблицы раздела 10: строки вида "| `path/CLAUDE.md` | ..."
const section10 = constitution.split('## 10.')[1] ?? '';
const inMap = new Set(
  [...section10.matchAll(/^\|\s*`([^`]*CLAUDE\.md)`/gm)].map(m => m[1])
);
if (!inMap.size) { console.error('FAIL: в разделе 10 не найдено ни одного пути CLAUDE.md'); process.exit(1); }

// Реальные CLAUDE.md на диске (кроме служебных папок)
const SKIP = new Set(['.git', '.dart_tool', 'build', 'node_modules']);
const onDisk = new Set();
(function walk(dir) {
  for (const e of readdirSync(dir, { withFileTypes: true })) {
    if (e.isDirectory()) { if (!SKIP.has(e.name)) walk(join(dir, e.name)); }
    else if (e.name === 'CLAUDE.md') onDisk.add(relative(root, join(dir, e.name)));
  }
})(root);

const missingOnDisk = [...inMap].filter(p => !onDisk.has(p));      // в карте, но нет файла
const missingInMap = [...onDisk].filter(p => !inMap.has(p));       // файл есть, в карте нет

console.log(`карта: ${inMap.size} | диск: ${onDisk.size}`);
if (missingOnDisk.length) console.error('FAIL — в карте, но нет на диске:', missingOnDisk);
if (missingInMap.length) console.error('FAIL — на диске, но нет в карте (добавь строку в раздел 10):', missingInMap);
if (!missingOnDisk.length && !missingInMap.length) console.log('карта документации: OK (1:1)');
process.exit(missingOnDisk.length || missingInMap.length ? 1 : 0);
