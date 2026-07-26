---
status: active
verified: 2026-07-18
---

# CLAUDE.md — фундамент `foundation` (ярус 1, чистый Dart)

> Локальный закон зоны. Загружается ИИ-агентом при работе с файлами этой папки — **вместе** с корневой конституцией `/CLAUDE.md` (она главнее) . Конфликт уровней → побеждает корень. Неоднозначность → короткий вопрос владельцу, не догадка.

## Что это
Словарь, на котором говорят все пакеты: `Either<Failure,T>` (свой, sealed), `Failure` (abstract base + final-ветки: Network·Auth·Permission·Validation(поле,код)·Server·Storage·Conflict — корень расширяем доменными отказами фич, эталон §6.2), зеркальная иерархия `AppException` (+`toFailure()`), интерфейсы `UseCase/StreamUseCase/NoParams`, typedefs (`ResultFuture<T>`), абстракция логгера, `Clock`, валидаторы КР, `Env (dev·staging·prod)`, `SyncStatus (synced·pending·conflict·dead)` — общий офлайн-статус, пагинация `PageRequest/PagedResult` — контракт всех списков, безопасные extensions.

## Железные правила
- **Ни одного импорта Flutter / Dio / Drift** — пакет обязан проходить `dart test` без Flutter-окружения. Это самый нижний Dart-ярус: foundation не импортирует НИЧЬИ пакеты репозитория.
- `Failure` и `AppException` — зеркальные иерархии; новая ветка добавляется ПАРОЙ (+ ключ текста в localization_shared + маппинг в core/error).
- Either — собственная реализация (~50 строк, sealed): dartz заброшен; сторонние fp-библиотеки не подключать.
- Время — только через `Clock` (тестируемость LWW); прямой `DateTime.now()` в зависимых пакетах — reject.
- `Env` живёт здесь (чистый примитив); его потребители — AppConfig приложений и dio_factory.

## Запрещено
- Утилиты «на всякий случай» без потребителя; бизнес-правила конкретных фич; какие-либо DTO/JSON.

## Связи
Атлас: `p-foundation` (+ дети `p-fnd-*`); эталон: §6; ADR-003 (переименование из app_core).
