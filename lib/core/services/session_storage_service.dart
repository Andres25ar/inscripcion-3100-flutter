import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Persistencia cifrada de la sesión (token + datos del usuario).
///
/// Usa `flutter_secure_storage` (Keychain/Keystore) para conservar la sesión al
/// cerrar la app y no exponer el token en texto plano.
class SessionStorageService {
  static const _keyToken = 'auth_token';
  static const _keyUser = 'auth_user';

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<void> save({
    required String token,
    required String userJson,
  }) async {
    await _storage.write(key: _keyToken, value: token);
    await _storage.write(key: _keyUser, value: userJson);
  }

  Future<String?> readToken() => _storage.read(key: _keyToken);

  Future<String?> readUser() => _storage.read(key: _keyUser);

  Future<void> clear() async {
    await _storage.delete(key: _keyToken);
    await _storage.delete(key: _keyUser);
  }
}
