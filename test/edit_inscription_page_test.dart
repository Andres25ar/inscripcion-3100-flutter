import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:inscripcion_eet31k00/data/models/auth/auth_response_model.dart';
import 'package:inscripcion_eet31k00/data/models/auth/user_model.dart';
import 'package:inscripcion_eet31k00/data/models/course/course_response_model.dart';
import 'package:inscripcion_eet31k00/data/models/inscription/inscription_detail_response_model.dart';
import 'package:inscripcion_eet31k00/data/models/inscription/update_inscription_request_model.dart';
import 'package:inscripcion_eet31k00/data/models/student/student_response_model.dart';
import 'package:inscripcion_eet31k00/data/providers/auth_provider.dart';
import 'package:inscripcion_eet31k00/data/providers/course_provider.dart';
import 'package:inscripcion_eet31k00/data/providers/registration_provider.dart';
import 'package:inscripcion_eet31k00/presentation/pages/edit_inscription_page.dart';

class FakeAuthProvider extends AuthProvider {
  @override
  String? get token => 'test_token';

  @override
  AuthResponseModel? get currentUser => AuthResponseModel(
        user: UserModel(
          id: 'user-uuid',
          name: 'Tutor',
          lastname: 'Gómez',
          email: 'tutor@test.com',
          roles: ['TUTOR'],
          userPhone: '3874112233',
        ),
        token: 'test_token',
      );
}

class FakeCourseProvider extends CourseProvider {
  final List<CourseResponseModel> _courses;
  FakeCourseProvider(this._courses);

  @override
  List<CourseResponseModel> get availableCourses => _courses;

  @override
  Future<void> fetchAvailableCourses(AuthProvider auth, int year) async {
    // No-op para mantener cursos de prueba
  }
}

class FakeRegistrationProvider extends RegistrationProvider {
  bool updateRegistrationCalled = false;
  UpdateInscriptionRequestModel? lastUpdateRequest;
  Map<String, String>? lastCertificates;

  FakeRegistrationProvider({
    InscriptionDetailResponseModel? detail,
  }) {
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

  @override
  Future<bool> updateRegistration({
    required String token,
    required String registrationId,
    required UpdateInscriptionRequestModel request,
    Map<String, String> certificates = const {},
  }) async {
    updateRegistrationCalled = true;
    lastUpdateRequest = request;
    lastCertificates = certificates;
    return true;
  }
}

CourseResponseModel _createDummyCourse({
  String id = 'course-1',
  int studyYear = 1,
  String division = '1',
  String shift = 'Mañana',
  String speciality = 'Informática',
}) {
  return CourseResponseModel(
    id: id,
    year: 2026,
    studyYear: studyYear,
    division: division,
    cycle: 'basic',
    shift: shift,
    speciality: speciality,
    maxCapacity: 30,
    currentCapacity: 15,
    availablePlaces: 15,
    status: 'active',
  );
}

InscriptionDetailResponseModel _createDummyDetail({
  String status = 'PENDING',
  bool healthProblem = false,
  bool hasHealthProblemCertificate = false,
  String? observations,
  String? pendingSubjects,
  String? missingDocumentation,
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
    course: _createDummyCourse(id: 'course-1'),
    institutionOfOrigin: 'Escuela N° 50',
    relationship: 'Padre',
    photoAuthorization: true,
    healthProblem: healthProblem,
    inclusionStudent: false,
    contactImpediment: false,
    legalProceedings: false,
    hasHealthProblemCertificate: hasHealthProblemCertificate,
    observations: observations,
    pendingSubjects: pendingSubjects,
    missingDocumentation: missingDocumentation,
  );
}

Widget _buildTestApp({
  required FakeRegistrationProvider regProvider,
  required FakeCourseProvider courseProvider,
  InscriptionDetailResponseModel? initialDetail,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<AuthProvider>(create: (_) => FakeAuthProvider()),
      ChangeNotifierProvider<RegistrationProvider>.value(value: regProvider),
      ChangeNotifierProvider<CourseProvider>.value(value: courseProvider),
    ],
    child: MaterialApp(
      home: EditInscriptionPage(
        registrationId: 'reg-uuid-1',
        initialDetail: initialDetail,
      ),
    ),
  );
}

