import 'package:flutter/material.dart';
import '../models/course/course_request_model.dart';
import '../services/course_admin_service.dart';

class CourseAdminProvider extends ChangeNotifier {
  final CourseAdminService _service = CourseAdminService();

  bool isLoading = false;
  String? errorMessage;

  Future<bool> createCourse(String token, CourseRequestModel request) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      await _service.createCourse(token, request);
      return true;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> cloneYear(String token, int year) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      await _service.cloneYear(token, year);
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