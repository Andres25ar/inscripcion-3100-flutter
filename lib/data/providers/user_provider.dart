import 'dart:io';
import 'package:flutter/material.dart';
import '../../core/api/api_client.dart';
import '../../core/api/api_config.dart';
import '../models/user/user_profile_model.dart';
import 'auth_provider.dart';

import '../services/user_service.dart';


class UserProvider extends ChangeNotifier {
  final ApiClient apiClient = ApiClient(baseUrl: ApiConfig.host);
  late final UserService _service = UserService(apiClient);

  bool isLoading = false;

  /*
  Future<bool> updateUser({

    required AuthProvider authProvider,
    required UserProfileModel profile, //
    File? image,
  }) async {
    try {
      isLoading = true;
      notifyListeners();

      await _service.updateProfileData(profile);

      Si hay foto
      if (image != null) {
        await _service.uploadProfileImage(
          userId: authProvider.user!.userId,
          image: image,
        );
      }

      await authProvider.reloadUserProfile();

      return true;
    } catch (e) {
      throw Exception(e.toString());
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }*/
}
