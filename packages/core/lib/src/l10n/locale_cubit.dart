import 'dart:ui';

import 'package:hydrated_bloc/hydrated_bloc.dart';

/// Переключатель языка (переживает перезапуск). ky — гос-язык и дефолт;
/// список локалей един для всех приложений (ARB-template — тоже ky, §10.2).
class LocaleCubit extends HydratedCubit<Locale> {
  LocaleCubit() : super(defaultLocale);

  static const defaultLocale = Locale('ky');
  static const supported = [Locale('ky'), Locale('ru'), Locale('en')];

  void setLocale(Locale locale) {
    if (supported.contains(locale)) emit(locale);
  }

  @override
  Locale? fromJson(Map<String, dynamic> json) {
    final code = json['code'] as String?;
    return supported.firstWhere(
      (l) => l.languageCode == code,
      orElse: () => defaultLocale,
    );
  }

  @override
  Map<String, dynamic> toJson(Locale state) => {'code': state.languageCode};
}
