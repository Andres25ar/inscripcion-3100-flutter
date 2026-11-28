import 'package:inscripcion_eet31k00/core/api/api_client.dart';
import 'package:inscripcion_eet31k00/core/api/api_config.dart';
import 'package:inscripcion_eet31k00/data/models/course/course_request_model.dart';
import 'package:inscripcion_eet31k00/data/models/course/course_response_model.dart';

class CourseAdminService {
  Future<CourseResponseModel> createCourse (String token, CourseRequestModel request) async {
    final apiClient = ApiClient(baseUrl: ApiConfig.host, token: token);
    final response = await apiClient.post('/courses/create', request.toJson());

    if (response['success'] == false){
      throw Exception(response['message']);
    }

    return CourseResponseModel.fromJson(response['data']);
  }

  Future<String> cloneYear(String token, int year) async {
    final apiClient = ApiClient(baseUrl: ApiConfig.host, token: token);

    final response = await apiClient.post('/courses/clone/$year', {});

    if (response['success'] == false){
      throw Exception(response['message']);
    }

    return response['data'] != null ? response['data']['message'] ?? 'Clonado exitoso' : 'Clonado exitoso';
  }
}