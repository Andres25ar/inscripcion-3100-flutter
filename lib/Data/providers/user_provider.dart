import 'dart:io';

import 'package:flutter/material.dart';


import '../models/auth/user_model.dart';
import '../services/user_service.dart';
import 'auth_provider.dart';

class UserProvider extends ChangeNotifier {

  final UserService _userService =
  UserService();

  bool isLoading = false;

  Future<void> updateUser({
    required AuthProvider authProvider,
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
        userId: authProvider.user!.id,
        token: authProvider.token!,
        name: name,
        lastname: lastname,
        phone: phone,
        image: image,
      );

      final updatedUser =
      UserModel.fromJson(
        response['data']['user'],
      );

      authProvider.user =
          updatedUser;

      authProvider.notifyListeners();

    } finally {

      isLoading = false;

      notifyListeners();
    }
  }
}