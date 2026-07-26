---
status: active
verified: 2026-07-18
---

# 009. Melos 8: конфигурация в корневом pubspec.yaml, файл melos.yaml упраздняется

Дата: 2026-07-11 · Статус: **accepted, implementation deferred** (реализация отложена: конфликт analyzer 13
в экосистеме при Flutter 3.44.6 — см. «Статус реализации» ниже; условие возврата — Flutter 3.47+, когда
drift_dev/injectable_generator/test съедутся на analyzer 13; до тех пор конвейер — прямые команды ci.yaml,
сверку списков держит страж `tool/check_workspace_ci.mjs`)

## Контекст

Скелет (и эталон §4.2) предусматривал отдельный `melos.yaml` со скриптами. Проверка официальной
документации показала: начиная с Melos 7 разрешение зависимостей полностью делегировано нативным
Dart pub workspaces, а конфигурация Melos живёт секцией `melos:` в корневом `pubspec.yaml`;
отдельный `melos.yaml` упразднён. Актуальный мажор — Melos 8.

## Источники

| Источник | Тип | Вывод |
|---|---|---|
| pub.dev/packages/melos/changelog | A | 7.0.0: «BREAKING FEAT: Migrate to use the Pub workspaces feature», «Remove melos.yaml in favor of the root pubspec.yaml»; 8.0.0: breaking-правки версионирования и `exec.command` |
| melos.invertase.dev/getting-started | A | Порядок: корневой pubspec c `workspace:` → `dart pub add melos --dev` → `resolution: workspace` в пакетах → `melos bootstrap` |
| pub.dev/packages/melos | A | 8.2.0 (publisher invertase.io), активен |
| dart.dev/tools/pub/workspaces | A | Workspaces — с Dart 3.6; один общий резолв и один lock на монорепо |

## Решение

1. Файл-заглушка `melos.yaml` удаляется; скрипты (`gen` · `l10n` · `analyze` · `test` · `format`)
   переезжают секцией `melos:` в корневой `pubspec.yaml`. Melos подключается как dev-зависимость корня
   (`dart run melos …`), глобальная установка не требуется.
2. Синхронно правятся: узел `r-melos` атласа (описание «melos-секция корневого pubspec»),
   `ARCHITECTURE_CLEAN_BLOC.md` §4.2, упоминания `melos.yaml` в остальных документах.

## Последствия

- Плюс: один файл конфигурации монорепо вместо двух; официальная модель Melos 7/8 без legacy-механизма
  pubspec_overrides; melos версионируется как обычная dev-зависимость.
- Цена: смешение полей workspace и melos-секции в одном pubspec — читать корневой pubspec теперь надо
  целиком; при апгрейде мажоров Melos сверять changelog (8.0.0 менял семантику `exec`).

## Статус реализации (2026-07-12, верификация этапа 2)

Melos временно ОТКЛЮЧЁН. Факты, вскрытые резолвером при Flutter 3.44.6: melos 8 распознаёт
workspace только через себя в dev_dependencies корня, а это ставит его в общий резолв, где
цепочка неразрешима: flutter_test пинит test_api 0.7.11 → пакет test требует analyzer <13 →
drift_dev ≥2.34.1+1 требует analyzer ^13, а drift_dev ≤2.34.1 требует cli_util ^0.4 против
melos 8.2 (cli_util ^0.5). Решение: секция melos из корневого pubspec удалена, конвейер —
прямые команды (ci.yaml, docs/STAGE_2_STATUS.md). Возврат melos — отдельным циклом, когда
drift_dev/injectable_generator/test съедутся на analyzer 13 (ожидаемо к Flutter 3.47+).
