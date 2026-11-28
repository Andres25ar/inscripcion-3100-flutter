import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_exception.dart';

class ApiClient {

  final String baseUrl;

  String? token;

  ApiClient({
    required this.baseUrl,
    this.token,
  });


  Map<String, String> get _headers {
    final headers = {
      'Content-Type': 'application/json',
    };


    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }

    return headers;
  }

  /// 1. MÉTODO GET (Para pedir datos al backend)
  /// Se usa para: Ver perfil, listar alumnos, ver cursos, etc.

  Future<Map<String, dynamic>> get(String endpoint) async {
    final uri = Uri.parse('$baseUrl$endpoint');

    // El camión viaja solo con los headers (sin cuerpo/body porque es un GET)
    final response = await http.get(uri, headers: _headers);

    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> post(
      String endpoint,
      Map<String, dynamic> body,
      ) async {

    final uri = Uri.parse(
      '$baseUrl$endpoint',
    );

    final response = await http.post(
      uri,
      headers: _headers,
      body: jsonEncode(body),
    );

    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> put(
      String endpoint,
      Map<String, dynamic> body,
      ) async {

    final uri = Uri.parse(
      '$baseUrl$endpoint',
    );

    final response = await http.put(
      uri,
      headers: _headers,
      body: jsonEncode(body),
    );

    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> multipartPut({
    required String endpoint,
    required Map<String, String> fields,
    Map<String, String>? files,
    String? imagePath,
  }) async {
    final uri = Uri.parse('$baseUrl$endpoint');

    // Usar POST con _method=PUT para que PHP/Laravel procese archivos multipart en updates
    final request = http.MultipartRequest('POST', uri);

    if (token != null) {
      request.headers.addAll({
        'Authorization': 'Bearer $token',
        'X-HTTP-Method-Override': 'PUT',
      });
    } else {
      request.headers['X-HTTP-Method-Override'] = 'PUT';
    }

    final fieldsWithMethod = Map<String, String>.from(fields);
    fieldsWithMethod['_method'] = 'PUT';
    request.fields.addAll(fieldsWithMethod);

    if (files != null) {
      for (final entry in files.entries) {
        request.files.add(
          await http.MultipartFile.fromPath(entry.key, entry.value),
        );
      }
    }

    if (imagePath != null) {
      request.files.add(
        await http.MultipartFile.fromPath(
          'image',
          imagePath,
        ),
      );
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> multipartPost({
    required String endpoint,
    required Map<String, String> fields,
    Map<String, String>? files,
  }) async {
    final uri = Uri.parse('$baseUrl$endpoint');

    final request = http.MultipartRequest('POST', uri);

    if (token != null) {
      request.headers.addAll({
        'Authorization': 'Bearer $token',
      });
    }

    request.fields.addAll(fields);

    if (files != null) {
      for (final entry in files.entries) {
        request.files.add(
          await http.MultipartFile.fromPath(entry.key, entry.value),
        );
      }
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    return _handleResponse(response);
  }

  Map<String, dynamic> _handleResponse(
      http.Response response,
      ) {

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {

      // Tolerar respuestas vacías (204 No Content).
      if (response.body.isEmpty) {
        return {};
      }

      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      return {};
    }

    // Error: interpretar el contrato { data, message, errors }.
    Map<String, dynamic> body = const {};
    if (response.body.isNotEmpty) {
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          body = decoded;
        }
      } on FormatException {
        // Cuerpo de error no JSON; se usa el mensaje genérico.
      }
    }

    final message = (body['message'] as String?) ?? 'Error desconocido';
    final errors = ApiException.parseErrors(body['errors']);

    if (response.statusCode == 401) {
      throw UnauthorizedException(message: message, errors: errors);
    }

    throw ApiException(
      message: message,
      errors: errors,
      statusCode: response.statusCode,
    );
  }
}
