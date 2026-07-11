import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:localization_shared/localization_shared.dart';

/// Сборка `localizationsDelegates` приложения: общий словарь + делегаты фич
/// (их подаёт wiring) + глобальные Flutter-делегаты. Локаль ky поддержана
/// Flutter из коробки (MaterialLocalizationKy) — fallback не нужен (ADR-010).
abstract final class LocalizationsDelegateBuilder {
  static List<LocalizationsDelegate<Object?>> build({
    List<LocalizationsDelegate<Object?>> featureDelegates = const [],
  }) => [
    SharedLocalizations.delegate,
    ...featureDelegates,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ];
}
