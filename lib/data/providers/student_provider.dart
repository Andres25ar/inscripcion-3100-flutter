import 'package:flutter/material.dart';
import '../models/student/student_response_model.dart';
import '../models/student/student_request_model.dart';
import '../services/student_service.dart';
import 'auth_provider.dart';

class StudentProvider extends ChangeNotifier {
  final StudentService _studentService = StudentService();

  List<StudentResponseModel> _myStudents = [];
  bool isLoading = false;
  String? errorMessage;

  List<StudentResponseModel> get myStudents => _myStudents;

  Future<void> fetchMyStudents(AuthProvider auth) async {
    if (auth.token == null) return;

    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      _myStudents = await _studentService.getMyStudents(auth.token!);
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> registerStudent({
    required String token,
    required int dni,
    required String cuil,
    required String firstName,
    required String lastName,
    required DateTime birthdate,
    required String birthplace,
    required String address,
    String? email,
    String? phone,
  }) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final requestModel = StudentRequestModel(
        studentDni: dni,
        studentCuil: cuil,
        firstName: firstName,
        lastName: lastName,
        birthdate: birthdate,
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
    } catch (e) {
      throw Exception(e.toString());
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateStudent({
    required String token,
    required int studentId,
    required int dni,
    required String cuil,
    required String firstName,
    required String lastName,
    required DateTime birthdate,
    required String birthplace,
    required String address,
    String? email,
    String? phone,
  }) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final requestModel = StudentRequestModel(
        studentDni: dni,
        studentCuil: cuil,
        firstName: firstName,
        lastName: lastName,
        birthdate: birthdate,
        birthplace: birthplace,
        address: address,
        studentEmail: email,
        studentPhone: phone,
      );

      await _studentService.updateStudent(
        token: token,
        studentId: studentId, // Lo pasamos directo al service
        request: requestModel,
      );

    } catch (e) {
      throw Exception(e.toString());
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}