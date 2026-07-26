---
status: active
verified: 2026-07-18
---

# CLAUDE.md — фича `feature_auth` (вход, сессия, роли)

> Локальный закон зоны. Загружается ИИ-агентом при работе с файлами этой папки — **вместе** с корневой конституцией `/CLAUDE.md` (она главнее) . Конфликт уровней → побеждает корень. Неоднозначность → короткий вопрос владельцу, не догадка.

## Что делает
Вход через гос-SSO (Түндүк, OIDC + PKCE), PIN + биометрия как локальный замок, роли и сессия. Нужна всем приложениям; редкая фича со 100% переиспользованием (данные + сценарии + UI).

## Предметные правила (безопасность — MASVS AUTH)
- Access-токен — ТОЛЬКО в памяти; refresh — в secure storage, **с ротацией**. Persistent-хранение access — reject.
- Экспортирует стрим статуса сессии (`WatchAuthStatus`/AuthBloc) — его слушает guard роутера каждого приложения (refreshListenable).
- Глобальный logout: инициируется отсюда (в т.ч. по неудаче refresh из networking) — очистка токенов, БД-ключи не трогаются.
- RBAC: роль проверяется на клиенте (guard — UX) и ОБЯЗАТЕЛЬНО на сервере (безопасность). Роли: citizen · doctor · ministry_staff.
- `PinField` исключён из семантики (скринридер не зачитывает секрет); биометрия — через local_auth в data-слое.
- Авто-logout по неактивности — политика в use case, таймер — деталь data/presentation.

## Локальный замок (реализован — ADR-013; менять только через новый ADR)
- Контракты разделены: `AppLockRepository` (замок, офлайн) ≠ `AuthRepository` (SSO-сессия). SSO-срез НЕ трогает замок.
- PIN (4 цифры — решение владельца, VO `PinCode`: тривиальные комбинации reject) — фундамент; биометрия — opt-in поверх PIN. Вид сенсора → только иконка/подпись (`primaryKind`); «можно ли» — по availability.
- PIN НЕ хранится: `PinRecord{salt, verifier, iterations, version}` в secure storage; PBKDF2-HMAC-SHA256 · 150k итераций · `Isolate.run` · сравнение в константное время. Смена параметров KDF = новая `version` + ADR.
- Anti-brute-force: 5 попыток → локаут 30с, ×2 за следующую, потолок 30 мин; активный локаут отбивает и верный PIN; отмена биометрии попытку НЕ тратит.
- `authenticate(biometricOnly: true)` всегда — системный код устройства замок не обходит. Смена PIN на запертом замке — reject (PermissionFailure).
- Секреты вне логов: буфер цифр — эфемерное состояние view (НЕ Bloc); события/params с PIN маскируют `toString`; PIN в состояниях Bloc — reject на ревью.
- DI: Impl — env prod/staging, Mock — env dev. Блоки — @injectable (factory), остальное — @lazySingleton.
- Wiring приложений (отдельный срез): guard + reevaluateListenable на `WatchLockStatus`, авто-`LockApp` по фону/неактивности, Android `USE_BIOMETRIC` + FlutterFragmentActivity + тема AppCompat, iOS `NSFaceIDUsageDescription`.
- ky-строки ARB замка требуют вычитки носителем (пометка ADR-013).

## Анатомия
Копия эталона 1:1 — правила в `/packages/features/CLAUDE.md`.

## Связи
Атлас: `f-auth`, узел `security` (AUTH); эталон: §12.8, §15.
