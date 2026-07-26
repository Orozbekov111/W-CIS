---
status: active
verified: 2026-07-18
---

# W-CIS · MedHealth KG — монорепо государственной медицинской экосистемы Кыргызстана

Четыре Flutter-приложения из общих пакетов: **citizen** (граждане) · **doctor** (медики) · **ministry** (Минздрав) · **④** (домен утверждается владельцем).
Стек: Flutter 3.44.6 (FVM) · Melos 8 + pub workspaces · Clean Architecture + BLoC · get_it/injectable · auto_route · Dio/Retrofit · Drift + sqlite3mc (offline-first) · gen-l10n (ky/ru/en) · OWASP MAS-L2.

**Фаза и готовность зон — [docs/STATUS.md](docs/STATUS.md)** (единственный дом этих фактов).
Кратко: фундаментные ярусы реализованы и покрыты тестами, прикладной верх — каркас; подробная матрица — там.

## Источники истины (читать в этом порядке)
1. [CLAUDE.md](CLAUDE.md) — конституция: правила работы, инварианты, **карта всей документации (раздел 10)**.
2. [architecture_atlas.html](architecture_atlas.html) — интерактивный атлас: главный источник по структуре («что и почему» на каждый узел).
3. [ARCHITECTURE_CLEAN_BLOC.md](ARCHITECTURE_CLEAN_BLOC.md) — текстовый эталон архитектуры.
4. [docs/adr/](docs/adr/) — журнал архитектурных решений.
5. [docs/STATUS.md](docs/STATUS.md) — текущая фаза, счётчики, матрица готовности зон.

## Карта репозитория
```
apps/            citizen · doctor · ministry — тонкие оболочки (composition root + свои фичи)
packages/
  lints/         правила анализатора (ярус 0)
  foundation/    чистый Dart-словарь: Either, Failure, UseCase, Clock, Env (ярус 1)
  infrastructure/  networking · database · sync · analytics (ярус 2)
  design/        design_system · localization_shared (ярус 2)
  core/          общие Flutter-механизмы приложений (ярус 3)
  features/      feature_auth · feature_appointments (ЭТАЛОН) · feature_medical_records (ярус 4)
docs/            THREAT_MODEL · BACKEND_CONTRACT · adr/ · промты этапов
```
В каждом пакете/приложении/фиче — свой `CLAUDE.md` с локальными правилами зоны.

## Правила для контрибьютора (человека и ИИ)
- Любое архитектурное изменение — по железному протоколу конституции (исследование → отчёт → инварианты → ADR → синхронизация атласа и MD).
- Новая фича = копия эталона `feature_appointments` 1:1 (рецепт — `ARCHITECTURE_CLEAN_BLOC.md` §23).
- Версии пакетов — только сверенные с pub.dev на момент правки; секреты в git не попадают.
