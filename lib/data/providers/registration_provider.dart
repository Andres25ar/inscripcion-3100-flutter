import 'package:flutter/material.dart';
import '../models/inscription/inscription_response_model.dart';
import '../services/registration_service.dart';
import '../models/inscription/inscription_request_model.dart';

class RegistrationProvider extends ChangeNotifier {
  final RegistrationService _service = RegistrationService();
  bool isLoading = false;
  List<InscriptionResponseModel> myInscriptions = [];
  String? errorMessage;

  Future<void> fetchMyRegistrations(String token) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      myInscriptions = await _service.getMyRegistrations(token);
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> submitRegistration({
    required String token,
    required int courseId,
    required int studentId,
    required String institution,
    required bool photoAuth,
    required bool healthProblem,
    required String healthDetails,
    required bool inclusionStudent,
    required String inclusionDetails,
    required String inclusionCertificate,
    required bool legalProceedings,
    required String legalDetails,
    required String legalCertificate,
    required bool contactImpediment,
    required String contactDetails,
  }) async {
    try {
      isLoading = true;
      notifyListeners();

      final requestModel = InscriptionRequestModel(
        idCourse: courseId,
        studentId: studentId,
        institutionOfOrigin: institution,
        photoAuthorization: photoAuth,
        healthProblem: healthProblem,
        healthDetails: healthProblem ? healthDetails : "",
        inclusionStudent: inclusionStudent,
        inclusionDetails: inclusionStudent ? inclusionDetails : "",
        inclusionCertificate: inclusionCertificate,
        legalProceedings: legalProceedings,
        legalDetails: legalProceedings ? legalDetails : "",
        legalCertificate: legalCertificate,
        contactImpediment: contactImpediment,
        contactImpedimentDetails: contactImpediment ? contactDetails : "",
      );

      /*await _service.createRegistration(
        token: token,
        request: requestModel,
      );*/
      await _service.createRegistration(token, requestModel);
    } catch (e) {
      throw Exception(e.toString());
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

}