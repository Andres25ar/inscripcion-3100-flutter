import '../../core/api/api_client.dart';
import '../../core/api/api_config.dart';
import '../models/course/course_response_model.dart';

class CourseService {
  Future<List<CourseResponseModel>> getAvailableCourses({
    required String token,
    required int year,
  }) async {
    final apiClient = ApiClient(baseUrl: ApiConfig.host, token: token);

    final response = await apiClient.get('/courses/available?year=$year');

    final rawData = response['data'];
    if (rawData is List) {
      return rawData
          .whereType<Map<String, dynamic>>()
          .map((json) => CourseResponseModel.fromJson(json))
          .toList();
    }
    return [];
  }
}
