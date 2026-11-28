import 'package:flutter_test/flutter_test.dart';
import 'package:inscripcion_eet31k00/data/models/inscription/update_inscription_request_model.dart';

void main() {
  group('UpdateInscriptionRequestModel Tests', () {
    test('toJson genera mapa esperado para PUT JSON', () {
      final model = UpdateInscriptionRequestModel(
        idCourse: 'course-uuid-1',
        relationship: 'Padre',
        institutionOfOrigin: 'Escuela Técnica N° 1',
        userPhone: '3871234567',
        photoAuthorization: true,
        healthProblem: false,
        inclusionStudent: true,
        contactImpediment: false,
        legalProceedings: false,
      );

      final json = model.toJson();

      expect(json['idCourse'], 'course-uuid-1');
      expect(json['relationship'], 'Padre');
      expect(json['institutionOfOrigin'], 'Escuela Técnica N° 1');
      expect(json['user_phone'], '3871234567');
      expect(json['photoAuthorization'], true);
      expect(json['healthProblem'], false);
      expect(json['inclusionStudent'], true);
      expect(json['contactImpediment'], false);
      expect(json['legalProceedings'], false);
      expect(json.containsKey('studentId'), false);
    });

    test('toJson omite o limpia institutionOfOrigin y user_phone cuando son nulos o vacíos', () {
      final model = UpdateInscriptionRequestModel(
        idCourse: 'course-uuid-2',
        relationship: 'Madre',
        institutionOfOrigin: '   ',
        userPhone: '',
        photoAuthorization: false,
        healthProblem: true,
        inclusionStudent: false,
        contactImpediment: false,
        legalProceedings: true,
      );

      final json = model.toJson();

      expect(json['idCourse'], 'course-uuid-2');
      expect(json['relationship'], 'Madre');
      expect(json['institutionOfOrigin'], isNull);
      expect(json.containsKey('user_phone'), false);
      expect(json['photoAuthorization'], false);
      expect(json['healthProblem'], true);
      expect(json['legalProceedings'], true);
    });

    test('toMultipartFields convierte todos los valores en String', () {
      final model = UpdateInscriptionRequestModel(
        idCourse: 'course-uuid-3',
        relationship: 'Tutor Legal',
        institutionOfOrigin: 'Colegio Belgrano',
        userPhone: '3875551122',
        photoAuthorization: true,
        healthProblem: true,
        inclusionStudent: false,
        contactImpediment: true,
        legalProceedings: false,
      );

      final fields = model.toMultipartFields();

      expect(fields['idCourse'], 'course-uuid-3');
      expect(fields['relationship'], 'Tutor Legal');
      expect(fields['institutionOfOrigin'], 'Colegio Belgrano');
      expect(fields['user_phone'], '3875551122');
      expect(fields['photoAuthorization'], 'true');
      expect(fields['healthProblem'], 'true');
      expect(fields['inclusionStudent'], 'false');
      expect(fields['contactImpediment'], 'true');
      expect(fields['legalProceedings'], 'false');
      expect(fields.containsKey('studentId'), false);
    });
  });
}
