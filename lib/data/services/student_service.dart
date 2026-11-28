import '../../core/api/api_client.dart';
import '../../core/api/api_config.dart';
import '../models/student/student_request_model.dart';
import '../models/student/student_response_model.dart';
import '../models/student/update_student_request_model.dart';

class StudentService {
  final ApiClient apiClient;

  StudentService([ApiClient? client])
      : apiClient = client ?? ApiClient(baseUrl: ApiConfig.host);

  Future<StudentResponseModel> registerStudent({
    required String token,
    required StudentRequestModel request,
  }) async {
    apiClient.token = token;
    final response = await apiClient.post('/students', request.toJson());
    final data = (response['data'] as Map<String, dynamic>?) ?? response;
    return StudentResponseModel.fromJson(data);
  }

  Future<List<StudentResponseModel>> getMyStudents(String token) async {
    apiClient.token = token;
    final response = await apiClient.get('/students/me');

    final rawData = response['data'];
    if (rawData is List) {
      return rawData
          .whereType<Map<String, dynamic>>()
          .map((json) => StudentResponseModel.fromJson(json))
          .toList();
    }
    return [];
  }

  Future<StudentResponseModel> updateStudent({
    required String token,
    required String studentId,
    required UpdateStudentRequestModel request,
  }) async {
    apiClient.token = token;
    final response = await apiClient.put(
      '/students/$studentId',
      request.toJson(),
    );

    final data = (response['data'] as Map<String, dynamic>?) ?? response;
    return StudentResponseModel.fromJson(data);
  }
}
