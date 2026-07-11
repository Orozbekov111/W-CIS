import 'package:flutter/widgets.dart';

/// Радиусы скругления.
abstract final class MqRadii {
  static const sm = Radius.circular(8);
  static const md = Radius.circular(12);
  static const lg = Radius.circular(16);

  static const BorderRadius card = BorderRadius.all(md);
  static const BorderRadius field = BorderRadius.all(sm);
}
