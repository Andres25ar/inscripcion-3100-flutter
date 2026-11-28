import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:inscripcion_eet31k00/data/models/course/course_response_model.dart';
import 'package:inscripcion_eet31k00/data/models/inscription/inscription_detail_response_model.dart';
import 'package:inscripcion_eet31k00/data/models/student/student_response_model.dart';
import 'package:inscripcion_eet31k00/data/providers/auth_provider.dart';
import 'package:inscripcion_eet31k00/data/providers/course_provider.dart';
import 'package:inscripcion_eet31k00/data/providers/registration_provider.dart';
import 'package:inscripcion_eet31k00/presentation/pages/edit_inscription_page.dart';
import 'package:inscripcion_eet31k00/presentation/pages/inscription_detail_page.dart';

class FakeAuthProvider extends AuthProvider {
  @override
  String? get token => 'test_token';
}

class FakeCourseProvider extends CourseProvider {
  @override
  Future<void> fetchAvailableCourses(AuthProvider auth, int year) async {}
}

class FakeRegistrationProvider extends RegistrationProvider {
  FakeRegistrationProvider({InscriptionDetailResponseModel? detail}) {
    currentDetail = detail;
    isLoadingDetail = false;
  }

  @override
  Future<InscriptionDetailResponseModel?> fetchRegistrationDetail(
    String token,
    String id,
  ) async {
    return currentDetail;
  }
}

CourseResponseModel _createCourse({
  String id = 'course-1',
  int year = 2026,
  int studyYear = 2,
  String division = '1',
  String cycle = 'basic',
  String shift = 'morning',
  String? speciality = 'informatics',
}) {
  return CourseResponseModel(
    id: id,
    year: year,
    studyYear: studyYear,
    division: division,
    cycle: cycle,
    shift: shift,
    speciality: speciality,
    maxCapacity: 30,
    currentCapacity: 15,
    availablePlaces: 15,
    status: 'active',
  );
}

InscriptionDetailResponseModel _createDetail({
  required String status,
  CourseResponseModel? proposedCourse,
  String? reassignmentReason,
  String? observations,
  String? pendingSubjects,
  String? missingDocumentation,
  String? fileNumber,
  String? book,
  String? folio,
}) {
  return InscriptionDetailResponseModel(
    id: 'reg-uuid-1',
    status: status,
    student: StudentResponseModel(
      studentId: 'stud-1',
      studentDni: '40123456',
      studentCuil: '20-40123456-9',
      lastName: 'Gómez',
      firstName: 'Lucas',
      birthdate: DateTime(2010, 5, 20),
      gender: 'M',
    ),
    course: _createCourse(),
    proposedCourse: proposedCourse,
    reassignmentReason: reassignmentReason,
    observations: observations,
    pendingSubjects: pendingSubjects,
    missingDocumentation: missingDocumentation,
    institutionOfOrigin: 'Escuela N° 50',
    relationship: 'Padre',
    photoAuthorization: true,
    healthProblem: true,
    hasHealthProblemCertificate: true,
    healthProblemCertificateMessage: 'Certificado adjunto.',
    fileNumber: fileNumber,
    book: book,
    folio: folio,
  );
}

Widget _buildTestApp(InscriptionDetailResponseModel detail) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<AuthProvider>(create: (_) => FakeAuthProvider()),
      ChangeNotifierProvider<CourseProvider>(create: (_) => FakeCourseProvider()),
      ChangeNotifierProvider<RegistrationProvider>(
        create: (_) => FakeRegistrationProvider(detail: detail),
      ),
    ],
    child: MaterialApp(
      home: InscriptionDetailPage(
        registrationId: detail.id,
        initialDetail: detail,
      ),
    ),
  );
}

