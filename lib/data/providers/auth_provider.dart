import 'package:flutter/material.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_config.dart';
import '../models/auth/auth_response_model.dart';
import '../models/auth/login_request_model.dart';
import '../models/auth/register_request_model.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService(ApiClient(baseUrl: ApiConfig.host));

  bool isLoading = false;
  String? errorMessage;

  AuthResponseModel? currentUser;

  String? get token => currentUser?.token;

  bool get isLogged => currentUser != null;

  String? get role {
    if (currentUser == null || currentUser!.roles.isEmpty) return null;
    return currentUser!.roles.first;
  }

  Future<bool> login({required String email, required String password}) async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      final request = LoginRequestModel(emailOrCuil: email, password: password);

      currentUser = await _authService.login(request);

      return true;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> register(RegisterRequestModel request) async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      await _authService.register(request);
      return true;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void logout() {
    currentUser = null;
    notifyListeners();
  }
}