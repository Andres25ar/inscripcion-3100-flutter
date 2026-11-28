import '../../core/api/api_client.dart';
import '../models/auth/auth_response_model.dart';
import '../models/auth/forgot_password_request_model.dart';
import '../models/auth/login_request_model.dart';
import '../models/auth/register_request_model.dart';
import '../models/auth/resend_code_request_model.dart';
import '../models/auth/reset_password_request_model.dart';
import '../models/auth/user_model.dart';
import '../models/auth/verify_email_request_model.dart';

class AuthService {
  final ApiClient apiClient;

  AuthService(this.apiClient);

  Future<AuthResponseModel> login(LoginRequestModel request) async {
    final body = await apiClient.post('/auth/login', request.toJson());
    return AuthResponseModel.fromJson(body);
  }

  /// Devuelve el `user_id` generado por el registro (para la verificación).
  Future<String> register(RegisterRequestModel request) async {
    final body = await apiClient.post('/auth/register', request.toJson());
    final data = body['data'];
    if (data is String) return data;
    if (data is Map<String, dynamic>) {
      return (data['user_id'] ?? data['id'])?.toString() ?? '';
    }
    return '';
  }

  Future<void> verifyEmail(VerifyEmailRequestModel request) async {
    await apiClient.post('/auth/verify-email', request.toJson());
  }

  Future<void> resendCode(ResendCodeRequestModel request) async {
    await apiClient.post('/auth/resend-code', request.toJson());
  }

  Future<void> forgotPassword(ForgotPasswordRequestModel request) async {
    await apiClient.post('/auth/forgot-password', request.toJson());
  }

  Future<void> resetPassword(ResetPasswordRequestModel request) async {
    await apiClient.post('/auth/reset-password', request.toJson());
  }

  Future<UserModel> me() async {
    final body = await apiClient.get('/auth/me');
    final data = (body['data'] as Map<String, dynamic>?) ?? const {};
    final userJson = (data['user'] as Map<String, dynamic>?) ?? data;
    return UserModel.fromJson(userJson);
  }

  Future<void> logout() async {
    await apiClient.post('/auth/logout', const {});
  }
}
