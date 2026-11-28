import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:inscripcion_eet31k00/data/models/course/course_response_model.dart';
import 'package:inscripcion_eet31k00/data/models/inscription/inscription_response_model.dart';
import 'package:inscripcion_eet31k00/data/models/student/student_response_model.dart';
import 'package:inscripcion_eet31k00/data/providers/auth_provider.dart';
import 'package:inscripcion_eet31k00/data/providers/course_provider.dart';
import 'package:inscripcion_eet31k00/data/providers/registration_provider.dart';
import 'package:inscripcion_eet31k00/presentation/pages/my_inscriptions_page.dart';

class FakeAuthProvider extends AuthProvider {
  @override
  String? get token => 'test_token';
}

class FakeCourseProvider extends CourseProvider {
  @override
  Future<void> fetchAvailableCourses(AuthProvider auth, int year) async {}
}

class FakeRegistrationProvider extends RegistrationProvider {
  FakeRegistrationProvider(List<InscriptionResponseModel> items) {
    myInscriptions = items;
    isLoading = false;
  }

  @override
  Future<void> fetchMyRegistrations(String token) async {
    // No-op para mantener las inscripciones de prueba
  }
}

InscriptionResponseModel _createDummyRegistration({
  required String id,
  required String status,
  String firstName = 'Juan',
  String lastName = 'Pérez',
}) {
  return InscriptionResponseModel(
    registrationId: id,
    registrationDate: DateTime(2026, 3, 1),
    student: StudentResponseModel(
      studentId: 'stud-$id',
      studentDni: '12345678',
      studentCuil: '20-12345678-9',
      lastName: lastName,
      firstName: firstName,
      birthdate: DateTime(2010, 1, 1),
      gender: 'M',
    ),
    course: CourseResponseModel(
      id: 'course-1',
      year: 2026,
      studyYear: 1,
      division: '1',
      cycle: 'Básico',
      shift: 'Mañana',
      maxCapacity: 30,
      currentCapacity: 15,
      availablePlaces: 15,
      status: 'active',
    ),
    photoAuthorization: true,
    tutorEmail: 'tutor@test.com',
    dni: 12345678,
    cuil: '20-12345678-9',
    firstName: 'Tutor',
    lastName: 'Pérez',
    tutor2Birthdate: DateTime(1980, 1, 1),
    healthProblem: false,
    inclusionStudent: false,
    contactImpediment: false,
    legalProceedings: false,
    status: status,
  );
}

Widget _buildTestApp(List<InscriptionResponseModel> registrations) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<AuthProvider>(create: (_) => FakeAuthProvider()),
      ChangeNotifierProvider<CourseProvider>(create: (_) => FakeCourseProvider()),
      ChangeNotifierProvider<RegistrationProvider>(
        create: (_) => FakeRegistrationProvider(registrations),
      ),
    ],
    child: const MaterialApp(
      home: MyInscriptionsPage(),
    ),
  );
}

void main() {
  testWidgets('Muestra opciones "Ver detalle" y "Editar" cuando la solicitud está PENDING', (tester) async {
    final reg = _createDummyRegistration(id: '1', status: 'PENDING');
    await tester.pumpWidget(_buildTestApp([reg]));
    await tester.pumpAndSettle();

    // Verificamos que se muestra el botón de 3 puntitos
    final moreButton = find.byIcon(Icons.more_vert);
    expect(moreButton, findsOneWidget);

    // Abrimos el menú de opciones
    await tester.tap(moreButton);
    await tester.pumpAndSettle();

    expect(find.text('Ver detalle'), findsOneWidget);
    expect(find.text('Editar'), findsOneWidget);
    expect(find.text('Aceptar reasignación'), findsNothing);

    // Seleccionar opción Editar navega a EditInscriptionPage
    await tester.tap(find.text('Editar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Editar Inscripción'), findsOneWidget);
  });

  testWidgets('Muestra opciones "Ver detalle" y "Editar" cuando la solicitud está OBSERVED', (tester) async {
    final reg = _createDummyRegistration(id: '2', status: 'OBSERVED');
    await tester.pumpWidget(_buildTestApp([reg]));
    await tester.pumpAndSettle();

    final moreButton = find.byIcon(Icons.more_vert);
    expect(moreButton, findsOneWidget);

    await tester.tap(moreButton);
    await tester.pumpAndSettle();

    expect(find.text('Ver detalle'), findsOneWidget);
    expect(find.text('Editar'), findsOneWidget);
    expect(find.text('Aceptar reasignación'), findsNothing);
  });

  testWidgets('Muestra opciones "Ver detalle" y "Aceptar reasignación" cuando está REASSIGNED', (tester) async {
    final reg = _createDummyRegistration(id: '3', status: 'REASSIGNED');
    await tester.pumpWidget(_buildTestApp([reg]));
    await tester.pumpAndSettle();

    final moreButton = find.byIcon(Icons.more_vert);
    expect(moreButton, findsOneWidget);

    await tester.tap(moreButton);
    await tester.pumpAndSettle();

    expect(find.text('Ver detalle'), findsOneWidget);
    expect(find.text('Aceptar reasignación'), findsOneWidget);
    expect(find.text('Editar'), findsNothing);

    // Seleccionar opción Aceptar reasignación navega a la pantalla de propuesta
    await tester.tap(find.text('Aceptar reasignación'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Propuesta de Reasignación'), findsOneWidget);
  });

  testWidgets('Muestra opciones "Ver detalle" y "Aceptar reasignación" cuando está PROPOSED_REASSIGNMENT', (tester) async {
    final reg = _createDummyRegistration(id: '33', status: 'PROPOSED_REASSIGNMENT');
    await tester.pumpWidget(_buildTestApp([reg]));
    await tester.pumpAndSettle();

    final moreButton = find.byIcon(Icons.more_vert);
    expect(moreButton, findsOneWidget);

    await tester.tap(moreButton);
    await tester.pumpAndSettle();

    expect(find.text('Ver detalle'), findsOneWidget);
    expect(find.text('Aceptar reasignación'), findsOneWidget);
    expect(find.text('Editar'), findsNothing);

    // Seleccionar opción Aceptar reasignación navega a la pantalla de propuesta
    await tester.tap(find.text('Aceptar reasignación'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Propuesta de Reasignación'), findsOneWidget);
  });

  testWidgets('Muestra únicamente "Ver detalle" cuando la solicitud está APPROVED', (tester) async {
    final reg = _createDummyRegistration(id: '4', status: 'APPROVED');
    await tester.pumpWidget(_buildTestApp([reg]));
    await tester.pumpAndSettle();

    final moreButton = find.byIcon(Icons.more_vert);
    expect(moreButton, findsOneWidget);

    await tester.tap(moreButton);
    await tester.pumpAndSettle();

    expect(find.text('Ver detalle'), findsOneWidget);
    expect(find.text('Editar'), findsNothing);
    expect(find.text('Aceptar reasignación'), findsNothing);

    // Seleccionar opción Ver detalle navega a InscriptionDetailPage
    await tester.tap(find.text('Ver detalle'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Detalle de Inscripción'), findsOneWidget);
  });
}
