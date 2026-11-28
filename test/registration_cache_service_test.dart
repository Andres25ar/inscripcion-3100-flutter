import 'package:flutter_test/flutter_test.dart';
import 'package:inscripcion_eet31k00/core/services/registration_cache_service.dart';

void main() {
  group('isRegistrationCacheValid', () {
    test('devuelve true si pasaron menos de 7 días', () {
      final registeredAt = DateTime(2026, 11, 1, 12);
      final now = DateTime(2026, 11, 7, 11, 59); // 6 días

      expect(isRegistrationCacheValid(registeredAt, now: now), isTrue);
    });

    test('devuelve false al cumplirse 7 días', () {
      final registeredAt = DateTime(2026, 11, 1, 12);
      final now = DateTime(2026, 11, 8, 12); // 7 días exactos

      expect(isRegistrationCacheValid(registeredAt, now: now), isFalse);
    });

    test('devuelve false si pasaron más de 7 días', () {
      final registeredAt = DateTime(2026, 11, 1, 12);
      final now = DateTime(2026, 11, 10, 12); // 9 días

      expect(isRegistrationCacheValid(registeredAt, now: now), isFalse);
    });

    test('devuelve false si la fecha registrada es futura', () {
      final registeredAt = DateTime(2026, 11, 10, 12);
      final now = DateTime(2026, 11, 1, 12);

      expect(isRegistrationCacheValid(registeredAt, now: now), isFalse);
    });
  });
}
