import 'package:flutter_test/flutter_test.dart';
import 'package:inscripcion_eet31k00/core/api/api_client.dart';
import 'package:inscripcion_eet31k00/core/api/api_exception.dart';
import 'package:inscripcion_eet31k00/data/models/student/student_request_model.dart';
import 'package:inscripcion_eet31k00/data/models/student/update_student_request_model.dart';
import 'package:inscripcion_eet31k00/data/services/student_service.dart';

class FakeApiClient extends ApiClient {
  FakeApiClient() : super(baseUrl: 'http://test');

  String? lastEndpoint;
  Map<String, dynamic>? lastBody;
  Map<String, dynamic> responseToReturn = {};
  bool throwException = false;

  @override
  Future<Map<String, dynamic>> get(String endpoint) async {
    lastEndpoint = endpoint;
    if (throwException) {
      throw ApiException(message: 'Error en get', statusCode: 400);
    }
    return responseToReturn;
  }

  @override
  Future<Map<String, dynamic>> post(String endpoint, Map<String, dynamic> body) async {
    lastEndpoint = endpoint;
    lastBody = body;
    if (throwException) {
      throw ApiException(message: 'Error en post', statusCode: 422);
    }
    return responseToReturn;
  }

  @override
  Future<Map<String, dynamic>> put(String endpoint, Map<String, dynamic> body) async {
    lastEndpoint = endpoint;
    lastBody = body;
    if (throwException) {
      throw ApiException(message: 'Error en put', statusCode: 422);
    }
    return responseToReturn;
  }
}

void main() {
  group('StudentService', () {
    late FakeApiClient fakeApi;
    late StudentService service;

    setUp(() {
      fakeApi = FakeApiClient();
      service = StudentService(fakeApi);
    });

    test('registerStudent asigna token, llama /students y parsea data', () async {
      fakeApi.responseToReturn = {
        'data': {
          'id': 'uuid-100',
          'studentDni': '50123456',
          'studentCuil': '20501234567',
          'firstName': 'Lucas',
          'lastName': 'Perez',
          'gender': 'Masculino',
          'birthdate': '2010-08-20',
        }
      };

      final request = StudentRequestModel(
        studentDni: '50123456',
        studentCuil: '20501234567',
        firstName: 'Lucas',
        lastName: 'Perez',
        birthdate: DateTime(2010, 8, 20),
        gender: 'Masculino',
        birthplace: 'Salta',
        address: 'San Martin 123',
      );

      final result = await service.registerStudent(token: 'token-abc', request: request);

      expect(fakeApi.token, 'token-abc');
      expect(fakeApi.lastEndpoint, '/students');
      expect(result.studentId, 'uuid-100');
      expect(result.firstName, 'Lucas');
      expect(result.gender, 'Masculino');
    });

    test('getMyStudents asigna token y retorna lista de alumnos', () async {
      fakeApi.responseToReturn = {
        'data': [
          {
            'id': 'uuid-1',
            'studentDni': '50123456',
            'studentCuil': '20501234567',
            'firstName': 'Lucas',
            'lastName': 'Perez',
            'gender': 'Masculino',
            'birthdate': '2010-08-20',
          },
          {
            'id': 'uuid-2',
            'studentDni': '52123456',
            'studentCuil': '27521234560',
            'firstName': 'Sofia',
            'lastName': 'Perez',
            'gender': 'Femenino',
            'birthdate': '2012-04-15',
          }
        ]
      };

      final result = await service.getMyStudents('token-xyz');

      expect(fakeApi.token, 'token-xyz');
      expect(fakeApi.lastEndpoint, '/students/me');
      expect(result.length, 2);
      expect(result[0].studentId, 'uuid-1');
      expect(result[1].studentId, 'uuid-2');
    });

    test('getMyStudents retorna lista vacía cuando data está vacía', () async {
      fakeApi.responseToReturn = {'data': []};

      final result = await service.getMyStudents('token-xyz');

      expect(result, isEmpty);
    });

    test('updateStudent asigna token, llama /students/{id} y retorna alumno', () async {
      fakeApi.responseToReturn = {
        'data': {
          'id': 'uuid-1',
          'studentDni': '50123456',
          'studentCuil': '20501234567',
          'firstName': 'Lucas Modificado',
          'lastName': 'Perez',
          'gender': 'Masculino',
          'birthdate': '2010-08-20',
        }
      };

      final updateRequest = UpdateStudentRequestModel(
        firstName: 'Lucas Modificado',
        lastName: 'Perez',
        birthdate: DateTime(2010, 8, 20),
        gender: 'Masculino',
        birthplace: 'Salta',
        address: 'San Martin 123',
      );

      final result = await service.updateStudent(
        token: 'token-put',
        studentId: 'uuid-1',
        request: updateRequest,
      );

      expect(fakeApi.token, 'token-put');
      expect(fakeApi.lastEndpoint, '/students/uuid-1');
      expect(result.firstName, 'Lucas Modificado');
    });

    test('propaga ApiException cuando la API falla', () async {
      fakeApi.throwException = true;

      final request = StudentRequestModel(
        studentDni: '50123456',
        studentCuil: '20501234567',
        firstName: 'Lucas',
        lastName: 'Perez',
        birthdate: DateTime(2010, 8, 20),
        gender: 'Masculino',
        birthplace: 'Salta',
        address: 'San Martin 123',
      );

      expect(
        () => service.registerStudent(token: 'token-abc', request: request),
        throwsA(isA<ApiException>()),
      );
    });
  });
}
