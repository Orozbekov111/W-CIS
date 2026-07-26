#!/usr/bin/env node
// Страж «workspace ↔ CI ↔ STATUS» (ADR-015; временная замена melos, пока он отключён — ADR-009):
//   1) члены workspace корневого pubspec.yaml ↔ матрица зон docs/STATUS.md — 1:1;
//   2) таблица STATUS.md ↔ её yaml-блок — одинаковые пути;
//   3) зона done|partial с tests≠none обязана гоняться в ci.yaml (иначе фича молча выпала из проверок);
//   4) каждый путь packages/…|apps/…, упомянутый в ci.yaml, обязан существовать в workspace (опечатки/устаревшее).
// Использование: node tool/check_workspace_ci.mjs
import { readFileSync } from 'node:fs';
import { join } from 'node:path';

const root = new URL('..', import.meta.url).pathname;
const pubspec = readFileSync(join(root, 'pubspec.yaml'), 'utf8');
const status = readFileSync(join(root, 'docs/STATUS.md'), 'utf8');
const ci = readFileSync(join(root, '.github/workflows/ci.yaml'), 'utf8');
const fails = [];

// 1) Члены workspace: строки "  - path" внутри секции workspace:
const wsSection = pubspec.split(/^workspace:/m)[1]?.split(/^\S/m)[0] ?? '';
const workspace = new Set([...wsSection.matchAll(/^\s*-\s*(\S+)/gm)].map(m => m[1]));
if (!workspace.size) { console.error('FAIL: workspace-список в pubspec.yaml не найден'); process.exit(1); }

// Зоны из yaml-блока STATUS.md
const yamlBlock = status.match(/```yaml\n([\s\S]*?)```/)?.[1] ?? '';
const zones = [...yamlBlock.matchAll(/-\s*\{\s*path:\s*(\S+?),\s*tier:\s*(\d+),\s*status:\s*(\w+),\s*tests:\s*(\w+)\s*\}/g)]
  .map(m => ({ path: m[1], tier: +m[2], status: m[3], tests: m[4] }));
if (!zones.length) { console.error('FAIL: yaml-блок зон в docs/STATUS.md не найден или пуст'); process.exit(1); }
const zonePaths = new Set(zones.map(z => z.path));

const wsNotInStatus = [...workspace].filter(p => !zonePaths.has(p));
const statusNotInWs = [...zonePaths].filter(p => !workspace.has(p));
if (wsNotInStatus.length) fails.push(`в workspace, но нет в STATUS.md: ${wsNotInStatus}`);
if (statusNotInWs.length) fails.push(`в STATUS.md, но нет в workspace: ${statusNotInWs}`);

// 2) Таблица STATUS.md ↔ yaml-блок
const tablePaths = new Set([...status.matchAll(/^\|\s*`((?:packages|apps)\/[^`]+)`\s*\|/gm)].map(m => m[1]));
const tableNotYaml = [...tablePaths].filter(p => !zonePaths.has(p));
const yamlNotTable = [...zonePaths].filter(p => !tablePaths.has(p));
if (tableNotYaml.length) fails.push(`в таблице STATUS, но нет в yaml-блоке: ${tableNotYaml}`);
if (yamlNotTable.length) fails.push(`в yaml-блоке STATUS, но нет в таблице: ${yamlNotTable}`);

// 3) done|partial с тестами — обязаны быть в ci.yaml
for (const z of zones) {
  if (['done', 'partial'].includes(z.status) && z.tests !== 'none' && !ci.includes(z.path)) {
    fails.push(`зона ${z.path} (${z.status}, tests: ${z.tests}) не гоняется в ci.yaml — фича выпала из CI`);
  }
}

// 4) Пути пакетов в ci.yaml существуют в workspace
const ciPaths = new Set([...ci.matchAll(/(?:^|[\s"'(])((?:packages|apps)\/[A-Za-z0-9_/]+)/gm)]
  .map(m => m[1].replace(/\/(lib|test|l10n)(\/.*)?$/, '')));
for (const p of ciPaths) {
  if (!workspace.has(p)) fails.push(`ci.yaml упоминает «${p}» — такого члена workspace нет (опечатка/устаревшее)`);
}

console.log(`workspace: ${workspace.size} | зон в STATUS: ${zones.length} | путей в ci.yaml: ${ciPaths.size}`);
if (fails.length) { console.error('FAIL — рассинхрон workspace/STATUS/CI:'); fails.forEach(f => console.error('  ' + f)); }
else console.log('workspace ↔ STATUS ↔ CI: OK');
process.exit(fails.length ? 1 : 0);
