import '../../core/api/api_client.dart';
import '../models/auth/auth_response_model.dart';
import '../models/auth/login_request_model.dart';
import '../models/auth/register_request_model.dart';

class AuthService {
  final ApiClient apiClient;

  AuthService(this.apiClient);

  Future<AuthResponseModel> login(LoginRequestModel request) async {
    final response = await apiClient.post(
      '/auth/login',
      request.toJson(),
    );

    if (response['success'] == false) {
      throw Exception(response['message']);
    }

    return AuthResponseModel.fromJson(response['data']);
  }

  Future<void> register(RegisterRequestModel request) async {
    final response = await apiClient.post(
      '/auth/register',
      request.toJson(),
    );

    if (response['success'] == false) {
      throw Exception(response['message']);
    }
  }
}