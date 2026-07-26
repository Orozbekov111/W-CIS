---
status: active
verified: 2026-07-18
---

# CLAUDE.md — общие механизмы `core` (ярус 3)

> Локальный закон зоны. Загружается ИИ-агентом при работе с файлами этой папки — **вместе** с корневой конституцией `/CLAUDE.md` (она главнее) . Конфликт уровней → побеждает корень. Неоднозначность → короткий вопрос владельцу, не догадка.

## Что это
Flutter-«движки», общие для всех приложений: di (база GetIt + провайдеры), router (guards + каркас auto_route, ADR-011), l10n (LocaleCubit + сборщик делегатов), theme (ThemeCubit), error (FailureToMessage + презентер), deeplinks, notifications, logging (реализация логгера + PII-маскирование), widgets (app-shell).

## Главный принцип: «движок vs сборка»
КАК работает (правила, типы) — здесь. ЧТО подключено (списки маршрутов/делегатов/модулей, baseUrl) — в composition root приложения (`apps/<app>/lib/app/wiring.dart`).

## Железные правила
- **core НИКОГДА не импортирует фичу или apps/** — иначе цикл `core → feature → core`. Фичи подаются снаружи официальными механизмами: слияние маршрутов auto_route (`...featureRouter.routes` в корневом `@AutoRouterConfig` приложения), injectable `externalPackageModulesBefore`, `localizationsDelegates:[...]`. core не знает ни одного экрана по имени.
- Правка здесь задевает все четыре приложения сразу → кладём только СТАБИЛЬНЫЕ механизмы; вариативность — в app-wiring.
- guards (AutoRouteGuard): нет сессии → login, чужая роль → forbidden; reevaluateListenable — на AuthBloc-стрим из feature_auth (подаётся снаружи).
- Логгер (движок Talker, ADR-012): ни одна строка с PHI не попадает в лог ни в одном окружении (маскирование ИНН/телефон/email — в `TalkerAppLogger`, ДО записи); prod — Talker выключен, warning+ идут в системный лог. Тип `Talker` НЕ протекает через интерфейс `AppLogger` (инвариант §4 п.3): наружу — 4 метода, сам `talker` доступен лишь сборке app/ (observer/route-observer/dev-экран). Доменную семантику добавляй в `app_events` (extension), НЕ в интерфейс foundation. Цвета — только через палитру `LogPalette` в `app_logs.dart` (xterm: success 46, bloc-событие 51, bloc-переход 207), не разбрасывай `AnsiPen` по коду. `TalkerScreen`/`TalkerRouteObserver` — только dev/staging (`isVerbose`), в prod их нет.
- Регистрация зависимостей фичи в core мимо её модуля — reject.

## Запрещено
- Списки конкретных маршрутов/делегатов/модулей; знание имён фич; бизнес-правила; строки UI (тексты — из localization_shared).

## Связи
Атлас: `p-core`, `pc-*`, `a-wiring`; эталон: §10.4, §11.3; ADR-002.
