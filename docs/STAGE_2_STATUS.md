---
status: historical
verified: 2026-07-18
---

# ЭТАП 2 — ЗАВЕРШЁН И ВЕРИФИЦИРОВАН

> **Исторический снимок** завершения этапа 2 (2026-07-12). Текущая фаза, счётчики и матрица готовности —
> только в `docs/STATUS.md`; числа ниже (23 пакета, 119 зависимостей, счёт тестов) — состояние на дату снимка.

> Обновлено: 2026-07-12. Код написан, скомпилирован и проверен на Flutter **3.44.6** / Dart **3.12.2** (FVM).

## Контроль качества (все оси зелёные)

| Проверка | Результат |
|---|---|
| `flutter pub get` (workspace, 23 пакета) | резолв чистый, 119 зависимостей |
| `dart format --set-exit-if-changed` | OK (440 файлов) |
| `dart analyze --fatal-infos .` (VGA 10.3 + strict) | **No issues found** |
| Тесты `dart test` (foundation · networking · database) | **13 + 23 + 10 passed** |
| Тесты `flutter test` (design_system · core) | **5 + 13 passed** (включая Guideline a11y) |
| 4 стража конституции | атлас 97/дубли 0/ссылки 0 · карта 26↔26 · ARB ky/ru/en OK · импорты OK |
| Кодоген | gen-l10n (4 файла SharedLocalizations) · drift (38 файлов) · injectable (CorePackageModule) |

## Починено верификацией (реальные находки компилятора/тестов)

- dio 5.10: новая ветка `DioExceptionType.transformTimeout` — добавлена в error_mapper.
- auto_route 11: `redirectUntil` НЕ дженерик — тесты guards исправлены.
- equatable 2.1: `EquatableMixin` deprecated → `with Equatable` (Left/Right).
- drift: колонка `tableName` конфликтовала с `Table.tableName` → переименована в `targetTable`; part-генерату нужен импорт foundation в родителе.
- error_mapper: специфичный паттерн `{'errors': [...]}` поставлен раньше общего `Map` (иначе недостижим).
- Валидатор телефона КР: зона `[2-9]` (городской Бишкек 312 не проходил).
- mocktail: fallback для `Response<dynamic>`; gen-l10n теперь требует `flutter: generate: true`.

## Отклонения от ADR-010 по факту резолва (задокументированы в самих ADR)

intl ^0.20.2 (пин SDK) · injectable_generator ^3.0.0 · test ^1.26.0 · **melos временно отключён**
(analyzer-клубок экосистемы при 3.44.6 — подробности в ADR-009 «Статус реализации»; конвейер — прямые команды из ci.yaml).

## Открытые пункты (владельцу)

1. CODEOWNERS: заменить `@OWNER` на реальный GitHub-аккаунт.
2. ky-переводы (localization_shared): ревью носителем (черновик ИИ).
3. Seed-цвет `MqColors.seed` (0xFF1660A8) — утвердить с дизайном.
4. THREAT_MODEL §5 п.8: TTL кэша PHI — при feature_medical_records.
5. Профиль MAS-R (root-детект/freeRASP) — отдельный ADR по требованию регулятора.
6. app4: имя/домен.
7. Плановые апгрейды отдельными циклами: Flutter 3.47 (август 2026) → вернуть melos + injectable_generator 3.1 + test 1.31+.

## Этап 3 (роадмап §22 эталона)

`sync`-пакет (engine PUSH→PULL→MERGE, connectivity_watcher, conflict_resolver, workmanager —
версию сверить с pub.dev) на первой офлайн-фиче → feature_auth (протаптывает DI/routes/l10n/guard
для эталона) → эталонная feature_appointments изнутри наружу (§23). Локальный конвейер проверок —
команды из ci.yaml job `quality` (через `.fvm/flutter_sdk/bin/`).
