import 'package:flutter/material.dart';
import '../models/inscription/inscription_response_model.dart';
import '../services/registration_admin_service.dart';
import 'auth_provider.dart';

class RegistrationAdminProvider extends ChangeNotifier {
  final RegistrationAdminService _service = RegistrationAdminService();

  List<InscriptionResponseModel> _pendingRequests = [];
  bool isLoading = false;
  String? errorMessage;

  List<InscriptionResponseModel> get pendingRequests => _pendingRequests;

  Future<void> fetchPendingRegistrations(AuthProvider auth) async {
    if (auth.token == null) return;

    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      _pendingRequests = await _service.getPendingRegistrations(auth.token!);
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> approveRegistration(AuthProvider auth, String registrationId) async {
    if (auth.token == null) return false;

    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      await _service.approveRegistration(auth.token!, registrationId);

      // Magia de UX: Si fue exitoso, removemos la solicitud de la lista local
      // Esto hace que desaparezca de la pantalla automáticamente sin recargar todo.
      _pendingRequests.removeWhere((reg) => reg.registrationId == registrationId);

      return true;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> rejectRegistration(AuthProvider auth, String registrationId) async {
    if (auth.token == null) return false;

    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      await _service.rejectRegistration(auth.token!, registrationId);

      _pendingRequests.removeWhere((reg) => reg.registrationId == registrationId);

      return true;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> proposeReassignment(AuthProvider auth, String registrationId, String newCourseId) async {
    if (auth.token == null) return false;

    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      await _service.proposeReassignment(auth.token!, registrationId, newCourseId);

      _pendingRequests.removeWhere((reg) => reg.registrationId == registrationId);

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