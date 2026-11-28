import 'package:inscripcion_eet31k00/core/api/api_client.dart';
import 'package:inscripcion_eet31k00/core/api/api_config.dart';
import 'package:inscripcion_eet31k00/data/models/admin/staff_response_model.dart';
import 'package:inscripcion_eet31k00/data/models/user/change_role_request_model.dart';
import 'package:inscripcion_eet31k00/data/models/user/user_profile_model.dart';

class UserAdminService {
  Future<List<StaffResponseModel>> getStaff (String token) async {
    final apiClient = ApiClient(baseUrl: ApiConfig.host, token: token);
    final response = await apiClient.get('/users/staff');

    if(response['success'] == false){
      throw Exception(response['message']);
    }
    final List<dynamic> data = response['data'];

    return data.map((json) => StaffResponseModel.fromJson(json)).toList();
  }

  Future<String> changeRole(ChangeRoleRequestModel request, String token) async {
    final apiClient = ApiClient(baseUrl: ApiConfig.host, token: token);
    final int userId = request.userId;

    final response = await apiClient.put('/users/$userId/role', request.toJson());

    if(response['success'] == false){
      throw Exception(response['message']);
    }

    return response['data'] != null ? response['data']['message'] ?? 'Rol actualizado' : 'Rol actualizado';
  }

  Future<List<UserProfileModel>> getAllUsers (String token) async {
    final apiClient = ApiClient(baseUrl: ApiConfig.host, token: token);
    final response = await apiClient.get('/users/get_all_users');

    if(response['success'] == false){
      throw Exception(response['message']);
    }
    final List<dynamic> data = response['data'];

    return data.map((json) => UserProfileModel.fromJson(json)).toList();
  }
}