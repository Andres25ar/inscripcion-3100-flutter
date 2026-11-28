import 'package:inscripcion_eet31k00/core/api/api_client.dart';
import 'package:inscripcion_eet31k00/core/api/api_config.dart';
import 'package:inscripcion_eet31k00/data/models/message_response_model.dart';
import 'package:inscripcion_eet31k00/data/models/notification/notification_request_model.dart';
import 'package:inscripcion_eet31k00/data/models/notification/notification_response_model.dart';

class NotificationService {
  Future<MessageResponseModel> sendNotification(
      NotificationRequestModel request, String token) async {
    final apiClient = ApiClient(baseUrl: ApiConfig.host, token: token);
    final response =
        await apiClient.post('/notifications/create', request.toJson());

    if (response['success'] == false) {
      throw Exception(response['message']);
    }

    return MessageResponseModel.fromJson(response['data']);
  }

  Future<void> readNotification(int userNotification, String token) async {
    final apiClient = ApiClient(baseUrl: ApiConfig.host, token: token);
    final response =
        await apiClient.put('/notifications/$userNotification/read', {});

    if (response['success'] == false) {
      throw Exception(response['message']);
    }
  }

  Future<List<NotificationResponseModel>> getInbox(String token) async {
    final apiClient = ApiClient(baseUrl: ApiConfig.host, token: token);
    final response = await apiClient.get('/notifications');

    final rawData = response['data'];
    if (rawData is List) {
      return rawData
          .whereType<Map<String, dynamic>>()
          .map((json) => NotificationResponseModel.fromJson(json))
          .toList();
    }
    return [];
  }
}
