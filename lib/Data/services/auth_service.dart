

import '../../core/api/api_client.dart';
import '../../core/api/api_config.dart';
import '../models/auth/auth_response_model.dart';

class AuthService {

  final ApiClient _apiClient = ApiClient(
    baseUrl: ApiConfig.host,
  );

  Future<AuthResponseModel> login({
    required String email,
    required String password,
  }) async {

    final response = await _apiClient.post(
      '/auth/login/',
      {
        'email': email,
        'password': password,
      },
    );

    if (response['success'] == false) {

      throw Exception(
        response['message'],
      );
    }

    return AuthResponseModel.fromJson(
      response['data'],
    );
  }

  Future<void> register({
    required String name,
    required String lastname,
    required String email,
    required String phone,
    required String password,
  }) async {

    final response = await _apiClient.post(
      '/auth/register/',
      {
        'name': name,
        'lastname': lastname,
        'email': email,
        'phone': phone,
        'password': password,
      },
    );

    if (response['success'] == false) {

      throw Exception(
        response['message'],
      );
    }
  }
}