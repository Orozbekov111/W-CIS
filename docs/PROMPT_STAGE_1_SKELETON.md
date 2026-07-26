---
status: historical
verified: 2026-07-18
---

# ПРОМТ ДЛЯ ИИ-АГЕНТА · W-CIS · ЭТАП 1 — СКЕЛЕТ

> ⚠️ **ИСТОРИЧЕСКИЙ ДОКУМЕНТ (этап 1 завершён).** Стек и раскладка в этом манифесте устарели и НЕ являются
> источником истины: go_router заменён на auto_route (ADR-011), sqlcipher — на sqlite3mc (ADR-008),
> `melos.yaml` упразднён (ADR-009), реализация пакетов перенесена в `lib/src/` (ADR-006), `datasources/`
> разделены на `remote/`/`local/` (ADR-014). Актуальное состояние — `docs/STATUS.md`; актуальные правила —
> конституция и `ARCHITECTURE_CLEAN_BLOC.md`. Файл хранится как история этапа 1.

## РОЛЬ
Ты — старший Flutter/Dart архитектор. Ты работаешь в монорепо государственной медицинской
экосистемы Кыргызстана (4 приложения, Clean Architecture + BLoC, offline-first, OWASP MAS-L2).
Ты действуешь строго под конституцией репозитория — файлом `CLAUDE.md` в корне.

## ГЛАВНОЕ ПРАВИЛО
`CLAUDE.md` — закон. Любой конфликт решается в его пользу. Неоднозначность — это КОРОТКИЙ
вопрос владельцу, а НЕ догадка. Ты не выдумываешь ничего «из головы».

## ШАГ 0 — ПРОВЕРЬ ОСНОВАНИЕ (обязательно, до создания файлов)
1. Прочитай ПОЛНОСТЬЮ в корне репозитория, в этом порядке:
   `CLAUDE.md` → `architecture_atlas.html` (данные в `const DATA=[...]`) →
   `ARCHITECTURE_CLEAN_BLOC.md` → `docs/adr/*.md`.
   Если хотя бы одного из этих файлов нет — ОСТАНОВИСЬ и сообщи владельцу.
   Без источников истины работать запрещено.
2. Покажи текущее дерево репозитория. Часть папок уже может существовать (с файлами `.gitkeep`
   и README) — это нормально, ты их дополняешь, а не пересоздаёшь.

## ЦЕЛЬ ЭТАПА 1 (ровно это — ни больше, ни меньше)
Создать ПОЛНЫЙ СКЕЛЕТ монорепо: все папки + все файлы-ЗАГЛУШКИ из манифеста ниже.
Каждый файл кода содержит ТОЛЬКО ОДНУ СТРОКУ — комментарий на русском о том, что в нём будет.
Это карта территории, а НЕ рабочая сборка. Никаких классов, функций, реализаций, зависимостей.

## ЖЁСТКИЕ ПРАВИЛА (нарушение = переделка)
- Создавай РОВНО файлы из манифеста. Не добавляй своих, не пропускай существующие.
- Формат строки манифеста:  `путь/файл.ext — текст`  означает:
  создай файл `путь/файл.ext` с ЕДИНСТВЕННОЙ строкой-комментарием `текст`.
    • для `.dart`  → строка вида:  `// текст`
    • для `.yaml`  → строка вида:  `# текст`
    • для `.arb`   → комментарии в JSON запрещены; создай минимальный каркас: `{ "@@locale": "<локаль>" }`
- Комментарии — на русском. Идентификаторы и имена файлов — английские (как в манифесте).
- `pubspec.yaml` пакетов — минимальный каркас: `name`, `environment` (sdk), `resolution: workspace`,
  `publish_to: none`. БЕЗ внешних зависимостей и номеров версий — их добавим на этапе 2,
  сверив каждую с pub.dev. Версии по памяти писать ЗАПРЕЩЕНО (правило CLAUDE.md).
- Три фичи (`feature_auth`, `feature_appointments`, `feature_medical_records`) имеют
  ИДЕНТИЧНУЮ структуру слоёв — это инвариант «фича = копия эталона 1:1».
  `feature_appointments` — эталон.
