import 'package:flutter/material.dart';
import '../models/course/course_response_model.dart';
import '../services/course_service.dart';
import 'auth_provider.dart';

class CourseProvider extends ChangeNotifier {
  final CourseService _courseService = CourseService();

  List<CourseResponseModel> _availableCourses = [];
  bool isLoading = false;
  String? errorMessage;

  List<CourseResponseModel> get availableCourses => _availableCourses;

  Future<void> fetchAvailableCourses(AuthProvider auth, int year) async {
    if (auth.token == null) return;

    isLoading = true;
    errorMessage = null;
    if (_availableCourses.isEmpty) notifyListeners();

    try {
      _availableCourses = await _courseService.getAvailableCourses(
        token: auth.token!,
        year: year,
      );
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}