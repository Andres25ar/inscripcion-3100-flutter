import '../../core/api/api_client.dart';
import '../../core/api/api_config.dart';
import '../models/inscription/inscription_request_model.dart';
import '../models/inscription/inscription_response_model.dart';

class RegistrationService {
  Future<InscriptionResponseModel> createRegistration(String token, InscriptionRequestModel request) async {
    final apiClient = ApiClient(baseUrl: ApiConfig.host, token: token);
    final response = await apiClient.post('/registrations', request.toJson());

    if (response['success'] == false) {
      throw Exception(response['message']);
    }

    return InscriptionResponseModel.fromJson(response['data']);
  }

  Future<List<InscriptionResponseModel>> getMyRegistrations(String token) async {
    final apiClient = ApiClient(baseUrl: ApiConfig.host, token: token);

    final response = await apiClient.get('/registrations/me');

    if (response['success'] == false) {
      throw Exception(response['message']);
    }

    final List<dynamic> data = response['data'] ?? [];
    return data.map((json) => InscriptionResponseModel.fromJson(json)).toList();
  }

  Future<void> replyReassignment(String token, int registrationId, bool accept) async {
    final apiClient = ApiClient(baseUrl: ApiConfig.host, token: token);
    final endpoint = '/registrations/$registrationId/reply-reassignment?accept=$accept';
    final response = await apiClient.put(endpoint, {});

    if (response['success'] == false) {
      throw Exception(response['message']);
    }
  }
}