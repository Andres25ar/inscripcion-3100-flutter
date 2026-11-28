import '../../core/api/api_client.dart';
import '../../core/api/api_config.dart';
import '../models/inscription/inscription_detail_response_model.dart';
import '../models/inscription/inscription_request_model.dart';
import '../models/inscription/inscription_response_model.dart';
import '../models/inscription/update_inscription_request_model.dart';

class RegistrationService {
  /// Envía una solicitud de inscripción. Usa multipart si hay certificados.
  Future<void> createRegistration({
    required String token,
    required InscriptionRequestModel request,
    Map<String, String> certificates = const {},
  }) async {
    final apiClient = ApiClient(baseUrl: ApiConfig.host, token: token);

    if (certificates.isEmpty) {
      await apiClient.post('/registrations', request.toJson());
    } else {
      await apiClient.multipartPost(
        endpoint: '/registrations',
        fields: request.toMultipartFields(),
        files: certificates,
      );
    }
  }

  /// Actualiza una solicitud propia en estado PENDING u OBSERVED.
  /// Si certificates está vacío envía PUT JSON, si tiene archivos usa multipartPut con _method=PUT.
  Future<void> updateRegistration({
    required String token,
    required String registrationId,
    required UpdateInscriptionRequestModel request,
    Map<String, String> certificates = const {},
  }) async {
    final apiClient = ApiClient(baseUrl: ApiConfig.host, token: token);

    if (certificates.isEmpty) {
      await apiClient.put('/registrations/$registrationId', request.toJson());
    } else {
      await apiClient.multipartPut(
        endpoint: '/registrations/$registrationId',
        fields: request.toMultipartFields(),
        files: certificates,
      );
    }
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

  Future<InscriptionDetailResponseModel> getRegistrationDetail(
    String token,
    String id,
  ) async {
    final apiClient = ApiClient(baseUrl: ApiConfig.host, token: token);
    final response = await apiClient.get('/registrations/me/$id');

    final dynamic data = response['data'];
    if (data is! Map<String, dynamic>) {
      throw Exception('Formato de respuesta inválido al obtener el detalle');
    }

    return InscriptionDetailResponseModel.fromJson(data);
  }

  Future<Map<String, dynamic>> replyReassignment(
    String token,
    String registrationId,
    bool accept,
  ) async {
    final apiClient = ApiClient(baseUrl: ApiConfig.host, token: token);
    final endpoint = '/registrations/$registrationId/reply-reassignment';
    final response = await apiClient.put(endpoint, {'accepted': accept});

    return (response['data'] as Map<String, dynamic>?) ?? {};
  }
}

