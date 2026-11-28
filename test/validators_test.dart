import 'package:flutter_test/flutter_test.dart';
import 'package:inscripcion_eet31k00/core/validators/validator.dart';

void main() {
  group('Validators.password', () {
    test('acepta una contraseña válida', () {
      expect(Validators.password('Abcdef1!'), isNull);
    });

    test('rechaza menos de 8 caracteres', () {
      expect(Validators.password('Abc1!'), isNotNull);
    });

    test('rechaza más de 16 caracteres', () {
      expect(Validators.password('Abcdefghijklmnop1!'), isNotNull);
    });

    test('rechaza si no tiene mayúscula', () {
      expect(Validators.password('abcdef1!'), isNotNull);
    });

    test('rechaza si no tiene minúscula', () {
      expect(Validators.password('ABCDEF1!'), isNotNull);
    });

    test('rechaza si no tiene número', () {
      expect(Validators.password('Abcdefg!'), isNotNull);
    });

    test('rechaza si no tiene carácter especial del conjunto', () {
      expect(Validators.password('Abcdefg1'), isNotNull);
    });

    test('rechaza si contiene espacios', () {
      expect(Validators.password('Abcdef 1!'), isNotNull);
    });

    test('acepta el carácter especial ñ del conjunto', () {
      expect(Validators.password('Abcdef1ñ'), isNull);
    });

    test('rechaza carácter especial fuera del conjunto', () {
      expect(Validators.password('Abcdef1+'), isNotNull);
    });
  });

  group('Validators.confirmPassword', () {
    test('acepta cuando coinciden', () {
      expect(Validators.confirmPassword('Abcdef1!', 'Abcdef1!'), isNull);
    });

    test('rechaza cuando no coinciden', () {
      expect(Validators.confirmPassword('Abcdef1!', 'Abcdef2!'), isNotNull);
    });

    test('rechaza confirmación vacía', () {
      expect(Validators.confirmPassword('Abcdef1!', ''), isNotNull);
    });
  });

  group('Validators.telefono', () {
    test('acepta vacío (opcional)', () {
      expect(Validators.telefono(''), isNull);
      expect(Validators.telefono(null), isNull);
    });

    test('acepta hasta 11 dígitos', () {
      expect(Validators.telefono('38712345678'), isNull);
    });

    test('rechaza más de 11 dígitos', () {
      expect(Validators.telefono('387123456789'), isNotNull);
    });

    test('rechaza caracteres no numéricos', () {
      expect(Validators.telefono('387-1234567'), isNotNull);
    });
  });

  group('Validators.fecha', () {
    test('acepta fecha pasada válida', () {
      expect(Validators.fecha('2010-08-20'), isNull);
    });

    test('rechaza formato inválido', () {
      expect(Validators.fecha('20/08/2010'), isNotNull);
    });

    test('rechaza fecha inexistente', () {
      expect(Validators.fecha('2026-02-30'), isNotNull);
    });

    test('rechaza fecha futura', () {
      expect(
        Validators.fecha('2099-01-01', now: DateTime(2026, 1, 1)),
        isNotNull,
      );
    });

    test('rechaza vacío', () {
      expect(Validators.fecha(''), isNotNull);
    });
  });

  group('Validators.isAdult', () {
    test('18 años cumplidos devuelve true', () {
      expect(
        Validators.isAdult(DateTime(2008, 8, 20), DateTime(2026, 8, 20)),
        isTrue,
      );
    });

    test('un día antes de cumplir 18 devuelve false', () {
      expect(
        Validators.isAdult(DateTime(2008, 8, 20), DateTime(2026, 8, 19)),
        isFalse,
      );
    });

    test('nacido el 29/02 cumple el 28/02 en año no bisiesto', () {
      // 2008 es bisiesto; a los 18 (2026, no bisiesto) cumple el 28/02.
      expect(
        Validators.isAdult(DateTime(2008, 2, 29), DateTime(2026, 2, 27)),
        isFalse,
      );
      expect(
        Validators.isAdult(DateTime(2008, 2, 29), DateTime(2026, 2, 28)),
        isTrue,
      );
    });
  });

  group('Validators.fechaAdulto', () {
    test('acepta fecha válida de mayor de 18', () {
      expect(
        Validators.fechaAdulto('2000-08-20', now: DateTime(2026, 1, 1)),
        isNull,
      );
    });

    test('rechaza menor de 18', () {
      expect(
        Validators.fechaAdulto('2010-08-20', now: DateTime(2026, 1, 1)),
        isNotNull,
      );
    });

    test('rechaza fecha futura', () {
      expect(
        Validators.fechaAdulto('2099-01-01', now: DateTime(2026, 1, 1)),
        isNotNull,
      );
    });

    test('rechaza formato inválido', () {
      expect(Validators.fechaAdulto('20/08/2000'), isNotNull);
    });

    test('rechaza vacío', () {
      expect(Validators.fechaAdulto(''), isNotNull);
    });
  });
}
