---
status: active
verified: 2026-07-18
---

# CLAUDE.md — ярус фич-пакетов `packages/features`

> Локальный закон зоны. Загружается ИИ-агентом при работе с файлами этой папки — **вместе** с корневой конституцией `/CLAUDE.md` (она главнее) . Конфликт уровней → побеждает корень. Неоднозначность → короткий вопрос владельцу, не догадка.

**Что это:** фичи, нужные 2+ приложениям; каждая — самодостаточный пакет с Clean-анатомией внутри.

## Анатомия (инвариант «фича = копия эталона 1:1»)
```
feature_<имя>/
├── pubspec.yaml · l10n.yaml · CLAUDE.md
├── lib/feature_<имя>.dart        # barrel: наружу ТОЛЬКО page · routes · di · нужные entities
├── lib/src/                      # ВСЯ реализация (импорт чужого src запрещён линтом)
│   ├── di/ · routes/ · l10n/
│   ├── domain/   entities · value_objects · repositories · usecases · failures
│   ├── data/     datasources (remote/ · local/) · models · mappers · repositories (impl + mock)
│   └── presentation/  bloc · page · view · widgets
└── test/         зеркало lib/src 1:1 + a11y_test.dart
```

## Обязательный тест-набор фичи (пирамида — эталон §16)
| Слой | Файл (зеркало lib/src) | Инструменты | Что проверяет |
|---|---|---|---|
| domain | `usecases/<uc>_test.dart` | package:test + mocktail | сценарий на mock-контракте, без Flutter |
| domain | `value_objects/<vo>_test.dart` | package:test | инварианты: невалидное непредставимо |
| data | `mappers/<m>_mapper_test.dart` | package:test | даты · enum · null — максимум покрытия |
| data | `repositories/<n>_repository_impl_test.dart` | mocktail + drift in-memory | happy · AppException→Failure · офлайн-ветки |
| data | `datasources/remote/<n>_remote_data_source_test.dart` | fake-адаптер Dio | маппинг ответов/ошибок |
| presentation | `bloc/<n>_bloc_test.dart` | bloc_test | событие → состояния; droppable на submit |
| presentation | `view/<view>_test.dart` | widget-тест + MockBloc (без DI) | рендер по состояниям, dispatch |
| a11y | `a11y_test.dart` | Guideline API | 48dp · label · контраст — проверяет CI |

Тесты живут **в пакете фичи** (не в отдельном тест-пакете); `melos run test` гоняет всё, CI — с `--diff`.

## Правила
- Эталон структуры — `feature_appointments`; отступление от анатомии в отдельной фиче («локальное улучшение») — reject. Изменение самой анатомии — только через ADR + правку эталона + тираж на все фичи.
- Порядок разработки «изнутри наружу»: entity → контракт → use cases (+тесты на mock) → data (+mock-репозиторий) → bloc (+bloc_test) → page/view.
- Barrel не экспортирует `data/*` и `bloc/*`. Mock-репозиторий пишется вместе с abstract. (Новая фича → CLAUDE.md + строка в карте — правило конституции §10/DoD §7, здесь не дублируется.)

## Запрещено
- Импорт одной фичи из другой (общая сущность → ярус ниже); Drift/Dio-типы выше data; DTO/fromJson в domain.

## Связи
Атлас: `p-features`, `f-appointments`; эталон: §12, §23 (рецепт новой фичи).