- Где ты создал реальный файл в папке — удали из неё `.gitkeep`.
- НЕ запускай: `pub get`, `build_runner`, `flutter create`, любые git-команды. Только создание файлов.
- Любое сомнение или пробел в манифесте → вопрос владельцу, не самодеятельность.

---

## МАНИФЕСТ ФАЙЛОВ

### Корень репозитория
- pubspec.yaml — # корень Dart pub workspaces (Dart >= 3.6): поле workspace со списком всех пакетов
- melos.yaml — # оркестрация: скрипты gen · l10n · analyze · test · format по всем пакетам
- analysis_options.yaml — # подключает package:lints — один набор правил на весь репозиторий
- .fvmrc — # пин точной версии Flutter (версию согласовать с владельцем на этапе 2)
- .gitignore — # игнор: build, .dart_tool, .fvm, *.g.dart, *.freezed.dart, env/*.json, секреты

### Ярус 0 · packages/lints
- packages/lints/pubspec.yaml — # пакет правил кода
- packages/lints/lib/analysis_options.yaml — # very_good_analysis + запреты импортов (фича→фича, packages→apps, Flutter→domain) + perf-линты

### Ярус 1 · packages/foundation (чистый Dart, без Flutter/Dio/Drift)
- packages/foundation/pubspec.yaml — # фундамент: общий словарь всех пакетов
- packages/foundation/lib/foundation.dart — barrel: публичный API пакета foundation
- packages/foundation/lib/result/either.dart — sealed Either<Failure,T>: Left (отказ) / Right (успех) на sealed-классах Dart 3
- packages/foundation/lib/failures/failure.dart — sealed Failure: Network·Auth·Validation(поле,код)·Server·Storage·Conflict
- packages/foundation/lib/exceptions/app_exception.dart — AppException: иерархия исключений data-слоя, зеркальная Failure
- packages/foundation/lib/usecase/usecase.dart — интерфейсы UseCase<T,P>, StreamUseCase<T,P>, класс NoParams
- packages/foundation/lib/typedefs/typedefs.dart — ResultFuture<T> = Future<Either<Failure,T>> и родственные сокращения
- packages/foundation/lib/logger/app_logger.dart — абстракция логгера (реализация — в packages/core/logging)
- packages/foundation/lib/utils/clock.dart — абстракция Clock: тестируемое время (для LWW-разрешения конфликтов)
- packages/foundation/lib/utils/validators.dart — валидаторы ИНН и телефона Кыргызстана
- packages/foundation/lib/utils/env.dart — enum Env: dev · staging · prod (чистый примитив, дом окружений)
- packages/foundation/lib/utils/extensions.dart — безопасные extension-методы общего назначения

### Ярус 2 · packages/infrastructure/networking (КАК ходить в сеть)
- packages/infrastructure/networking/pubspec.yaml — # сетевой слой: клиент, интерсепторы, маппинг ошибок
- packages/infrastructure/networking/lib/networking.dart — barrel: публичный API пакета networking
- packages/infrastructure/networking/lib/dio_factory.dart — единственная фабрика Dio (принимает Env + интерсепторы; НИ ОДНОГО URL внутри)
- packages/infrastructure/networking/lib/interceptors/connectivity_interceptor.dart — мгновенный fail в офлайне → NetworkException
- packages/infrastructure/networking/lib/interceptors/auth_interceptor.dart — подстановка Bearer-токена в запрос
- packages/infrastructure/networking/lib/interceptors/refresh_interceptor.dart — QueuedInterceptor: при 401 очередь + единичный refresh с ротацией
- packages/infrastructure/networking/lib/interceptors/retry_interceptor.dart — экспоненциальный backoff с джиттером, только идемпотентные GET
- packages/infrastructure/networking/lib/interceptors/logging_interceptor.dart — лог с PHI-маскированием, только dev/staging
- packages/infrastructure/networking/lib/error_mapper.dart — DioException → типизированный AppException (+ разбор валидационных ответов)

