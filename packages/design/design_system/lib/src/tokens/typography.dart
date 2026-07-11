import 'package:flutter/material.dart';

/// Типографика: родная M3-шкала (2021) без переопределений — системный масштаб
/// шрифта пользователя уважается автоматически (textScaler не трогаем нигде).
/// Любая будущая кастомизация шрифтов — только в этом файле.
abstract final class MqTypography {
  /// null → ThemeData использует дефолтную M3 TextTheme.
  static TextTheme? resolve() => null;
}
