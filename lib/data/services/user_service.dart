import 'dart:io';

import 'package:inscripcion_eet31k00/data/models/user/change_role_request_model.dart';

import '../../core/api/api_client.dart';
import '../models/user/user_profile_model.dart';


class UserService {
  final ApiClient apiClient;

  UserService(this.apiClient);

  Future<UserProfileModel> getMyProfile() async {
    final response = await apiClient.get('/users/me');

    if (response['success'] == false) {
      throw Exception(response['message']);
    }

    return UserProfileModel.fromJson(response['data']);
  }

  /*  DESCOMENTAR CUANDO SE IMPLEMENTE EN SPRING
  Future<void> updateProfileData(UserProfileModel profile) async {
    final response = await apiClient.put('/users/me', profile.toJson());  //aqui hay algo raro

    if (response['success'] == false) {
      throw Exception(response['message']);
    }
  }

   */

/// Subir imagen de perfil
/*Future<void> uploadProfileImage(int userId, File image) async {
    final response = await apiClient.uploadFile(
      '/users/$userId/image',
      image,
    );

    if (response['success'] == false) {
      throw Exception(response['message']);
    }
  }*/
}