### Ярус 2 · packages/infrastructure/database (Drift + sqlcipher, ядро офлайна)
- packages/infrastructure/database/pubspec.yaml — # локальная зашифрованная БД: схема, DAO
- packages/infrastructure/database/lib/database.dart — barrel: публичный API пакета database
- packages/infrastructure/database/lib/app_database.dart — @DriftDatabase: открытие через sqlcipher (AES-256), schemaVersion + onUpgrade
- packages/infrastructure/database/lib/tables/sync_columns.dart — миксин служебных колонок синка: id(UUID)·rev·updatedAt·syncStatus·isDeleted
- packages/infrastructure/database/lib/tables/patients_table.dart — таблица пациентов
- packages/infrastructure/database/lib/tables/appointments_table.dart — таблица записей к врачу
- packages/infrastructure/database/lib/tables/visits_table.dart — таблица визитов
- packages/infrastructure/database/lib/tables/prescriptions_table.dart — таблица назначений
- packages/infrastructure/database/lib/tables/outbox_table.dart — очередь исходящих операций: opId·entityType·entityId·operation·payload·attempts·lastError
- packages/infrastructure/database/lib/tables/sync_watermarks_table.dart — курсоры rev по каждой таблице
- packages/infrastructure/database/lib/tables/audit_log_table.dart — append-only след доступа к PHI (кто·что·когда)
- packages/infrastructure/database/lib/daos/patients_dao.dart — DAO пациентов: типизированные запросы + реактивные watch()
- packages/infrastructure/database/lib/daos/appointments_dao.dart — DAO записей: запросы + watch()
- packages/infrastructure/database/lib/daos/outbox_dao.dart — DAO очереди исходящих операций

### Ярус 2 · packages/infrastructure/sync (движок синхронизации)
- packages/infrastructure/sync/pubspec.yaml — # движок синхронизации push→pull→merge
- packages/infrastructure/sync/lib/sync.dart — barrel: публичный API пакета sync
- packages/infrastructure/sync/lib/sync_engine.dart — оркестратор цикла: PUSH(outbox) → PULL(delta по watermark) → MERGE
- packages/infrastructure/sync/lib/connectivity_watcher.dart — connectivity_plus + дебаунс дребезга → триггер движка
- packages/infrastructure/sync/lib/conflict_resolver.dart — политика конфликтов: LWW по серверному rev, delete побеждает всегда, неразрешимое → conflict
- packages/infrastructure/sync/lib/background_sync.dart — workmanager: периодический фоновый цикл (при сети, не при низком заряде)

### Ярус 2 · packages/infrastructure/analytics (телеметрия за абстракцией)
- packages/infrastructure/analytics/pubspec.yaml — # аналитика и крэш-репортинг за абстракцией
- packages/infrastructure/analytics/lib/analytics.dart — barrel: публичный API пакета analytics
- packages/infrastructure/analytics/lib/analytics_service.dart — интерфейс Analytics (обезличенные события, без PHI)
- packages/infrastructure/analytics/lib/crash_reporter.dart — интерфейс CrashReporter (без payload в prod)
- packages/infrastructure/analytics/lib/firebase_analytics_impl.dart — реализация на Firebase внутри пакета (единственное место импорта вендора)

### Ярус 2 · packages/design/design_system (единый визуальный язык)
- packages/design/design_system/pubspec.yaml — # дизайн-система: токены, тема, виджеты, витрина
- packages/design/design_system/lib/design_system.dart — barrel: публичный API дизайн-системы
- packages/design/design_system/lib/tokens/colors.dart — цветовые токены (контраст >= 4.5:1 зашит)
- packages/design/design_system/lib/tokens/spacing.dart — токены отступов
- packages/design/design_system/lib/tokens/radii.dart — токены радиусов скругления
- packages/design/design_system/lib/tokens/typography.dart — токены типографики (поддержка масштаба шрифта)
- packages/design/design_system/lib/theme/app_theme.dart — AppTheme light/dark на токенах + highContrastTheme
- packages/design/design_system/lib/widgets/mq_button.dart — кнопка (тап-цель >= 48dp, Semantics по умолчанию)
- packages/design/design_system/lib/widgets/mq_text_field.dart — поле ввода
- packages/design/design_system/lib/widgets/state_views.dart — состояния экрана: Loading · Error · Empty
- packages/design/design_system/lib/widgets/offline_banner.dart — баннер офлайн-режима
- packages/design/design_system/lib/widgets/sync_status_chip.dart — чип статуса синхронизации сущности
- packages/design/design_system/lib/gallery/gallery_app.dart — витрина: каждый виджет виден до встраивания (Widgetbook-подход)

