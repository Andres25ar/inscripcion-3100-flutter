import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Cantidad de días que la caché de registro permanece vigente.
const int registrationCacheMaxDays = 7;

/// Indica si la caché de registro sigue vigente: [registeredAt] no es futura y
/// no transcurrieron [registrationCacheMaxDays] días.
bool isRegistrationCacheValid(DateTime registeredAt, {DateTime? now}) {
  final current = now ?? DateTime.now();
  return !current.isBefore(registeredAt) &&
      current.difference(registeredAt) <
          const Duration(days: registrationCacheMaxDays);
}

/// Datos temporales del registro que permiten completar la verificación.
class RegistrationCache {
  final String userId;
  final String email;
  final DateTime registeredAt;

  const RegistrationCache({
    required this.userId,
    required this.email,
    required this.registeredAt,
  });
}

/// Caché segura de `user_id` y email del registro (vigencia de 7 días).
class RegistrationCacheService {
  static const _keyUserId = 'registration_user_id';
  static const _keyEmail = 'registration_email';
  static const _keyRegisteredAt = 'registration_registered_at';

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<void> save({required String userId, required String email}) async {
    await _storage.write(key: _keyUserId, value: userId);
    await _storage.write(key: _keyEmail, value: email);
    await _storage.write(
      key: _keyRegisteredAt,
      value: DateTime.now().toIso8601String(),
    );
  }

  Future<RegistrationCache?> load() async {
    final userId = await _storage.read(key: _keyUserId);
    final email = await _storage.read(key: _keyEmail);
    final registeredAtRaw = await _storage.read(key: _keyRegisteredAt);

    if (userId == null || email == null || registeredAtRaw == null) {
      return null;
    }

    final registeredAt = DateTime.tryParse(registeredAtRaw);
    if (registeredAt == null) {
      return null;
    }

    return RegistrationCache(
      userId: userId,
      email: email,
      registeredAt: registeredAt,
    );
  }

  Future<void> clear() async {
    await _storage.delete(key: _keyUserId);
    await _storage.delete(key: _keyEmail);
    await _storage.delete(key: _keyRegisteredAt);
  }
}
