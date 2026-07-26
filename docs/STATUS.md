---
status: active
verified: 2026-07-18
---

# STATUS — единый источник фактов о состоянии проекта

> **Один факт — один дом.** Текущая фаза, счётчики состава и матрица готовности зон живут ТОЛЬКО здесь.
> Остальные документы (README, конституция, CLAUDE.md зон, отчёты) ссылаются сюда и НЕ копируют числа/статусы.
> Правила системы — `docs/constitution/docs-rules.md`. Машиночитаемый блок ниже читают стражи `tool/*.mjs`.

**Дата актуализации: 2026-07-18.**

## Фаза

**Этап 3 — реализация снизу вверх** (роадмап — эталон §22). Этапы 1 (скелет) и 2 (фундамент:
foundation · networking · database · design_system · localization_shared · core · lints) завершены и
верифицированы (снимок — `docs/STAGE_2_STATUS.md`, historical). Первая боевая фича — локальный замок
в `feature_auth` (ADR-013). Следующее по роадмапу: `sync` → эталонная `feature_appointments`.

## Счёт состава

| Что | Сколько | Примечание |
|---|---|---|
| Члены workspace (`pubspec.yaml` корня) | 22 | + корневой пакет `medhealth_kg` = 23 пакета в общем резолве |
| Фичи всего | 10 | 3 общих (`packages/features/*`) + 7 фич приложений (`apps/*/features/*`) |
| Приложения | 3 | citizen · doctor · ministry; ④ — имя/домен за владельцем |
| CLAUDE.md | 26 | конституция + 25 вложенных (страж `check_docs_map`) |
| l10n-комплектов ARB | 11 | 10 фич + localization_shared (страж `check_arb_keys`) |

## Матрица готовности зон

Статусы: **done** — реализовано и покрыто тестами · **partial** — часть механизмов реализована ·
**skeleton** — полная анатомия, файлы-заглушки по 1 строке · **empty** — заглушки без анатомии.

| Зона | Ярус | Статус | Комментарий |
|---|---|---|---|
| `packages/lints` | 0 | done | medhealth_lints: VGA 10.3 + strict + implementation_imports=error |
| `packages/foundation` | 1 | done | Either/Failure/AppException/UseCase/Clock/Env/SyncStatus, тесты |
| `packages/infrastructure/networking` | 2 | done | фабрика Dio, 5 интерсепторов, error_mapper, тесты |
| `packages/infrastructure/database` | 2 | done | Drift-схема 7 таблиц, 3 DAO, шифрование sqlite3mc, тесты |
| `packages/infrastructure/sync` | 2 | skeleton | самый критичный незакрытый модуль; следующий по роадмапу |
| `packages/infrastructure/analytics` | 2 | skeleton | интерфейсы и Firebase-реализация не начаты |
| `packages/design/design_system` | 2 | done | токены, тема (+high-contrast), Mq*-виджеты, галерея, a11y-тест |
| `packages/design/localization_shared` | 2 | done | ARB ky/ru/en заполнены; ky-вычитка носителем — за владельцем |
| `packages/core` | 3 | partial | logging (Talker, ADR-012) реализован; di/router/error/deeplinks — частично |
| `packages/features/feature_appointments` | 4 | skeleton | ЭТАЛОН структуры; реализация — после sync |
| `packages/features/feature_auth` | 4 | partial | локальный замок PIN+биометрия реализован (ADR-013); SSO-срез — впереди |
| `packages/features/feature_medical_records` | 4 | skeleton | |
| `apps/citizen` | 5 | skeleton | composition root — заглушки; dependencies не подключены |
| `apps/citizen/features/feature_clinics_map` | 5 | skeleton | |
| `apps/doctor` | 5 | skeleton | |
| `apps/doctor/features/feature_schedule` | 5 | skeleton | |
| `apps/doctor/features/feature_worklog` | 5 | skeleton | |
| `apps/ministry` | 5 | skeleton | |
| `apps/ministry/features/feature_doctors_registry` | 5 | skeleton | |
| `apps/ministry/features/feature_facilities` | 5 | skeleton | |
| `apps/ministry/features/feature_audit` | 5 | skeleton | |
| `apps/ministry/features/feature_analytics` | 5 | skeleton | |

## Машиночитаемая матрица (читают стражи)

Поле `tests`: каким раннером гоняются тесты зоны (`dart` · `flutter` · `none`). Зоны `done|partial`
с tests ≠ none обязаны присутствовать в `ci.yaml` (страж `check_workspace_ci`). Для зон `done|partial`
страж `check_arb_keys` требует непустые ARB (если ARB есть), страж `check_imports` — содержательный
domain-код в фичах.

```yaml
phase: stage-3-implementation
updated: 2026-07-18
workspace_members: 22
features_total: 10
zones:
  - { path: packages/lints,                                    tier: 0, status: done,     tests: none }
  - { path: packages/foundation,                               tier: 1, status: done,     tests: dart }
  - { path: packages/infrastructure/networking,                tier: 2, status: done,     tests: dart }
  - { path: packages/infrastructure/database,                  tier: 2, status: done,     tests: dart }
  - { path: packages/infrastructure/sync,                      tier: 2, status: skeleton, tests: dart }
  - { path: packages/infrastructure/analytics,                 tier: 2, status: skeleton, tests: none }
  - { path: packages/design/design_system,                     tier: 2, status: done,     tests: flutter }
  - { path: packages/design/localization_shared,               tier: 2, status: done,     tests: none }
  - { path: packages/core,                                     tier: 3, status: partial,  tests: flutter }
  - { path: packages/features/feature_appointments,            tier: 4, status: skeleton, tests: dart }
  - { path: packages/features/feature_auth,                    tier: 4, status: partial,  tests: flutter }
  - { path: packages/features/feature_medical_records,         tier: 4, status: skeleton, tests: dart }
  - { path: apps/citizen,                                      tier: 5, status: skeleton, tests: none }
  - { path: apps/citizen/features/feature_clinics_map,         tier: 5, status: skeleton, tests: dart }
  - { path: apps/doctor,                                       tier: 5, status: skeleton, tests: none }
  - { path: apps/doctor/features/feature_schedule,             tier: 5, status: skeleton, tests: dart }
  - { path: apps/doctor/features/feature_worklog,              tier: 5, status: skeleton, tests: dart }
  - { path: apps/ministry,                                     tier: 5, status: skeleton, tests: none }
  - { path: apps/ministry/features/feature_doctors_registry,   tier: 5, status: skeleton, tests: dart }
  - { path: apps/ministry/features/feature_facilities,         tier: 5, status: skeleton, tests: dart }
  - { path: apps/ministry/features/feature_audit,              tier: 5, status: skeleton, tests: dart }
  - { path: apps/ministry/features/feature_analytics,          tier: 5, status: skeleton, tests: dart }
```

## Правила ведения этого файла

- Изменение статуса зоны, состава workspace или фазы → правка здесь **в том же коммите** (ADR-015,
  `docs/constitution/docs-rules.md`); ADR, меняющий состав, обязан обновить этот файл.
- Таблица и yaml-блок обязаны совпадать; расхождение = красный страж `check_workspace_ci`/`check_imports`.
- Историю завершённых этапов НЕ переносить сюда — она в снимках (`docs/STAGE_2_STATUS.md`) и ADR.