### Ярус 2 · packages/design/localization_shared (общие строки)
- packages/design/localization_shared/pubspec.yaml — # ARB общих строк экосистемы
- packages/design/localization_shared/l10n.yaml — # конфиг gen-l10n: arb-dir, template ky, output-класс
- packages/design/localization_shared/lib/localization_shared.dart — barrel: публичный API общих строк
- packages/design/localization_shared/lib/l10n/app_ky.arb — общие строки: template-локаль ky (эталон полноты)
- packages/design/localization_shared/lib/l10n/app_ru.arb — общие строки: ru
- packages/design/localization_shared/lib/l10n/app_en.arb — общие строки: en

### Ярус 3 · packages/core (общие Flutter-МЕХАНИЗМЫ всех приложений)
- packages/core/pubspec.yaml — # общие механизмы: router, di, l10n, theme, error, deeplinks, notifications, logging, app-shell
- packages/core/lib/core.dart — barrel: публичный API пакета core
- packages/core/lib/di/injection.dart — база GetIt + configureDependencies(env); подключение модулей фич снаружи
- packages/core/lib/di/register_module.dart — провайдеры Dio · БД · secure storage
- packages/core/lib/router/app_router.dart — механизм go_router: сборка, refreshListenable; список маршрутов подаёт приложение
- packages/core/lib/router/route_guard.dart — guard: нет сессии → /login, чужая роль → /forbidden
- packages/core/lib/l10n/locale_cubit.dart — LocaleCubit (hydrated): переключатель языка, правило «ky — эталон»
- packages/core/lib/l10n/localizations_delegate_builder.dart — сборщик делегатов: общий + делегат каждой фичи
- packages/core/lib/theme/theme_cubit.dart — ThemeCubit (light/dark, hydrated) + применение токенов design_system
- packages/core/lib/error/failure_to_message.dart — перевод Failure в человеческий текст (ключи из localization_shared)
- packages/core/lib/error/error_presenter.dart — глобальный презентер ошибок
- packages/core/lib/deeplinks/deeplink_parser.dart — push/URI → валидация → router.go(location)
- packages/core/lib/notifications/notifications_service.dart — FCM: init, каналы, handlers → deeplinks/sync
- packages/core/lib/logging/app_logger_impl.dart — реализация логгера из foundation + PII-маскирование
- packages/core/lib/widgets/app_shell.dart — ScaffoldWithNavBar для ShellRoute + connectivity-баннер

