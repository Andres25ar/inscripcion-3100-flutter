import 'package:flutter_test/flutter_test.dart';
import 'package:inscripcion_eet31k00/core/formatters/cuil_formatter.dart';

void main() {
  group('CuilInputFormatter', () {
    late CuilInputFormatter formatter;

    setUp(() {
      formatter = CuilInputFormatter();
    });

    test('agrega guión después de los primeros 2 dígitos', () {
      const oldValue = TextEditingValue(text: '20');
      const newValue = TextEditingValue(text: '201');

      final result = formatter.formatEditUpdate(oldValue, newValue);

      expect(result.text, '20-1');
    });

    test('agrega segundo guión después de los 10 dígitos (2+8)', () {
      const oldValue = TextEditingValue(text: '20-12345678');
      const newValue = TextEditingValue(text: '20-123456789');

      final result = formatter.formatEditUpdate(oldValue, newValue);

      expect(result.text, '20-12345678-9');
    });

    test('formatea correctamente 11 dígitos pegados sin guiones', () {
      const oldValue = TextEditingValue.empty;
      const newValue = TextEditingValue(text: '20501234567');

      final result = formatter.formatEditUpdate(oldValue, newValue);

      expect(result.text, '20-50123456-7');
    });

    test('tolera texto pegado que ya contiene guiones o espacios', () {
      const oldValue = TextEditingValue.empty;
      const newValue = TextEditingValue(text: ' 20 - 50123456 - 7 ');

      final result = formatter.formatEditUpdate(oldValue, newValue);

      expect(result.text, '20-50123456-7');
    });

    test('limita el ingreso a un máximo de 11 dígitos', () {
      const oldValue = TextEditingValue(text: '20-50123456-7');
      const newValue = TextEditingValue(text: '20-50123456-7999');

      final result = formatter.formatEditUpdate(oldValue, newValue);

      expect(result.text, '20-50123456-7');
    });

    test('permite borrar caracteres limpiamente', () {
      const oldValue = TextEditingValue(text: '20-1');
      const newValue = TextEditingValue(text: '20-');

      final result = formatter.formatEditUpdate(oldValue, newValue);

      expect(result.text, '20');
    });
  });
}
