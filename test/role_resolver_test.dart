import 'package:flutter_test/flutter_test.dart';
import 'package:inscripcion_eet31k00/data/models/auth/role_resolver.dart';

void main() {
  group('resolveEffectiveRole', () {
    test('normaliza el prefijo ROLE_', () {
      expect(resolveEffectiveRole(['ROLE_TUTOR']), 'TUTOR');
      expect(resolveEffectiveRole(['ROLE_ADMINISTRADOR']), 'ADMINISTRADOR');
    });

    test('normaliza mayúsculas y minúsculas', () {
      expect(resolveEffectiveRole(['tutor']), 'TUTOR');
      expect(resolveEffectiveRole(['Administrador']), 'ADMINISTRADOR');
    });

    test('prioriza ADMINISTRADOR > ADMINISTRATIVO > TUTOR', () {
      expect(
        resolveEffectiveRole(['TUTOR', 'ADMINISTRADOR', 'ADMINISTRATIVO']),
        'ADMINISTRADOR',
      );
      expect(
        resolveEffectiveRole(['TUTOR', 'ADMINISTRATIVO']),
        'ADMINISTRATIVO',
      );
      expect(resolveEffectiveRole(['TUTOR']), 'TUTOR');
    });

    test('devuelve null si no hay roles', () {
      expect(resolveEffectiveRole([]), isNull);
    });

    test('devuelve null si el rol es desconocido', () {
      expect(resolveEffectiveRole(['SECRETARIO']), isNull);
    });

    test('ignora espacios y duplicados', () {
      expect(
        resolveEffectiveRole(['  ROLE_TUTOR  ', 'TUTOR']),
        'TUTOR',
      );
    });
  });
}
