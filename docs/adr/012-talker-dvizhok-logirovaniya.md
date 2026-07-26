---
status: active
verified: 2026-07-18
---

# 012. Talker как движок логирования (core/logging)

Дата: 2026-07-13 · Статус: accepted

## Контекст

Каркас имел минимальный логгер `MaskingConsoleLogger` на `dart:developer`: интерфейс `AppLogger`
(foundation, 4 метода) + реализация в `core/logging` с PHI-маскированием. Владелец запросил
«идеальные, красивые разноцветные, понятные логи» по образцу отчёта о Talker-архитектуре из другого
проекта. Отчёт писался НЕ под медицинское приложение, поэтому прямой перенос ломает инварианты §4
(протекание типа `Talker` через фасад; дамп тел мед-ответов = PHI; история в RAM без лимита).

Решение принято по железному протоколу §3: исследование → отчёт об источниках → ворота инвариантов →
4 решения владельца (глубина внедрения; HTTP-логи; dev-экран; доменная семантика).

## Источники

| Источник | Тип | Вывод для нашего решения |
|---|---|---|
| pub.dev/packages/talker | A | v5.1.17; ядро — чистый Dart. `TalkerLog`+`AnsiPen`+`logCustom/logTyped` — кастомные цветные типы. Но по инварианту §4 п.1 в foundation не тянем даже чистый talker — только в core |
| pub.dev/packages/talker_flutter | A | v5.1.17; `TalkerFlutter.init`, `TalkerSettings(enabled/useConsoleLogs/useHistory/maxHistoryItems=1000 по умолчанию)`, `TalkerRouteObserver(talker)`, `TalkerScreen(talker:)`. Flutter-зависимость → живёт только в core/app |
| pub.dev/packages/talker_dio_logger | A | v5.1.17; работает как Dio `Interceptor`, дампит тела (`printResponseData`) → PHI-риск. ОТКЛОНЁН (решение владельца): networking остаётся чистым, HTTP пишет наш интерсептор через `AppLogger` |
| pub.dev documentation Talker/TalkerLog/TalkerRouteObserver/TalkerScreen | A | Сверены точные сигнатуры API (не по памяти): `TalkerLog(super.message)` с переопределяемыми `pen`/`title`; `handle(Object,[StackTrace?,msg])` |

Все источники — ранг A (официальные), для security-области §3 требует ≥3, ≥1 официальный — выполнено.
Версии сверены с pub.dev на 2026-07-13. Противоречий между источниками нет.

## Решение

1. **Движок логов — Talker (`talker_flutter: ^5.1.17`) ТОЛЬКО в `packages/core`.** Интерфейс `AppLogger`
   в foundation остаётся минимальным (debug/info/warning/error) и чистым; тип `Talker` НЕ протекает
   наружу (инвариант §4 п.3). Реализация — `TalkerAppLogger` (файл `app_logger_impl.dart`).
2. **Рубильник окружения** (`talker_factory.dart`): dev/staging — консоль + история (потолок 1000 по
   умолчанию) + цвет; prod — Talker выключен (ни строки в консоль/RAM), warning+ уходят в системный лог
   мимо Talker. PHI-маскирование (ИНН/телефон/email) применяется ДО записи — §15, MASVS-STORAGE.
3. **Цвет = смысл** (`app_logs.dart`, палитра xterm в одном месте): success (46, зелёный),
   bloc-событие (51, голубой), bloc-переход (207, розовый); уровни красит Talker дефолтными перьями.
4. **Единый цветной `AppBlocObserver`** (`app_bloc_observer.dart`) в core: event/transition в общий
   Talker, обрезка значений до 80 символов; prod — только onError без payload (PHI не в телеметрию).
5. **Логи навигации** — `TalkerRouteObserver` добавляется ВТОРЫМ к `AutoRouteObserver`
   (`buildNavigatorObservers`, dev-only). **Dev-экран журнала** — `talkerLogsScreen()` за скрытым
   жестом, только dev/staging (в prod возвращает null).
6. **Единый перехват ошибок** (`error_handlers.dart`): `FlutterError.onError` + `PlatformDispatcher.onError`
   + `runZonedGuarded` (в bootstrap) + `Bloc.onError` → один канал `TalkerAppLogger.handle`.
7. **Доменная семантика — отдельным слоем** (`app_events.dart`, extension на `AppLogger`): `startup`,
   `session*`, `auth*`, `security*` с префиксом `[Category]` и безопасным payload. Foundation не
   раздувается; метод сам выбирает уровень и НИКОГДА не кладёт PIN/пароль/PHI.
8. DI: один инстанс зарегистрирован дважды — конкретный `TalkerAppLogger` (для сборки app/) и
   `AppLogger` (для прикладного кода). `Env` подаёт приложение до init (внешний контракт injection.dart).

## Последствия

- Плюс: цветной, категоризованный, читаемый журнал (event/transition/HTTP/ошибки в одной ленте);
  dev-экран логов на устройстве; один рубильник вместо `if (kDebugMode)` по коду. Проверено тестами
  (6/6): маскирование ИНН/телефона/email, пустая история в prod, семантические категории.
- Строже отчёта-первоисточника: `Talker` не протекает через фасад; тела мед-ответов не дампятся
  (networking-интерсептор маскирует по ключам + core маскирует свободный текст); история ограничена;
  dev-экран отсутствует в prod.
- Цена: +1 Flutter-зависимость в core (talker_flutter тянет talker/ansicolor); обязательный ре-ген
  `injection.module.dart` при правке провайдеров логгера; экран/route-observer — забота app-wiring.
- Стоимость отката: смена движка ограничена `core/logging` — прикладной код и фичи знают только
  интерфейс `AppLogger` из foundation, поэтому Talker заменяется без ре-архитектуры (инвариант §4 п.3).
- Не сделано (осознанно, вне scope): проброс warning+/ошибок из prod-Talker в `crash_reporter`
  (analytics) — отдельным циклом; расширение маскирования на query-string/cookie (пока нет таких секретов).
