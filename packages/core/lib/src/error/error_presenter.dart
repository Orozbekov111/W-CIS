import 'package:flutter/material.dart';

/// Единая точка показа ошибок поверх любого экрана: bootstrap передаёт
/// [messengerKey] в `MaterialApp.scaffoldMessengerKey`, дальше любой слой
/// показывает уже переведённый текст (перевод — FailureToMessage).
final class ErrorPresenter {
  const ErrorPresenter(this.messengerKey);

  final GlobalKey<ScaffoldMessengerState> messengerKey;

  void show(String message) {
    // ScaffoldMessenger ставит снек-бары в очередь: без сброса текущего серия
    // ошибок показывалась бы поочерёдно с задержкой — нам нужна сразу последняя.
    messengerKey.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
