---
status: active
verified: 2026-07-18
---

# 010. Пин тулчейна (Flutter 3.44.6 / Dart 3.12.2) и версий пакетов стека

Дата: 2026-07-11 · Статус: accepted

## Контекст

Скелет не содержал ни одной версии (правило этапа 1: «версии по памяти писать запрещено»).
Для этапа 2 все версии сверены с pub.dev и официальными источниками 2026-07-11. Этот ADR — точка
фиксации: от неё отсчитываются будущие апгрейды (dependabot + сверка changelog мажоров).

## Источники

| Источник | Тип | Вывод |
|---|---|---|
| storage.googleapis.com/flutter_infra_release/releases/releases_macos.json | A | Текущий stable: **Flutter 3.44.6** (Dart 3.12.2, релиз 2026-07-09) |
| dart.dev/tools/pub/workspaces | A | Workspaces требуют Dart ≥ 3.6; фактическую планку задают пакеты (package_info_plus 10.x — Dart ≥ 3.10) |
| pub.dev (страницы 44 пакетов стека, 2026-07-11) | A | Версии в таблице ниже; сигналы: dart_code_metrics — discontinued (замена: very_good_analysis + custom_lint); свежие мажоры — injectable 3, hydrated_bloc 11, flutter_secure_storage 10, connectivity_plus 7, local_auth 3, app_links 7, melos 8 |
| docs.flutter.dev/release/breaking-changes/flutter-generate-i10n-source | A | gen-l10n: synthetic-package удалён — ключ в l10n.yaml не указывается вовсе |

## Решение

1. **Тулчейн:** `.fvmrc` → `{"flutter": "3.44.6"}`; CI использует ту же версию. SDK-ограничение всех
   пакетов workspace: `sdk: ^3.12.0` — планку задал injectable_generator 3.1 (требует Dart ≥ 3.12,
   проверено резолвером), что совпадает с Dart 3.12.2 пина Flutter 3.44.6.
2. **Мажоры стека (ядро; каретные диапазоны в pubspec):**
   bloc 9 · flutter_bloc 9 · bloc_test 10 · bloc_concurrency 0.3 · hydrated_bloc 11 · equatable 2 ·
   get_it 9 · injectable 3 (+generator 3) · auto_route 11 (+generator 10, см. ADR-011) ·
   dio 5 · retrofit 4 (+generator 10) · connectivity_plus 7 ·
   freezed 3 (+annotation 3) · json_serializable 6 (+annotation 4) · build_runner 2 ·
   drift 2 (+drift_dev 2) · sqlite3 3 (sqlite3mc, см. ADR-008) · flutter_secure_storage 10 ·
   local_auth 3 · app_links 7 · intl 0.20 · mocktail 1 · melos 8 · very_good_analysis 10 ·
   custom_lint 0.8 · uuid 4 · rxdart 0.28 · logger 2 · package_info_plus 10 · url_launcher 6.
3. Правило конституции остаётся в силе: при каждой правке pubspec версии сверяются с pub.dev;
   мажорные апгрейды — только со сверкой changelog (минимум: injectable 3, hydrated_bloc 11,
   flutter_secure_storage 10 — уже учтены при выборе).
4. Отклонено: dart_code_metrics/DCM (discontinued/платный) — набор правил закрывают
   very_good_analysis + custom_lint; fpdart/dartz — Either свой (§6.1 эталона).

## Последствия

- Плюс: воспроизводимая сборка (FVM + workspace-lock); все версии имеют источник и дату фиксации.
- Цена: 3.47 stable выйдет в августе 2026 — плановый апгрейд отдельным циклом (не «по ходу»);
  freezed 4 и flutter_secure_storage 11 в pre-release — не брать до stable.

## Уточнения по факту резолва (2026-07-12)

- intl **^0.20.2** — точную версию пинит flutter_localizations SDK 3.44.6 (0.20.2, не 0.20.3).
- injectable_generator **^3.0.0** — 3.1 (lean_builder → analyzer 13) несовместим с пином
  test_api из flutter_test 3.44.6; вернуться на 3.1+ вместе с возвратом melos (ADR-009).
- test **^1.26.0** — максимум фактически ограничен тем же пином test_api (резолвер выбирает сам).
- equatable 2.1: `EquatableMixin` объявлен deprecated — используется `with Equatable`.
- dio 5.10: у `DioExceptionType` появился `transformTimeout` — учтён в error_mapper.