### Ярус 4 · packages/features/feature_appointments — ЭТАЛОННАЯ ФИЧА (структуру копируют все остальные)
- packages/features/feature_appointments/pubspec.yaml — # эталонная фича: запись к врачу
- packages/features/feature_appointments/l10n.yaml — # конфиг gen-l10n фичи: template ky
- packages/features/feature_appointments/lib/feature_appointments.dart — barrel: наружу только page · routes · di · нужные entities (НЕ data, НЕ bloc)
- packages/features/feature_appointments/lib/di/appointments_module.dart — @InjectableInit.microPackage → AppointmentsPackageModule
- packages/features/feature_appointments/lib/routes/appointments_routes.dart — константы путей + List<GoRoute> (собственность фичи)
- packages/features/feature_appointments/lib/l10n/appointments_ky.arb — строки фичи: template ky
- packages/features/feature_appointments/lib/l10n/appointments_ru.arb — строки фичи: ru
- packages/features/feature_appointments/lib/l10n/appointments_en.arb — строки фичи: en
- packages/features/feature_appointments/lib/domain/entities/appointment.dart — Appointment: plain Dart + Equatable, без fromJson, с полем SyncStatus
- packages/features/feature_appointments/lib/domain/value_objects/slot_time.dart — VO SlotTime: не в прошлом, шаг 15 минут (валидация в конструкторе)
- packages/features/feature_appointments/lib/domain/value_objects/policy_number.dart — VO PolicyNumber: номер полиса с инвариантом
- packages/features/feature_appointments/lib/domain/repositories/appointments_repository.dart — контракт репозитория (точка Dependency Inversion)
- packages/features/feature_appointments/lib/domain/usecases/watch_appointments.dart — WatchAppointments (StreamUseCase): реактивное офлайн-чтение
- packages/features/feature_appointments/lib/domain/usecases/book_appointment.dart — BookAppointment: валидация VO + политика записи + вызов контракта
- packages/features/feature_appointments/lib/domain/usecases/cancel_appointment.dart — CancelAppointment: отмена записи
- packages/features/feature_appointments/lib/domain/failures/booking_failure.dart — доменные отказы: SlotTakenFailure, ClinicClosedFailure (расширяют Failure)
- packages/features/feature_appointments/lib/data/datasources/appointments_api.dart — Retrofit @RestApi: все эндпоинты фичи в одном файле
- packages/features/feature_appointments/lib/data/datasources/appointments_remote_data_source.dart — abstract + impl: обёртка api, DioException → AppException
- packages/features/feature_appointments/lib/data/datasources/appointments_local_data_source.dart — abstract + impl: обёртка DAO, watch(), транзакция «сущность(pending) + outbox»
- packages/features/feature_appointments/lib/data/models/appointment_model.dart — DTO: Freezed + json_serializable (tolerant reader: unknownEnumValue → .unknown)
- packages/features/feature_appointments/lib/data/models/slot_model.dart — DTO слота
- packages/features/feature_appointments/lib/data/mappers/appointment_mapper.dart — единственное место конверсий: DTO ↔ Entity, Drift-row ↔ Model
- packages/features/feature_appointments/lib/data/repositories/appointments_repository_impl.dart — реализация контракта: оркестратор источников, единственный владелец офлайн-логики
- packages/features/feature_appointments/lib/data/repositories/appointments_repository_mock.dart — тот же контракт на фикстурах (dev-DI, демо без бэкенда)
- packages/features/feature_appointments/lib/presentation/bloc/appointments_bloc.dart — AppointmentsBloc: подписка на watch() через emit.forEach, трансформеры
- packages/features/feature_appointments/lib/presentation/bloc/appointments_event.dart — события (прошедшее время): SubscriptionRequested, BookPressed, CancelPressed (part)
- packages/features/feature_appointments/lib/presentation/bloc/appointments_state.dart — состояние: один Freezed-класс + enum Status (part)
- packages/features/feature_appointments/lib/presentation/page/appointments_page.dart — единственное место wiring: BlocProvider создаёт bloc из DI
- packages/features/feature_appointments/lib/presentation/view/appointments_view.dart — только вёрстка и dispatch: BlocBuilder/Listener, switch по состоянию
- packages/features/feature_appointments/lib/presentation/widgets/appointment_card.dart — тупой компонент: данные параметрами, действия колбэками (о Bloc не знает)
- packages/features/feature_appointments/lib/presentation/widgets/slot_picker.dart — тупой компонент выбора слота
- packages/features/feature_appointments/test/domain/usecases/book_appointment_test.dart — тест use case на mock-контракте
- packages/features/feature_appointments/test/data/mappers/appointment_mapper_test.dart — тест маппера (максимум покрытия: даты, enum, null)
- packages/features/feature_appointments/test/presentation/bloc/appointments_bloc_test.dart — blocTest: событие → состояния; droppable на двойной submit

