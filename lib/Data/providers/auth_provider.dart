import 'dart:io';

import 'package:flutter/material.dart';

import '../models/auth/role_model.dart';
import '../models/auth/user_model.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';



class AuthProvider extends ChangeNotifier {

  final AuthService _authService =
  AuthService();

  final UserService _userService =
  UserService();

  bool isLoading = false;

  UserModel? user;

  String? token;

  bool get isLogged => user != null;

  RoleModel? get role {

    if (user == null) {
      return null;
    }

    if (user!.roles.isEmpty) {
      return null;
    }

    return user!.roles.first;
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {

    try {

      isLoading = true;
      notifyListeners();

      final response =
      await _authService.login(
        email: email,
        password: password,
      );

      user = response.user;

      token = response.token;

    } finally {

      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> register({
    required String name,
    required String lastname,
    required String email,
    required String phone,
    required String password,
  }) async {

    try {

      isLoading = true;
      notifyListeners();

      await _authService.register(
        name: name,
        lastname: lastname,
        email: email,
        phone: phone,
        password: password,
      );

    } finally {

      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateUser({
    required String name,
    required String lastname,
    required String phone,
    File? image,
  }) async {

    try {

      isLoading = true;
      notifyListeners();

      final response =
      await _userService.updateUser(
        userId: user!.id,
        token: token!,
        name: name,
        lastname: lastname,
        phone: phone,
        image: image,
      );

      user = UserModel.fromJson(
        response['data'],
      );

    } finally {

      isLoading = false;
      notifyListeners();
    }
  }

  void logout() {

    user = null;

    token = null;

    notifyListeners();
  }
}