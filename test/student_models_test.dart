import 'package:flutter_test/flutter_test.dart';
import 'package:inscripcion_eet31k00/data/models/student/student_request_model.dart';
import 'package:inscripcion_eet31k00/data/models/student/student_response_model.dart';
import 'package:inscripcion_eet31k00/data/models/student/update_student_request_model.dart';

void main() {
  group('StudentRequestModel', () {
    test('toJson serializa todos los campos requeridos y opcionales', () {
      final request = StudentRequestModel(
        studentDni: '50123456',
        studentCuil: '20501234567',
        firstName: 'Lucas',
        lastName: 'Perez',
        birthdate: DateTime(2010, 8, 20),
        gender: 'Masculino',
        birthplace: 'Salta Capital',
        address: 'Av. San Martín 123',
        studentEmail: 'lucas@example.com',
        studentPhone: '3874112233',
      );

      final json = request.toJson();

      expect(json['studentDni'], '50123456');
      expect(json['studentCuil'], '20501234567');
      expect(json['firstName'], 'Lucas');
      expect(json['lastName'], 'Perez');
      expect(json['gender'], 'Masculino');
      expect(json['birthplace'], 'Salta Capital');
      expect(json['address'], 'Av. San Martín 123');
      expect(json['studentEmail'], 'lucas@example.com');
      expect(json['studentPhone'], '3874112233');
      expect(json['birthdate'], contains('2010-08-20'));
    });
  });

  group('UpdateStudentRequestModel', () {
    test('toJson excluye DNI y CUIL (campos inmutables en Laravel)', () {
      final update = UpdateStudentRequestModel(
        firstName: 'Lucas Daniel',
        lastName: 'Perez Gomez',
        birthdate: DateTime(2010, 8, 20),
        gender: 'Masculino',
        birthplace: 'Salta Capital',
        address: 'Calle Nueva 456',
        studentEmail: 'lucas.daniel@example.com',
        studentPhone: '3875556677',
      );

      final json = update.toJson();

      expect(json.containsKey('studentDni'), isFalse);
      expect(json.containsKey('studentCuil'), isFalse);
      expect(json['firstName'], 'Lucas Daniel');
      expect(json['lastName'], 'Perez Gomez');
      expect(json['gender'], 'Masculino');
      expect(json['address'], 'Calle Nueva 456');
    });
  });

  group('StudentResponseModel', () {
    test('fromJson mapea correctamente respuesta de Laravel con id UUID', () {
      final json = {
        'id': '01a16659-d4fc-73a1-9de8-4aa196a4d573',
        'studentDni': '50123456',
        'studentCuil': '20501234567',
        'firstName': 'Lucas',
        'lastName': 'Perez',
        'studentEmail': 'lucas@example.com',
        'studentPhone': '3874112233',
        'birthdate': '2010-08-20',
        'gender': 'Masculino',
        'birthplace': 'Salta Capital',
        'address': 'Av. San Martin 123',
      };

      final response = StudentResponseModel.fromJson(json);

      expect(response.studentId, '01a16659-d4fc-73a1-9de8-4aa196a4d573');
      expect(response.studentDni, '50123456');
      expect(response.studentCuil, '20501234567');
      expect(response.firstName, 'Lucas');
      expect(response.lastName, 'Perez');
      expect(response.gender, 'Masculino');
      expect(response.birthplace, 'Salta Capital');
      expect(response.address, 'Av. San Martin 123');
      expect(response.birthdate.year, 2010);
      expect(response.birthdate.month, 8);
      expect(response.birthdate.day, 20);
    });

    test('fromJson tolera birthplace y address nulos', () {
      final json = {
        'id': 'uuid-999',
        'studentDni': '40123456',
        'studentCuil': '27401234560',
        'firstName': 'Maria',
        'lastName': 'Gomez',
        'gender': 'Femenino',
        'birthdate': '2011-05-10',
        'birthplace': null,
        'address': null,
      };

      final response = StudentResponseModel.fromJson(json);

      expect(response.studentId, 'uuid-999');
      expect(response.firstName, 'Maria');
      expect(response.gender, 'Femenino');
      expect(response.birthplace, isNull);
      expect(response.address, isNull);
    });
  });
}
