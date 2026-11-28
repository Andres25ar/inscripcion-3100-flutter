import 'dart:convert';

import 'package:flutter/material.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_config.dart';
import '../../core/api/api_exception.dart';
import '../../core/services/registration_cache_service.dart';
import '../../core/services/session_storage_service.dart';
import '../models/auth/auth_response_model.dart';
import '../models/auth/forgot_password_request_model.dart';
import '../models/auth/login_request_model.dart';
import '../models/auth/register_request_model.dart';
import '../models/auth/resend_code_request_model.dart';
import '../models/auth/reset_password_request_model.dart';
import '../models/auth/role_resolver.dart';
import '../models/auth/verify_email_request_model.dart';
import '../models/profile/complete_profile_request_model.dart';
import '../models/profile/role_request_model.dart';
import '../services/auth_service.dart';
import '../services/profile_service.dart';

class AuthProvider extends ChangeNotifier {
  final ApiClient _apiClient = ApiClient(baseUrl: ApiConfig.host);
  late final AuthService _authService = AuthService(_apiClient);
  late final ProfileService _profileService = ProfileService();
  final SessionStorageService _sessionStorage = SessionStorageService();
  final RegistrationCacheService _registrationCache = RegistrationCacheService();

  bool isLoading = false;
  String? errorMessage;
  Map<String, List<String>> fieldErrors = const {};

  AuthResponseModel? currentUser;

  String? get token => currentUser?.token;

  bool get isLogged => currentUser != null;

  String? get role => currentUser?.user.effectiveRole;

  Future<bool> login({required String email, required String password}) {
    return _run(() async {
      final auth = await _authService.login(
        LoginRequestModel(email: email, password: password),
      );
      currentUser = auth;
      _apiClient.token = auth.token;
      await _sessionStorage.save(
        token: auth.token,
        userJson: jsonEncode(auth.user.toJson()),
      );
    });
  }

  Future<bool> register(RegisterRequestModel request) {
    return _run(() async {
      final userId = await _authService.register(request);
      await _registrationCache.save(userId: userId, email: request.email);
    });
  }

  Future<bool> verifyEmail({required String userId, required String code}) {
    return _run(() async {
      await _authService.verifyEmail(
        VerifyEmailRequestModel(userId: userId, code: code),
      );
    });
  }

  Future<bool> resendCode({required String email}) {
    return _run(() async {
      await _authService.resendCode(ResendCodeRequestModel(email: email));
    });
  }

  Future<bool> forgotPassword({required String email}) {
    return _run(() async {
      await _authService.forgotPassword(ForgotPasswordRequestModel(email: email));
    });
  }

  Future<bool> resetPassword({
    required String email,
    required String code,
    required String password,
    required String passwordConfirmation,
  }) {
    return _run(() async {
      await _authService.resetPassword(
        ResetPasswordRequestModel(
          email: email,
          code: code,
          password: password,
          passwordConfirmation: passwordConfirmation,
        ),
      );
    });
  }

  Future<bool> completeTutorProfile({
    required String occupation,
    required String educationLevel,
  }) {
    final currentToken = token;
    if (currentToken == null || currentToken.isEmpty) {
      return Future.value(false);
    }
    return _run(() async {
      await _profileService.completeTutorProfile(
        request: CompleteProfileRequestModel(
          occupation: occupation,
          educationLevel: educationLevel,
        ),
        token: currentToken,
      );
    });
  }

  Future<bool> requestRoleChange({required String reason}) {
    final currentToken = token;
    if (currentToken == null || currentToken.isEmpty) {
      return Future.value(false);
    }
    return _run(() async {
      await _profileService.requestRoleChange(
        request: RoleRequestModel(
          requestedRole: roleAdministrativo,
          reason: reason,
        ),
        token: currentToken,
      );
    });
  }

  Future<bool> restoreSession() async {
    final storedToken = await _sessionStorage.readToken();
    if (storedToken == null || storedToken.isEmpty) return false;

    _apiClient.token = storedToken;

    try {
      final user = await _authService.me();
      currentUser = AuthResponseModel(token: storedToken, user: user);
      await _sessionStorage.save(
        token: storedToken,
        userJson: jsonEncode(user.toJson()),
      );
      notifyListeners();
      return true;
    } catch (_) {
      await clearSession();
      return false;
    }
  }

  Future<void> logout() async {
    if (_apiClient.token != null) {
      try {
        await _authService.logout();
      } catch (_) {
        // Se ignora el error: la sesión local se limpia siempre.
      }
    }
    await clearSession();
  }

  Future<void> clearSession() async {
    currentUser = null;
    _apiClient.token = null;
    await _sessionStorage.clear();
    notifyListeners();
  }

  Future<bool> _run(Future<void> Function() action) async {
    isLoading = true;
    errorMessage = null;
    fieldErrors = const {};
    notifyListeners();

    try {
      await action();
      return true;
    } on ApiException catch (e) {
      if (e.isUnauthorized) {
        await clearSession();
      }
      _setError(e);
      return false;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void _setError(ApiException e) {
    errorMessage = e.message;
    fieldErrors = e.errors;
  }
}