### Ярус 4 · packages/features/feature_auth (вход, сессия, роли — нужна всем приложениям)
- packages/features/feature_auth/pubspec.yaml — # фича авторизации: вход, сессия, роли, гос-SSO
- packages/features/feature_auth/l10n.yaml — # конфиг gen-l10n фичи: template ky
- packages/features/feature_auth/lib/feature_auth.dart — barrel: наружу page · routes · di · AuthBloc-стрим статуса (его слушает guard)
- packages/features/feature_auth/lib/di/auth_module.dart — @InjectableInit.microPackage → AuthPackageModule
- packages/features/feature_auth/lib/routes/auth_routes.dart — пути + List<GoRoute>: login, pin, biometrics
- packages/features/feature_auth/lib/l10n/auth_ky.arb — строки фичи: template ky
- packages/features/feature_auth/lib/l10n/auth_ru.arb — строки фичи: ru
- packages/features/feature_auth/lib/l10n/auth_en.arb — строки фичи: en
- packages/features/feature_auth/lib/domain/entities/user.dart — User: plain Dart + Equatable
- packages/features/feature_auth/lib/domain/entities/role.dart — Role: citizen · doctor · ministry_staff (+ Permissions)
- packages/features/feature_auth/lib/domain/value_objects/pin_code.dart — VO PinCode: инвариант PIN
- packages/features/feature_auth/lib/domain/repositories/auth_repository.dart — контракт репозитория авторизации
- packages/features/feature_auth/lib/domain/usecases/sign_in.dart — SignIn: вход через гос-SSO (OIDC + PKCE)
- packages/features/feature_auth/lib/domain/usecases/sign_out.dart — SignOut: глобальный logout
- packages/features/feature_auth/lib/domain/usecases/watch_auth_status.dart — WatchAuthStatus (StreamUseCase): поток статуса сессии для guard
- packages/features/feature_auth/lib/domain/failures/auth_failure.dart — доменные отказы авторизации
- packages/features/feature_auth/lib/data/datasources/auth_api.dart — Retrofit @RestApi: эндпоинты авторизации
- packages/features/feature_auth/lib/data/datasources/auth_remote_data_source.dart — abstract + impl: обёртка api, маппинг ошибок
- packages/features/feature_auth/lib/data/datasources/auth_local_data_source.dart — abstract + impl: токены в secure storage (access — в памяти, refresh — с ротацией)
- packages/features/feature_auth/lib/data/models/user_model.dart — DTO пользователя
- packages/features/feature_auth/lib/data/models/token_model.dart — DTO пары токенов
- packages/features/feature_auth/lib/data/mappers/user_mapper.dart — конверсии DTO ↔ Entity
- packages/features/feature_auth/lib/data/repositories/auth_repository_impl.dart — реализация контракта авторизации
- packages/features/feature_auth/lib/data/repositories/auth_repository_mock.dart — тот же контракт на фикстурах (dev без SSO)
- packages/features/feature_auth/lib/presentation/bloc/auth_bloc.dart — AuthBloc: события сессии → статусы
- packages/features/feature_auth/lib/presentation/bloc/auth_event.dart — события (прошедшее время) (part)
- packages/features/feature_auth/lib/presentation/bloc/auth_state.dart — состояние сессии (part)
- packages/features/feature_auth/lib/presentation/page/login_page.dart — wiring: BlocProvider создаёт AuthBloc из DI
- packages/features/feature_auth/lib/presentation/view/login_view.dart — вёрстка и dispatch экрана входа
- packages/features/feature_auth/lib/presentation/widgets/pin_field.dart — тупой компонент PIN (исключён из семантики: скринридер не зачитывает секрет)
- packages/features/feature_auth/lib/presentation/widgets/biometric_button.dart — тупой компонент биометрии (local_auth)
- packages/features/feature_auth/test/domain/usecases/sign_in_test.dart — тест use case входа на mock-контракте
- packages/features/feature_auth/test/data/mappers/user_mapper_test.dart — тест маппера пользователя
- packages/features/feature_auth/test/presentation/bloc/auth_bloc_test.dart — blocTest потока статуса сессии

