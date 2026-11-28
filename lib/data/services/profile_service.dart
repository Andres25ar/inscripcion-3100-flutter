import '../../core/api/api_client.dart';
import '../../core/api/api_config.dart';
import '../models/profile/complete_profile_request_model.dart';
import '../models/profile/role_request_model.dart';

class ProfileService {
  /// Completa el perfil del tutor (ocupación y nivel educativo).
  Future<void> completeTutorProfile({
    required CompleteProfileRequestModel request,
    required String token,
  }) async {
    final apiClient = ApiClient(baseUrl: ApiConfig.host, token: token);
    await apiClient.put('/profile/tutor', request.toJson());
  }

  /// Solicita el cambio de rol del usuario.
  Future<void> requestRoleChange({
    required RoleRequestModel request,
    required String token,
  }) async {
    final apiClient = ApiClient(baseUrl: ApiConfig.host, token: token);
    await apiClient.post('/role-request', request.toJson());
  }
}
