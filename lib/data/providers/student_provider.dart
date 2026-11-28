import 'package:flutter/material.dart';

import '../../core/api/api_exception.dart';
import '../models/student/student_request_model.dart';
import '../models/student/student_response_model.dart';
import '../models/student/update_student_request_model.dart';
import '../services/student_service.dart';
import 'auth_provider.dart';

class StudentProvider extends ChangeNotifier {
  final StudentService _studentService;

  StudentProvider({StudentService? studentService})
      : _studentService = studentService ?? StudentService();

  List<StudentResponseModel> _myStudents = [];
  bool isLoading = false;
  String? errorMessage;
  Map<String, List<String>> fieldErrors = const {};

  List<StudentResponseModel> get myStudents => _myStudents;

  void clearError() {
    errorMessage = null;
    fieldErrors = const {};
    notifyListeners();
  }

  Future<void> fetchMyStudents(AuthProvider auth) async {
    final token = auth.token;
    if (token == null) return;

    isLoading = true;
    errorMessage = null;
    fieldErrors = const {};
    notifyListeners();

    try {
      _myStudents = await _studentService.getMyStudents(token);
    } on ApiException catch (e) {
      errorMessage = e.message;
      fieldErrors = e.errors;
    } catch (e) {
      errorMessage = e.toString();
      fieldErrors = const {};
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<StudentResponseModel> registerStudent({
    required String token,
    required String dni,
    required String cuil,
    required String firstName,
    required String lastName,
    required DateTime birthdate,
    required String gender,
    required String birthplace,
    required String address,
    String? email,
    String? phone,
  }) async {
    isLoading = true;
    errorMessage = null;
    fieldErrors = const {};
    notifyListeners();

    try {
      final requestModel = StudentRequestModel(
        studentDni: dni,
        studentCuil: cuil,
        firstName: firstName,
        lastName: lastName,
        birthdate: birthdate,
        gender: gender,
        birthplace: birthplace,
        address: address,
        studentEmail: email,
        studentPhone: phone,
      );

      final newStudent = await _studentService.registerStudent(
        token: token,
        request: requestModel,
      );

      _myStudents.add(newStudent);
      return newStudent;
    } on ApiException catch (e) {
      errorMessage = e.message;
      fieldErrors = e.errors;
      rethrow;
    } catch (e) {
      errorMessage = e.toString();
      fieldErrors = const {};
      rethrow;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<StudentResponseModel> updateStudent({
    required String token,
    required String studentId,
    required String firstName,
    required String lastName,
    required DateTime birthdate,
    required String gender,
    String? birthplace,
    String? address,
    String? email,
    String? phone,
  }) async {
    isLoading = true;
    errorMessage = null;
    fieldErrors = const {};
    notifyListeners();

    try {
      final requestModel = UpdateStudentRequestModel(
        firstName: firstName,
        lastName: lastName,
        birthdate: birthdate,
        gender: gender,
        birthplace: birthplace,
        address: address,
        studentEmail: email,
        studentPhone: phone,
      );

      final updated = await _studentService.updateStudent(
        token: token,
        studentId: studentId,
        request: requestModel,
      );

      final index = _myStudents.indexWhere((s) => s.studentId == studentId);
      if (index != -1) {
        _myStudents[index] = updated;
      }

      return updated;
    } on ApiException catch (e) {
      errorMessage = e.message;
      fieldErrors = e.errors;
      rethrow;
    } catch (e) {
      errorMessage = e.toString();
      fieldErrors = const {};
      rethrow;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
