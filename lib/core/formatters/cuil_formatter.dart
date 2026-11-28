import 'package:flutter/services.dart';

/// Formateador automático para CUIL argentino: `XX-XXXXXXXX-X` (11 dígitos).
///
/// Inserta automáticamente los guiones mientras el usuario escribe y
/// maneja borrados y pegados de texto limpiamente.
class CuilInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digitsOnly = newValue.text.replaceAll(RegExp(r'\D'), '');
    final truncated = digitsOnly.length > 11 ? digitsOnly.substring(0, 11) : digitsOnly;

    final buffer = StringBuffer();
    for (int i = 0; i < truncated.length; i++) {
      if (i == 2 || i == 10) {
        buffer.write('-');
      }
      buffer.write(truncated[i]);
    }

    final formattedText = buffer.toString();

    return TextEditingValue(
      text: formattedText,
      selection: TextSelection.collapsed(offset: formattedText.length),
    );
  }
}
