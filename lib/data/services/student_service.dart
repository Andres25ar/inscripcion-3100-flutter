import '../../core/api/api_client.dart';
import '../../core/api/api_config.dart';
import '../models/student/student_request_model.dart';
import '../models/student/student_response_model.dart';

class StudentService {

  Future<StudentResponseModel> registerStudent({
    required String token,
    required StudentRequestModel request,
  }) async {
    final apiClient = ApiClient(baseUrl: ApiConfig.host, token: token);
    final response = await apiClient.post('/students', request.toJson());

    if (response['success'] == false) {
      throw Exception(response['message']);
    }

    return StudentResponseModel.fromJson(response['data']);
  }

  Future<List<StudentResponseModel>> getMyStudents(String token) async {
    final apiClient = ApiClient(baseUrl: ApiConfig.host, token: token);
    final response = await apiClient.get('/students/me');

    if (response['success'] == false) {
      throw Exception(response['message']);
    }

    final List<dynamic> data = response['data'] ?? [];
    return data.map((json) => StudentResponseModel.fromJson(json)).toList();
  }

  Future<StudentResponseModel> updateStudent({
    required String token,
    required int studentId,
    required StudentRequestModel request,
  }) async {
    final apiClient = ApiClient(baseUrl: ApiConfig.host, token: token);

    final dynamic response = await apiClient.put(
      '/students/$studentId',
      request.toJson(),
    );

    if (response['success'] == false) {
      throw Exception(response['message']);
    }

    return StudentResponseModel.fromJson(response['data'] as Map<String, dynamic>);
  }
}