import 'dart:convert';

import 'package:http/http.dart' as http;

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
      headers['Authorization'] = token!;
    }

    return headers;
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
    String? imagePath,
  }) async {

    final uri = Uri.parse(
      '$baseUrl$endpoint',
    );



    final request =
    http.MultipartRequest(
      'PUT',
      uri,
    );


    request.headers.addAll({
      'Authorization': token ?? '',
    });

    request.fields.addAll(fields);

    if (imagePath != null) {

      request.files.add(
        await http.MultipartFile.fromPath(
          'image',
          imagePath,
        ),
      );
    }

    final streamedResponse =
    await request.send();

    final response =
    await http.Response.fromStream(
      streamedResponse,
    );

    return _handleResponse(response);
  }

  Map<String, dynamic> _handleResponse(
      http.Response response,
      ) {


    print('STATUS: ${response.statusCode}');
    print('BODY: ${response.body}');


    final data = jsonDecode(response.body);

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {

      return {
        'success': true,
        'data': data,
      };
    }

    return {
      'success': false,
      'message':
      data['message'] ??
          'Error desconocido',
    };
  }
}