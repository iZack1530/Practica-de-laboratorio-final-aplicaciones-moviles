import 'package:flutter/services.dart';

/// Convierte a mayúsculas mientras el operador escribe el código.
class FormateadorMayusculas extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue valorAnterior,
    TextEditingValue valorNuevo,
  ) =>
      valorNuevo.copyWith(text: valorNuevo.text.toUpperCase());
}