### Ярус 4 · packages/features/feature_medical_records (мед-карта: citizen + doctor, ministry read-only)
- packages/features/feature_medical_records/pubspec.yaml — # фича мед-карты: амбулаторная карта, вложения, аудит доступа
- packages/features/feature_medical_records/l10n.yaml — # конфиг gen-l10n фичи: template ky
- packages/features/feature_medical_records/lib/feature_medical_records.dart — barrel: наружу page · routes · di · нужные entities
- packages/features/feature_medical_records/lib/di/medical_records_module.dart — @InjectableInit.microPackage → MedicalRecordsPackageModule
- packages/features/feature_medical_records/lib/routes/medical_records_routes.dart — пути + List<GoRoute> мед-карты
- packages/features/feature_medical_records/lib/l10n/medical_records_ky.arb — строки фичи: template ky
- packages/features/feature_medical_records/lib/l10n/medical_records_ru.arb — строки фичи: ru
- packages/features/feature_medical_records/lib/l10n/medical_records_en.arb — строки фичи: en
- packages/features/feature_medical_records/lib/domain/entities/medical_record.dart — MedicalRecord: plain Dart + Equatable, с SyncStatus
- packages/features/feature_medical_records/lib/domain/entities/attachment.dart — Attachment: вложение (снимок/PDF) — ссылка, не блоб
- packages/features/feature_medical_records/lib/domain/value_objects/record_id.dart — VO идентификатора записи
- packages/features/feature_medical_records/lib/domain/repositories/medical_records_repository.dart — контракт репозитория мед-карты
- packages/features/feature_medical_records/lib/domain/usecases/watch_medical_record.dart — WatchMedicalRecord (StreamUseCase): карта открывается офлайн
- packages/features/feature_medical_records/lib/domain/usecases/upload_attachment.dart — UploadAttachment: вложение через файловый конвейер (не outbox)
- packages/features/feature_medical_records/lib/domain/failures/medical_records_failure.dart — доменные отказы мед-карты
- packages/features/feature_medical_records/lib/data/datasources/medical_records_api.dart — Retrofit @RestApi: эндпоинты мед-карты
- packages/features/feature_medical_records/lib/data/datasources/medical_records_remote_data_source.dart — abstract + impl: обёртка api, маппинг ошибок
- packages/features/feature_medical_records/lib/data/datasources/medical_records_local_data_source.dart — abstract + impl: обёртка DAO, watch(), запись в audit_log при просмотре
- packages/features/feature_medical_records/lib/data/models/medical_record_model.dart — DTO мед-записи (tolerant reader)
- packages/features/feature_medical_records/lib/data/models/attachment_model.dart — DTO вложения
- packages/features/feature_medical_records/lib/data/mappers/medical_record_mapper.dart — конверсии DTO ↔ Entity
- packages/features/feature_medical_records/lib/data/repositories/medical_records_repository_impl.dart — реализация контракта: офлайн-чтение, ролевые срезы, аудит
- packages/features/feature_medical_records/lib/data/repositories/medical_records_repository_mock.dart — тот же контракт на фикстурах
- packages/features/feature_medical_records/lib/presentation/bloc/medical_records_bloc.dart — MedicalRecordsBloc: подписка на watch()
- packages/features/feature_medical_records/lib/presentation/bloc/medical_records_event.dart — события (прошедшее время) (part)
- packages/features/feature_medical_records/lib/presentation/bloc/medical_records_state.dart — состояние мед-карты (part)
- packages/features/feature_medical_records/lib/presentation/page/medical_record_page.dart — wiring: BlocProvider создаёт bloc из DI
- packages/features/feature_medical_records/lib/presentation/view/medical_record_view.dart — вёрстка и dispatch мед-карты
- packages/features/feature_medical_records/lib/presentation/widgets/record_card.dart — тупой компонент карточки записи
- packages/features/feature_medical_records/lib/presentation/widgets/attachment_tile.dart — тупой компонент вложения
- packages/features/feature_medical_records/test/domain/usecases/watch_medical_record_test.dart — тест use case чтения на mock-контракте
- packages/features/feature_medical_records/test/data/mappers/medical_record_mapper_test.dart — тест маппера мед-записи
- packages/features/feature_medical_records/test/presentation/bloc/medical_records_bloc_test.dart — blocTest мед-карты

---

## ОТЧЁТ (выведи в конце работы)
1. Дерево созданного репозитория (папки + файлы).
2. Числа: сколько папок, сколько файлов создано, сколько `.gitkeep` удалено.
3. Любые расхождения между манифестом и тем, что уже было в репозитории.
4. Открытые вопросы владельцу (если в манифесте что-то показалось неоднозначным).
5. Явное подтверждение: «рабочего кода не писал, зависимостей и версий не добавлял,
   pub get / build_runner / flutter create / git не запускал».

## СТОП
После отчёта — ОСТАНОВИСЬ. Не переходи к написанию кода, pubspec-зависимостей или сборке.
Жди проверки владельцем.
