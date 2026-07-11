/// Валидаторы форматов Кыргызстана (эталон §6.7). Проверяют ФОРМАТ, не существование:
/// подлинность ИНН/номера подтверждает только сервер.
abstract final class KgValidators {
  static final _inn = RegExp(r'^[12]\d{13}$');
  static final _phone = RegExp(r'^\+996[2-9]\d{8}$');

  /// ИНН КР: 14 цифр, первая — 1 или 2 (код пола в гос-формате).
  static bool isValidInn(String value) => _inn.hasMatch(value);

  /// Телефон КР в E.164: +996 и 9 цифр (зоны 2xx–9xx: мобильные и городские).
  static bool isValidPhone(String value) => _phone.hasMatch(value);
}
