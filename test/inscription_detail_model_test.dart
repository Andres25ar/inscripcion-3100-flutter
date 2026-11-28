import 'package:flutter_test/flutter_test.dart';
import 'package:inscripcion_eet31k00/data/models/inscription/inscription_detail_response_model.dart';

void main() {
  group('InscriptionDetailResponseModel Tests', () {
    final sampleJson = {
      "id": "uuid-1234",
      "status": "PROPOSED_REASSIGNMENT",
      "student": {
        "id": "student-uuid",
        "studentCuil": "20-12345678-9",
        "firstName": "Juan",
        "lastName": "Pérez",
      },
      "course": {
        "id": "course-1",
        "year": 2026,
        "studyYear": 3,
        "division": "1",
        "cycle": "basic",
        "shift": "morning",
        "speciality": "informatics",
      },
      "proposedCourse": {
        "id": "course-2",
        "year": 2026,
        "studyYear": 3,
        "division": "2",
        "cycle": "basic",
        "shift": "afternoon",
        "speciality": "informatics",
      },
      "institutionOfOrigin": "Escuela N° 12",
      "relationship": "Padre",
      "photoAuthorization": true,
      "healthProblem": false,
      "inclusionStudent": false,
      "contactImpediment": false,
      "legalProceedings": false,
      "hasHealthProblemCertificate": false,
      "hasInclusionStudentCertificate": false,
      "hasContactImpedimentCertificate": false,
      "hasLegalProceedingsCertificate": false,
      "healthProblemCertificateMessage": "Sin certificado adjunto.",
      "inclusionStudentCertificateMessage": "Sin certificado adjunto.",
      "contactImpedimentCertificateMessage": "Sin certificado adjunto.",
      "legalProceedingsCertificateMessage": "Sin certificado adjunto.",
      "reassignmentReason": "Falta de cupo en el turno mañana",
      "observations": "Se propone el turno tarde por disponibilidad",
      "pendingSubjects": "Matemática previa",
      "missingDocumentation": "Fotocopia de DNI legalizada",
      "fileNumber": "LEG-2026-001",
      "book": "Libro 4",
      "folio": "Folio 12",
    };

    test('Parsea correctamente JSON completo con PROPOSED_REASSIGNMENT', () {
      final model = InscriptionDetailResponseModel.fromJson(sampleJson);

      expect(model.id, 'uuid-1234');
      expect(model.status, 'PROPOSED_REASSIGNMENT');
      expect(model.student.firstName, 'Juan');
      expect(model.student.lastName, 'Pérez');
      expect(model.student.studentCuil, '20-12345678-9');

      expect(model.course.id, 'course-1');
      expect(model.course.studyYear, 3);
      expect(model.course.shift, 'morning');

      expect(model.proposedCourse, isNotNull);
      expect(model.proposedCourse!.id, 'course-2');
      expect(model.proposedCourse!.division, '2');
      expect(model.proposedCourse!.shift, 'afternoon');

      expect(model.reassignmentReason, 'Falta de cupo en el turno mañana');
      expect(model.observations, 'Se propone el turno tarde por disponibilidad');
      expect(model.pendingSubjects, 'Matemática previa');
      expect(model.missingDocumentation, 'Fotocopia de DNI legalizada');
      expect(model.photoAuthorization, isTrue);
      expect(model.institutionOfOrigin, 'Escuela N° 12');
      expect(model.relationship, 'Padre');
    });

    test('Tolera campos nulos o ausentes de forma defensiva', () {
      final minimalJson = {
        "id": "uuid-minimal",
        "status": "PENDING",
      };

      final model = InscriptionDetailResponseModel.fromJson(minimalJson);

      expect(model.id, 'uuid-minimal');
      expect(model.status, 'PENDING');
      expect(model.proposedCourse, isNull);
      expect(model.reassignmentReason, isNull);
      expect(model.observations, isNull);
      expect(model.pendingSubjects, isNull);
      expect(model.missingDocumentation, isNull);
      expect(model.photoAuthorization, isFalse);
    });

    test('toJson serializa correctamente los datos principales', () {
      final model = InscriptionDetailResponseModel.fromJson(sampleJson);
      final json = model.toJson();

      expect(json['id'], 'uuid-1234');
      expect(json['status'], 'PROPOSED_REASSIGNMENT');
      expect(json['student']['firstName'], 'Juan');
      expect(json['course']['studyYear'], 3);
      expect(json['proposedCourse']['division'], '2');
      expect(json['reassignmentReason'], 'Falta de cupo en el turno mañana');
    });
  });
}
