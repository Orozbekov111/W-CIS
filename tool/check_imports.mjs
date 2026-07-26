#!/usr/bin/env node
// Страж направлений импортов (конституция §4 п.1-2; ADR-006/-007):
//   1) фича не зависит от фичи (pubspec);
//   2) packages/ не зависят от приложений (pubspec);
//   3) domain-слой — чистый Dart: ни flutter/dio/drift/retrofit (import в lib/src/domain/**);
//   4) чужой lib/src не импортируется (package:X/src/... вне пакета X);
//   5) порог содержимого (ADR-015): у фич done|partial из матрицы docs/STATUS.md в lib/src/domain
//      есть содержательный код (не только однострочные комментарии-заглушки) — иначе проверка №3
//      тривиально-зелёная на пустом контенте.
// Использование: node tool/check_imports.mjs
import { readFileSync, readdirSync, existsSync } from 'node:fs';
import { join, relative, sep } from 'node:path';

const root = new URL('..', import.meta.url).pathname;
const SKIP = new Set(['.git', '.dart_tool', 'build', 'node_modules', '.fvm']);
const APP_NAMES = new Set(['citizen', 'doctor', 'ministry']);
const fails = [];

// Обход диска: собираем pubspec.yaml и .dart.
const pubspecs = []; const dartFiles = [];
(function walk(dir) {
  for (const e of readdirSync(dir, { withFileTypes: true })) {
    const p = join(dir, e.name);
    if (e.isDirectory()) { if (!SKIP.has(e.name)) walk(p); }
    else if (e.name === 'pubspec.yaml') pubspecs.push(p);
    else if (e.name.endsWith('.dart')) dartFiles.push(p);
  }
})(root);

const depsOf = (file) => {
  // Имена пакетов из секций dependencies/dev_dependencies (двухпробельный отступ ключа).
  const text = readFileSync(file, 'utf8');
  const names = [];
  for (const section of text.split(/^(?=\S)/m)) {
    if (!/^(dev_)?dependencies:/.test(section)) continue;
    for (const m of section.matchAll(/^ {2}([a-z_][a-z0-9_]*):/gm)) names.push(m[1]);
  }
  return names;
};

for (const file of pubspecs) {
  const rel = relative(root, file);
  const pkgName = (readFileSync(file, 'utf8').match(/^name:\s*(\S+)/m) ?? [])[1] ?? '?';
  const deps = depsOf(file);
  const isFeature = pkgName.startsWith('feature_');
  const isPackage = rel.startsWith(`packages${sep}`);
  for (const d of deps) {
    if (isFeature && d.startsWith('feature_')) fails.push(`${rel}: фича «${pkgName}» зависит от фичи «${d}»`);
    if (isPackage && APP_NAMES.has(d)) fails.push(`${rel}: пакет «${pkgName}» зависит от приложения «${d}»`);
  }
}

const BANNED_IN_DOMAIN = /^import\s+'package:(flutter|flutter_[a-z_]+|dio|drift|retrofit)\//m;
for (const file of dartFiles) {
  const rel = relative(root, file);
  const src = readFileSync(file, 'utf8');
  if (rel.includes(`${sep}domain${sep}`) && BANNED_IN_DOMAIN.test(src)) {
    fails.push(`${rel}: domain импортирует технику (flutter/dio/drift/retrofit)`);
  }
  // package:X/src/... разрешён только из самого пакета X.
  for (const m of src.matchAll(/import\s+'package:([a-z_][a-z0-9_]*)\/src\//g)) {
    const ownPubspec = (function findOwn(d) {
      while (d.length > root.length) {
        if (existsSync(join(d, 'pubspec.yaml'))) return join(d, 'pubspec.yaml');
        d = join(d, '..');
      }
      return null;
    })(join(file, '..'));
    const owner = ownPubspec ? (readFileSync(ownPubspec, 'utf8').match(/^name:\s*(\S+)/m) ?? [])[1] : '?';
    if (owner !== m[1]) fails.push(`${rel}: импорт чужого lib/src (package:${m[1]}/src/...)`);
  }
}

// 5) Порог содержимого: done|partial-фичи обязаны иметь содержательный domain.
const statusMd = readFileSync(join(root, 'docs/STATUS.md'), 'utf8');
const yamlBlock = statusMd.match(/```yaml\n([\s\S]*?)```/)?.[1] ?? '';
const matureFeatures = [...yamlBlock.matchAll(/-\s*\{\s*path:\s*(\S*features\/\S+?),\s*tier:\s*\d+,\s*status:\s*(done|partial)\b/g)]
  .map(m => m[1]);
const meaningful = (src) => src.split('\n')
  .filter(l => { const t = l.trim(); return t && !t.startsWith('//'); }).length;
for (const feature of matureFeatures) {
  const domainFiles = dartFiles.filter(f =>
    relative(root, f).startsWith(join(feature, 'lib', 'src', 'domain') + sep));
  const total = domainFiles.reduce((n, f) => n + meaningful(readFileSync(f, 'utf8')), 0);
  if (!total) fails.push(`${feature}: статус done/partial, но lib/src/domain пуст (заглушки) — статус или код лгут`);
}

console.log(`pubspec: ${pubspecs.length} | dart: ${dartFiles.length} | зрелых фич (порог domain): ${matureFeatures.length}`);
if (fails.length) { console.error('FAIL — нарушения направлений импортов:'); fails.forEach(f => console.error('  ' + f)); }
else console.log('направления импортов: OK');
process.exit(fails.length ? 1 : 0);
