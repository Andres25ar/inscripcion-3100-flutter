import 'package:flutter/material.dart';
import '../models/admin/staff_response_model.dart';
import '../models/user/change_role_request_model.dart';
import '../models/user/user_profile_model.dart';
import '../services/user_admin_service.dart';

class UserAdminProvider extends ChangeNotifier {
  final UserAdminService _service = UserAdminService();

  List<StaffResponseModel> staffList = [];
  List<UserProfileModel> allUsers = [];
  bool isLoading = false;
  String? errorMessage;

  Future<void> fetchStaff(String token) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      staffList = await _service.getStaff(token);
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchAllUsers(String token) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      allUsers = await _service.getAllUsers(token);
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> changeRole(ChangeRoleRequestModel request, String token) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      await _service.changeRole(request, token);
      await fetchAllUsers(token);
      return true;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
