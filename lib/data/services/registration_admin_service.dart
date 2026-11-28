import 'package:inscripcion_eet31k00/data/models/inscription/inscription_response_model.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_config.dart';
import '../models/inscription/inscription_response_model.dart';

class RegistrationAdminService {
  Future<List<InscriptionResponseModel>> getPendingRegistrations(String token) async {
    final apiClient = ApiClient(baseUrl: ApiConfig.host, token: token);
    final response = await apiClient.get('/registrations/pending');

    if (response['success'] == false) {
      throw Exception(response['message']);
    }

    final List<dynamic> dataList = response['data'] ?? [];
    return dataList.map((json) => InscriptionResponseModel.fromJson(json)).toList();
  }

  Future<void> approveRegistration(String token, String registrationId) async {
    final apiClient = ApiClient(baseUrl: ApiConfig.host, token: token);
    final response = await apiClient.put('/registrations/$registrationId/approve', {});

    if (response['success'] == false) {
      throw Exception(response['message']);
    }
  }

  Future<void> rejectRegistration(String token, String registrationId) async {
    final apiClient = ApiClient(baseUrl: ApiConfig.host, token: token);

    final response = await apiClient.put('/registrations/$registrationId/reject', {});

    if (response['success'] == false) {
      throw Exception(response['message']);
    }
  }

  Future<void> proposeReassignment(String token, String registrationId, String newCourseId) async {
    final apiClient = ApiClient(baseUrl: ApiConfig.host, token: token);
    final endpoint = '/registrations/$registrationId/propose-reassignment?newCourseId=$newCourseId';
    final response = await apiClient.put(endpoint, {});

    if (response['success'] == false) {
      throw Exception(response['message']);
    }
  }

  Future<List<InscriptionResponseModel>> getRegistrationsByCourse(String token, String courseId) async {
    final apiClient = ApiClient(baseUrl: ApiConfig.host, token: token);
    final response = await apiClient.get('/registrations/course/$courseId');

    if (response['success'] == false) {
      throw Exception(response['message']);
    }

    final List<dynamic> dataList = response['data'] ?? [];
    return dataList.map((json) => InscriptionResponseModel.fromJson(json)).toList();
  }
}