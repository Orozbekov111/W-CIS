---
status: active
verified: 2026-07-18
---

# 013. Локальный замок: PIN + биометрия в feature_auth

Дата: 2026-07-13 · Статус: accepted

## Контекст

Всем четырём приложениям экосистемы нужен локальный замок: PIN-код как
обязательный фундамент и биометрия (Face ID / отпечаток / радужка) как
опциональный ускоритель. Бэкенд (гос-SSO Түндүк) ещё не готов — замок обязан
быть полностью офлайновым и не зависеть от серверной авторизации; SSO-срез
позже ляжет в ту же `feature_auth`, не переделывая замок.

Ключевые вопросы: где хранить PIN и как; как вести себя на устройствах
с разным набором сенсоров (Face ID без отпечатка и наоборот);
как защититься от перебора; как не оверинжинирить первый срез.

## Источники

| Источник (URL) | Тип | Вывод |
|---|---|---|
| pub.dev/packages/local_auth (v3.0.2, flutter.dev) | A | `isDeviceSupported`/`canCheckBiometrics`/`getAvailableBiometrics`/`authenticate`; рекомендация пакета — проверять наличие ЛЮБОЙ биометрии, не завязываться на тип; тип — только для UI |
| pub.dev/packages/local_auth_android (v2.0.9) | A | Требования wiring apps: permission `USE_BIOMETRIC`, `FlutterFragmentActivity`, тема `Theme.AppCompat.DayNight` |
| pub.dev/packages/flutter_secure_storage (v10.3.1) | A | Keychain (iOS) / Keystore-backed AES-GCM (Android 6+); верификатор PIN хранится здесь |
| mas.owasp.org/MASTG — Testing Local Authentication | A | PIN — только производный верификатор (KDF), не открытый текст; anti-brute-force обязателен; биометрия — платформенные API |
| cheatsheetseries.owasp.org — Password Storage Cheat Sheet | A | PBKDF2-HMAC-SHA256 ≥ 310k итераций (контекст серверных баз паролей); Argon2id — первый выбор |
| NIST SP 800-63B | A | Минимум 10k итераций PBKDF2 для memorized secrets |
| pub.dev/packages/pointycastle (v4.0.0, bouncycastle.org) | A/B | PBKDF2 в чистом Dart от порта BouncyCastle — авторитетнее форков `cryptography_*` |

**Противоречие A↔A (зафиксировано, решение ниже):** OWASP CS требует 310k+
итераций, NIST — минимум 10k. Контекст OWASP — офлайн-перебор серверной базы;
у нас верификатор в hardware-backed Keystore/Keychain (извлечение = компрометация
устройства), а перебор 4-значного пространства (10^4) не остановит никакой
разумный KDF — реальная защита по MASTG — лимит попыток. Чистый Dart на 310k
итераций даёт секунды на каждую разблокировку (UX-неприемлемо).

## Решение

1. **Всё — внутри `feature_auth`** (никаких копий по приложениям): одна фича
   подключается composition root-ами всех четырёх приложений.
2. **PIN — фундамент, биометрия — opt-in ускоритель поверх.** Устройство без
   сенсоров работает на PIN; вид биометрии влияет только на иконку/подпись
   (`BiometricSupport.primaryKind`), решение «можно ли» — по availability.
   **Длина PIN — 4 цифры (явное решение владельца, 2026-07-13).** Пространство
   10^4 компенсируется прогрессивным локаутом (п. 4) и hardware-backed
   хранением верификатора; длина — константа `PinCode.length`, UI и l10n
   параметризованы ею (смена длины = правка одной константы + новый ADR).
3. **Хранение:** PIN не хранится. `PinRecord{salt, verifier, iterations, version}`
   в secure storage; verifier = PBKDF2-HMAC-SHA256(pin, salt=32Б случайная),
   **iterations = 150 000** (>> NIST-минимума; ~сотни мс в `Isolate.run`, UI не
   блокируется). Константа versioned (`version: 1`) — смена параметров = миграция
   при следующей установке PIN. Сравнение — константное время.
4. **Anti-brute-force (MASTG):** 5 попыток → локаут 30 с, каждая следующая
   неудача ×2, потолок 30 мин; счётчики в secure storage; активный локаут
   отбивает даже верный PIN; отмена биометрии попытку НЕ тратит.
5. **Биометрия:** `local_auth.authenticate(biometricOnly: true)` — системный
   код устройства НЕ обходит наш замок; включение — только при установленном
   PIN и живой биометрии.
6. **Секреты вне логов:** ввод цифр — эфемерный буфер view; события/params
   с PIN маскируют `toString`; VO `PinCode` не печатает значение
   (Bloc-observer/Talker не увидят секрет — эталон §15).
7. **Статус замка** — `Stream<LockStatus>` (notConfigured/locked/unlocked)
   из репозитория; guard роутера приложений слушает его через
   `reevaluateListenable`; `LockApp` — политика запирания при уходе в фон
   (таймер — wiring приложений, отдельный срез).
8. **Смена PIN на запертом замке запрещена** (PermissionFailure) — разблокировка
   обязательна.
9. **PinRecord — ручной JSON, не Freezed:** инвариант «Freezed только DTO»
   относится к серверным контрактам; это внутренний формат устройства
   (30 строк + тест). Серверные DTO среза SSO будут Freezed.
10. **DI-окружения:** `AppLockRepositoryImpl` — env prod/staging,
    `AppLockRepositoryMock` — env dev (демо и widget-тесты без сенсоров).

Файлы: `packages/features/feature_auth/` (domain/data/presentation/di/routes/l10n
+ тесты, 91 зелёный); узел атласа `f-auth`; эталон §12.8/§15.

## Последствия

- ✅ Замок работает на всех устройствах: Face ID-only, отпечаток-only, без сенсоров.
- ✅ SSO-срез ляжет поверх, не трогая замок: контракты разделены
  (`AppLockRepository` ≠ `AuthRepository`).
- ✅ Первый боевой код яруса фич — задаёт фактуру эталона (bloc/page/view/widgets,
  part-файлы, микро-роутер auto_route, микропакет injectable, gen-l10n ky/ru/en).
- ⚠️ Wiring приложений — отдельный срез: guard + reevaluateListenable, авто-lock
  по фону/неактивности, Android-манифесты (`USE_BIOMETRIC`, FragmentActivity),
  iOS `NSFaceIDUsageDescription`.
- ⚠️ 150k итераций — компромисс UX↔OWASP; бенчмарк-тест в CI сторожит время;
  усиление (обёртка ключа БД PIN-ом, crypto-bound биометрия Keystore) — кандидат
  на следующий ADR при требовании регулятора.
- ⚠️ ky-строки ARB написаны без носителя языка — требуют вычитки владельцем.
- ⚠️ «Забыл PIN» без SSO = переустановка (данные под ключом БД не восстановимы
  иначе); после SSO появится сброс через повторный вход.