void main() {
  testWidgets('Precarga correctamente los datos de la inscripción en estado PENDING', (tester) async {
    final detail = _createDummyDetail(status: 'PENDING');
    final courses = [_createDummyCourse(id: 'course-1'), _createDummyCourse(id: 'course-2', division: '2')];

    final regProv = FakeRegistrationProvider(detail: detail);
    final courseProv = FakeCourseProvider(courses);

    await tester.pumpWidget(_buildTestApp(
      regProvider: regProv,
      courseProvider: courseProv,
      initialDetail: detail,
    ));
    await tester.pumpAndSettle();

    // Verifica encabezado y ficha del alumno
    expect(find.text('Editar Inscripción'), findsOneWidget);
    expect(find.text('Lucas Gómez'), findsOneWidget);
    expect(find.text('CUIL: 20-40123456-9'), findsOneWidget);
    expect(find.text('Pendiente'), findsOneWidget);

    // No debe mostrar banner de observación en PENDING
    expect(find.text('Solicitud Observada por Secretaría'), findsNothing);

    // Verifica campos precargados
    expect(find.text('Escuela N° 50'), findsOneWidget);
    expect(find.text('Padre'), findsWidgets);
    expect(find.text('3874112233'), findsOneWidget);
  });

  testWidgets('Muestra banner de observaciones cuando la solicitud está en estado OBSERVED', (tester) async {
    final detail = _createDummyDetail(
      status: 'OBSERVED',
      observations: 'Certificado de vacunas ilegible',
      pendingSubjects: 'Matemática 1° año',
      missingDocumentation: 'Partida de nacimiento actualizada',
    );
    final courses = [_createDummyCourse(id: 'course-1')];

    final regProv = FakeRegistrationProvider(detail: detail);
    final courseProv = FakeCourseProvider(courses);

    await tester.pumpWidget(_buildTestApp(
      regProvider: regProv,
      courseProvider: courseProv,
      initialDetail: detail,
    ));
    await tester.pumpAndSettle();

    expect(find.text('Solicitud Observada por Secretaría'), findsOneWidget);
    expect(find.textContaining('Certificado de vacunas ilegible'), findsOneWidget);
    expect(find.textContaining('Matemática 1° año'), findsOneWidget);
    expect(find.textContaining('Partida de nacimiento actualizada'), findsOneWidget);
  });

  testWidgets('Muestra indicador de certificado ya adjunto en el sistema cuando hasHealthProblemCertificate es true', (tester) async {
    final detail = _createDummyDetail(
      status: 'PENDING',
      healthProblem: true,
      hasHealthProblemCertificate: true,
    );
    final courses = [_createDummyCourse(id: 'course-1')];

    final regProv = FakeRegistrationProvider(detail: detail);
    final courseProv = FakeCourseProvider(courses);

    await tester.pumpWidget(_buildTestApp(
      regProvider: regProv,
      courseProvider: courseProv,
      initialDetail: detail,
    ));
    await tester.pumpAndSettle();

    expect(find.text('Certificado ya adjunto en el sistema'), findsOneWidget);
    expect(find.text('Reemplazar'), findsOneWidget);
  });

  testWidgets('Envía la actualización al presionar Guardar Cambios', (tester) async {
    final detail = _createDummyDetail(status: 'PENDING');
    final courses = [_createDummyCourse(id: 'course-1')];

    final regProv = FakeRegistrationProvider(detail: detail);
    final courseProv = FakeCourseProvider(courses);

    await tester.pumpWidget(_buildTestApp(
      regProvider: regProv,
      courseProvider: courseProv,
      initialDetail: detail,
    ));
    await tester.pumpAndSettle();

    final saveButton = find.text('Guardar Cambios');
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(regProv.updateRegistrationCalled, isTrue);
    expect(regProv.lastUpdateRequest?.idCourse, 'course-1');
    expect(regProv.lastUpdateRequest?.relationship, 'Padre');
    expect(regProv.lastUpdateRequest?.institutionOfOrigin, 'Escuela N° 50');
  });
}
