import 'package:http/http.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_config.dart';
import '../models/course/course_response_model.dart';

class CourseService {
  Future<List<CourseResponseModel>> getAvailableCourses({
    required String token,
    required int year,
  }) async {
    final apiClient = ApiClient(
      baseUrl: ApiConfig.host,
      token: token,
    );

    final response = await apiClient.get('/courses/available?year=$year');

    if (response['success'] == false) {
      throw Exception(response['message']);
    }

    final List<dynamic> dataList = response['data'] ?? [];

    return dataList.map((json) => CourseResponseModel.fromJson(json)).toList();
  }
}