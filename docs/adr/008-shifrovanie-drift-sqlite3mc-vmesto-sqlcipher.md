---
status: active
verified: 2026-07-18
---

# 008. Шифрование БД: NativeDatabase + SQLite3MultipleCiphers вместо sqlcipher_flutter_libs

Дата: 2026-07-11 · Статус: accepted · **Заменяет/отменяет:** реализацию «Drift + sqlcipher» в инварианте §4 п.7
конституции (редакция до 2026-07-11) и в скелете этапа 1 (`docs/PROMPT_STAGE_1_SKELETON.md`, historical)

## Контекст

Инвариант конституции §4 п.7 и узел `p-db-app` атласа фиксировали реализацию шифрования как
«Drift + **sqlcipher**». Проверка pub.dev (протокол §3, Шаг 1) показала: оба нативных пакета этой схемы
достигли конца жизни, а официальная документация Drift сменила рекомендацию для новых приложений.
Смысл инварианта (вся БД зашифрована AES-256, ключ — только в Keystore/Keychain) не оспаривается —
меняется техническая реализация.

## Источники

| Источник | Тип | Вывод |
|---|---|---|
| pub.dev/packages/sqlcipher_flutter_libs | A | Версия `0.7.0+eol`, баннер: «Not used anymore, update to version 3.x of package:sqlite3 instead»; «this package no longer does anything» |
| pub.dev/packages/sqlite3_flutter_libs | A | Аналогично `0.6.0+eol`; после апгрейда зависимость удалить |
| drift.simonbinder.eu/platforms/encryption/ | A | «For new apps, we recommend using a NativeDatabase with encrypted databases»; sqlite3 v3 бандлит нативную библиотеку через build hooks, вариант `source: sqlite3mc` (SQLite3MultipleCiphers); «SQLCipher is no longer supported with a straightforward setup»; drift ≥ 2.32 пакет sqlcipher_flutter_libs не требует |
| pub.dev/packages/sqlite3 | A | 3.3.4, активен; hook-опции выбора нативного источника |
| pub.dev/packages/drift | A | 2.34.1, Flutter Favorite, активен |

## Решение

1. Инвариант §4 п.7 конституции переформулирован: «БД целиком зашифрована (SQLite3MultipleCiphers
   через `package:sqlite3` + Drift `NativeDatabase`); ключ генерируется на устройстве, хранится
   в secure storage и не покидает его». Слово «sqlcipher» из инварианта уходит как имя реализации.
2. `packages/infrastructure/database`: зависимости — `drift` + `sqlite3` (hook `source: sqlite3mc`),
   без `*_flutter_libs`. Открытие БД: `PRAGMA key` в `setup:`-колбэке + обязательная runtime-проверка
   `PRAGMA cipher` (защита от тихой подмены нативной библиотеки нешифрующей сборкой).
3. Синхронно правятся: узел `p-db-app` атласа, `ARCHITECTURE_CLEAN_BLOC.md` §8.1/§15,
   `packages/infrastructure/database/CLAUDE.md`.

## Последствия

- Плюс: уходим с EOL-пакетов до первой строки кода БД; официально поддерживаемый путь; один нативный
  источник для всех платформ через build hooks.
- Цена: build hooks — сравнительно новый механизм тулчейна; проверка `PRAGMA cipher` обязательна
  в интеграционном тесте БД (пункт в THREAT_MODEL, поверхность «Устройство/хранилище»).
- Существующих зашифрованных SQLCipher-баз у нас нет (код ещё не писался) — миграционная ветка не нужна.