void main() {
  testWidgets('PENDING muestra datos base sin campos adicionales de resolución', (tester) async {
    final detail = _createDetail(status: 'PENDING');
    await tester.pumpWidget(_buildTestApp(detail));
    await tester.pumpAndSettle();

    expect(find.text('Detalle de Inscripción'), findsOneWidget);
    expect(find.text('Solicitud Pendiente'), findsOneWidget);
    expect(find.text('Lucas Gómez'), findsOneWidget);
    expect(find.text('20-40123456-9'), findsOneWidget);
    expect(find.text('Observaciones de Secretaría'), findsNothing);
    expect(find.text('Editar Inscripción'), findsNothing);
    expect(find.text('Descargar comprobante'), findsNothing);
  });

  testWidgets('OBSERVED muestra campos de observación y botón para editar inscripción', (tester) async {
    final detail = _createDetail(
      status: 'OBSERVED',
      observations: 'Falta firma del tutor',
      pendingSubjects: 'Matemática 1°',
      missingDocumentation: 'Fotocopia de DNI',
    );
    await tester.pumpWidget(_buildTestApp(detail));
    await tester.pumpAndSettle();

    expect(find.text('Solicitud Observada'), findsOneWidget);
    expect(find.text('Observaciones de Secretaría'), findsOneWidget);
    expect(find.text('Falta firma del tutor'), findsOneWidget);
    expect(find.text('Matemática 1°'), findsOneWidget);
    expect(find.text('Fotocopia de DNI'), findsOneWidget);

    final editButton = find.text('Editar Inscripción');
    expect(editButton, findsOneWidget);

    await tester.ensureVisible(editButton);
    await tester.tap(editButton);
    await tester.pumpAndSettle();

    expect(find.byType(EditInscriptionPage), findsOneWidget);
  });

  testWidgets('PROPOSED_REASSIGNMENT muestra curso propuesto, motivo y observaciones', (tester) async {
    final detail = _createDetail(
      status: 'PROPOSED_REASSIGNMENT',
      proposedCourse: _createCourse(
        id: 'course-prop-2',
        year: 2026,
        studyYear: 2,
        division: '3',
        cycle: 'upper',
        shift: 'afternoon',
        speciality: 'electromechanics',
      ),
      reassignmentReason: 'Sin vacantes en turno mañana',
      observations: 'Se sugiere turno tarde',
      pendingSubjects: 'Ninguna',
      missingDocumentation: 'Ninguna',
    );
    await tester.pumpWidget(_buildTestApp(detail));
    await tester.pumpAndSettle();

    expect(find.text('Propuesta de Reasignación'), findsWidgets);
    expect(find.text('Curso Propuesto (Reasignación)'), findsOneWidget);
    expect(find.text('course-prop-2'), findsOneWidget);
    expect(find.text('3°'), findsOneWidget);
    expect(find.text('Tarde'), findsOneWidget);
    expect(find.text('Electromecánica'), findsOneWidget);
    expect(find.text('Sin vacantes en turno mañana'), findsOneWidget);
    expect(find.text('Se sugiere turno tarde'), findsOneWidget);
  });

  testWidgets('APPROVED muestra legajo, libro, folio, observaciones y botón Descargar comprobante', (tester) async {
    final detail = _createDetail(
      status: 'APPROVED',
      observations: 'Inscripción completa',
      pendingSubjects: 'Sin materias previas',
      missingDocumentation: 'Completa',
      fileNumber: 'LEG-2026-100',
      book: 'Libro 5',
      folio: 'Folio 42',
    );
    await tester.pumpWidget(_buildTestApp(detail));
    await tester.pumpAndSettle();

    expect(find.text('Inscripción Aprobada'), findsOneWidget);
    expect(find.text('Datos de Legajo y Resolución'), findsOneWidget);
    expect(find.text('LEG-2026-100'), findsOneWidget);
    expect(find.text('Libro 5'), findsOneWidget);
    expect(find.text('Folio 42'), findsOneWidget);
    expect(find.text('Inscripción completa'), findsOneWidget);
    expect(find.text('Sin materias previas'), findsOneWidget);
    expect(find.text('Completa'), findsOneWidget);
    expect(find.text('Descargar comprobante'), findsOneWidget);
  });

  testWidgets('REJECTED muestra observaciones, materias pendientes y documentación faltante', (tester) async {
    final detail = _createDetail(
      status: 'REJECTED',
      observations: 'Superó el límite de inscripciones',
      pendingSubjects: 'Física y Química',
      missingDocumentation: 'Certificado analítico',
    );
    await tester.pumpWidget(_buildTestApp(detail));
    await tester.pumpAndSettle();

    expect(find.text('Solicitud Rechazada'), findsOneWidget);
    expect(find.text('Detalle de Resolución'), findsOneWidget);
    expect(find.text('Superó el límite de inscripciones'), findsOneWidget);
    expect(find.text('Física y Química'), findsOneWidget);
    expect(find.text('Certificado analítico'), findsOneWidget);
    expect(find.text('Descargar comprobante'), findsNothing);
    expect(find.text('Editar Inscripción'), findsNothing);
  });
}
