---
status: active
verified: 2026-07-18
---

# 014. Подпапки `remote/` и `local/` внутри `datasources/`

2026-07-15 · Статус: accepted

## Контекст

С ростом фич папка `data/datasources/` перестала быть трёхфайловой: помимо
`*_api.dart`, `*_remote_data_source.dart`, `*_local_data_source.dart` в ней
появляются платформенные и дисковые источники (`biometric_data_source`,
`pin_hasher`, `pin_local_data_source` в feature_auth; `map_tiles_cache_data_source`
в feature_clinics_map). Плоский список смешивает источники разной природы:
по имени файла не видно, ходит ли он в сеть, а правило «Retrofit-типы не выше
data» ревьюится глазами по всей папке сразу. Владелец запросил разбиение
по происхождению данных.

## Источники

| Источник (URL) | Тип | Вывод для нашего решения |
|---|---|---|
| [docs.flutter.dev — Architecture case study: Data layer](https://docs.flutter.dev/app-architecture/case-study/data-layer) | A — официальный | Официальный гайд группирует источники data-слоя по природе доступа: сервисы сети собраны в подпапке `services/api/`, модели — в `models/api/` против `models/domain/`. Подпапка по типу источника — приём, использованный самим Flutter-примером Compass. |
| [ResoCoder — TDD Clean Architecture, Contracts of Data Sources](https://resocoder.com/2019/09/12/flutter-tdd-clean-architecture-course-5-contracts-of-data-sources/) | B — признанный | Каноническая таксономия datasources — ровно два вида: remote (внешние API) и local (кэш/устройство); datasources бросают исключения, Either — уровнем выше. Разбиение remote/local — не изобретение, а устоявшаяся классификация. |
| Сводка практики сообщества (напр. [обзор структуры Clean Architecture, DEV 2026](https://dev.to/techwithsam/clean-architecture-in-flutter-2026-practical-implementation-guide-1dfb)) | C — дополнение | В шаблонах сообщества `data/datasources/remote/` + `data/datasources/local/` — распространённая раскладка папок для той же таксономии. |

Противоречий между источниками нет: A и B фиксируют саму таксономию
remote/local, C подтверждает распространённость именно папочной раскладки.

## Решение

1. В каждой фиче (все 10: 3 общих + 7 фич приложений — уточнение счёта 2026-07-18, единый дом счётчиков
   `docs/STATUS.md`; «11» в исходной редакции — число l10n-комплектов, не фич) `lib/src/data/datasources/`
   делится на две подпапки:
   - `remote/` — всё, что ходит в сеть: `*_api.dart` (Retrofit) и
     `*_remote_data_source.dart`;
   - `local/` — всё, что живёт на устройстве: `*_local_data_source.dart`,
     платформенные обёртки (биометрия), secure storage, кэши, крипто-утилиты
     замка (`pin_hasher`).
   Файл вне `remote/`/`local/` в datasources не живёт.
2. `test/data/datasources/` зеркалит новую структуру 1:1.
3. Синхронизированы: узел `f-app-ds` атласа, `ARCHITECTURE_CLEAN_BLOC.md`
   (§12 дерево, §12.6, §23 рецепт), `packages/features/CLAUDE.md`
   (анатомия + тест-набор).

Классификация — по происхождению данных, не по имени файла: сетевой источник →
`remote/`, всё остальное (диск, платформа, крипто) → `local/`.

## Последствия

- Плюс: природа источника видна из пути; ревью правила «datasources не знают
  о connectivity» и границы Retrofit-типов сужается до `remote/`.
- Плюс: масштабируется на 4 приложения без исключений — раскладка одинакова
  для пакетных и внутриприложенческих фич.
- Цена: пути импортов на один сегмент длиннее; при копировании эталона нужно
  создавать две папки вместо одной.
- Риск: источники «двойной природы» (например, кэш, который сам себя
  наполняет из сети) — запрещены как один файл; такие разрезаются на два
  datasource, оркестрация — в repository_impl (инвариант §4 п.6 конституции).
