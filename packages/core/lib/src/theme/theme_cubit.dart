import 'package:flutter/material.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

/// Тумблер темы (light/dark/system), переживает перезапуск.
/// Сами темы — AppTheme из design_system; приложение лишь применяет state.
class ThemeCubit extends HydratedCubit<ThemeMode> {
  ThemeCubit() : super(ThemeMode.system);

  void setMode(ThemeMode mode) => emit(mode);

  @override
  ThemeMode? fromJson(Map<String, dynamic> json) {
    final name = json['mode'] as String?;
    return ThemeMode.values.asNameMap()[name] ?? ThemeMode.system;
  }

  @override
  Map<String, dynamic> toJson(ThemeMode state) => {'mode': state.name};
}
