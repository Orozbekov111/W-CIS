import 'package:flutter/material.dart';

/// Поле ввода экосистемы. Все тексты (label, ошибка, подсказка) приходят снаружи из ARB.
/// Для секретов (PIN/OTP) используйте `sensitive: true` — без автозаполнения и подсказок
/// клавиатуры (MASVS-STORAGE: секрет не оседает в клавиатурном кэше).
class MqTextField extends StatelessWidget {
  const MqTextField({
    required this.label,
    this.controller,
    this.errorText,
    this.helperText,
    this.keyboardType,
    this.sensitive = false,
    this.enabled = true,
    this.onChanged,
    super.key,
  });

  final String label;
  final TextEditingController? controller;
  final String? errorText;
  final String? helperText;
  final TextInputType? keyboardType;
  final bool sensitive;
  final bool enabled;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      enabled: enabled,
      onChanged: onChanged,
      keyboardType: keyboardType,
      obscureText: sensitive,
      enableSuggestions: !sensitive,
      autocorrect: !sensitive,
      autofillHints: sensitive ? null : const [],
      decoration: InputDecoration(
        labelText: label,
        errorText: errorText,
        helperText: helperText,
      ),
    );
  }
}
