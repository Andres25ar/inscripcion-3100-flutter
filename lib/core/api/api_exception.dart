/// Excepción tipada para errores de la API.
///
/// Expone el mensaje general ([message]) y los errores por campo ([errors]),
/// de acuerdo con el contrato `{ data, message, errors }` del backend Laravel.
class ApiException implements Exception {
  final String message;
  final Map<String, List<String>> errors;
  final int? statusCode;

  ApiException({
    required this.message,
    this.errors = const {},
    this.statusCode,
  });

  /// Indica si la respuesta fue un 401 (no autenticado / sesión expirada).
  bool get isUnauthorized => statusCode == 401;

  /// Normaliza el campo `errors` del backend a un mapa `campo → lista de mensajes`.
  ///
  /// El backend puede devolver los errores como lista o como string suelto; acá
  /// se unifican ambos casos.
  static Map<String, List<String>> parseErrors(dynamic raw) {
    final result = <String, List<String>>{};
    if (raw is! Map) return result;

    raw.forEach((key, value) {
      final field = key.toString();
      if (value is List) {
        result[field] = value.map((e) => e.toString()).toList();
      } else if (value != null) {
        result[field] = [value.toString()];
      }
    });

    return result;
  }

  @override
  String toString() => message;
}

/// Excepción para respuestas 401 (no autenticado / sesión expirada).
class UnauthorizedException extends ApiException {
  UnauthorizedException({
    required super.message,
    super.errors = const {},
  }) : super(statusCode: 401);
}
