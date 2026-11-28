import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:inscripcion_eet31k00/data/models/course/course_response_model.dart';
import 'package:inscripcion_eet31k00/data/models/inscription/inscription_detail_response_model.dart';
import 'package:inscripcion_eet31k00/data/models/student/student_response_model.dart';
import 'package:inscripcion_eet31k00/data/providers/auth_provider.dart';
import 'package:inscripcion_eet31k00/data/providers/registration_provider.dart';
import 'package:inscripcion_eet31k00/presentation/pages/reassignment_proposal_page.dart';

class FakeAuthProvider extends AuthProvider {
  @override
  String? get token => 'test_token';
}

class FakeRegistrationProvider extends RegistrationProvider {
  bool fetchDetailCalled = false;
  bool? lastReplyAccept;
  String? lastRepliedRegistrationId;

  FakeRegistrationProvider({
    InscriptionDetailResponseModel? initialDetail,
    bool initialLoading = false,
    String? initialError,
  }) {
    currentDetail = initialDetail;
    isLoadingDetail = initialLoading;
    detailErrorMessage = initialError;
  }

  @override
  Future<InscriptionDetailResponseModel?> fetchRegistrationDetail(
    String token,
    String id,
  ) async {
    fetchDetailCalled = true;
    return currentDetail;
  }

  @override
  Future<bool> replyReassignment({
    required String token,
    required String registrationId,
    required bool accept,
  }) async {
    lastReplyAccept = accept;
    lastRepliedRegistrationId = registrationId;
    return true;
  }
}

InscriptionDetailResponseModel _createDummyDetail({
  String status = 'PROPOSED_REASSIGNMENT',
  String? proposedDivision = '2',
  String? reassignmentReason = 'Falta de cupo en el turno solicitado',
  String? observations = 'Se propone turno tarde',
  String? pendingSubjects = 'Lengua y Literatura',
  String? missingDocumentation = 'Certificado médico actualizado',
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
    course: CourseResponseModel(
      id: 'course-original',
      year: 2026,
      studyYear: 2,
      division: '1',
      cycle: 'basic',
      shift: 'morning',
      maxCapacity: 30,
      currentCapacity: 30,
      availablePlaces: 0,
      status: 'active',
    ),
    proposedCourse: proposedDivision != null
        ? CourseResponseModel(
            id: 'course-propuesto',
            year: 2026,
            studyYear: 2,
            division: proposedDivision,
            cycle: 'basic',
            shift: 'afternoon',
            speciality: 'Informática',
            maxCapacity: 30,
            currentCapacity: 10,
            availablePlaces: 20,
            status: 'active',
          )
        : null,
    reassignmentReason: reassignmentReason,
    observations: observations,
    pendingSubjects: pendingSubjects,
    missingDocumentation: missingDocumentation,
  );
}

Widget _buildTestApp(
  Widget page, {
  required FakeRegistrationProvider regProvider,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<AuthProvider>(create: (_) => FakeAuthProvider()),
      ChangeNotifierProvider<RegistrationProvider>.value(value: regProvider),
    ],
    child: MaterialApp(
      home: page,
    ),
  );
}

void main() {
  testWidgets('Muestra indicador de carga mientras isLoadingDetail es true', (tester) async {
    final fakeProvider = FakeRegistrationProvider(initialLoading: true);
    await tester.pumpWidget(
      _buildTestApp(
        const ReassignmentProposalPage(registrationId: 'reg-1'),
        regProvider: fakeProvider,
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('Muestra error y botón de reintentar si falla la carga', (tester) async {
    final fakeProvider = FakeRegistrationProvider(
      initialError: 'Error 404: Inscripción no encontrada',
    );
    await tester.pumpWidget(
      _buildTestApp(
        const ReassignmentProposalPage(registrationId: 'reg-1'),
        regProvider: fakeProvider,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No se pudo cargar el detalle de la inscripción.'), findsOneWidget);
    expect(find.text('Error 404: Inscripción no encontrada'), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);
  });

  testWidgets('Renderiza datos del alumno, curso original, propuesto, motivo y observaciones', (tester) async {
    final detail = _createDummyDetail();
    final fakeProvider = FakeRegistrationProvider(initialDetail: detail);

    await tester.pumpWidget(
      _buildTestApp(
        const ReassignmentProposalPage(registrationId: 'reg-uuid-1'),
        regProvider: fakeProvider,
      ),
    );
    await tester.pumpAndSettle();

    // Título de la app bar
    expect(find.text('Propuesta de Reasignación'), findsOneWidget);

    // Alumno
    expect(find.text('Gómez'), findsOneWidget);
    expect(find.text('Lucas'), findsOneWidget);
    expect(find.text('20-40123456-9'), findsOneWidget);

    // Cursos
    expect(find.text('Curso Solicitado Originalmente'), findsOneWidget);
    expect(find.text('Nuevo Curso Propuesto'), findsOneWidget);
    expect(find.text('Mañana'), findsOneWidget);
    expect(find.text('Tarde'), findsOneWidget);
    expect(find.text('Informática'), findsOneWidget);

    // Motivo y observaciones
    expect(find.text('Falta de cupo en el turno solicitado'), findsOneWidget);
    expect(find.text('Se propone turno tarde'), findsOneWidget);
    expect(find.text('Lengua y Literatura'), findsOneWidget);
    expect(find.text('Certificado médico actualizado'), findsOneWidget);

    // Botones de acción
    expect(find.byKey(const Key('btn_accept_reassignment')), findsOneWidget);
    expect(find.byKey(const Key('btn_reject_reassignment')), findsOneWidget);
  });

  testWidgets('Aceptar reasignación muestra diálogo y ejecuta callback al confirmar', (tester) async {
    final detail = _createDummyDetail();
    final fakeProvider = FakeRegistrationProvider(initialDetail: detail);

    await tester.pumpWidget(
      _buildTestApp(
        const ReassignmentProposalPage(registrationId: 'reg-uuid-1'),
        regProvider: fakeProvider,
      ),
    );
    await tester.pumpAndSettle();

    // Clic en botón Aceptar
    final acceptBtn = find.byKey(const Key('btn_accept_reassignment'));
    await tester.ensureVisible(acceptBtn);
    await tester.pumpAndSettle();
    await tester.tap(acceptBtn);
    await tester.pumpAndSettle();

    // Se muestra el diálogo de confirmación
    expect(find.text('Aceptar reasignación'), findsOneWidget);
    expect(find.text('Confirmar y Aceptar'), findsOneWidget);

    // Clic en confirmar
    await tester.tap(find.text('Confirmar y Aceptar'));
    await tester.pumpAndSettle();

    expect(fakeProvider.lastReplyAccept, isTrue);
    expect(fakeProvider.lastRepliedRegistrationId, 'reg-uuid-1');
  });

  testWidgets('Rechazar reasignación muestra diálogo y ejecuta callback al confirmar', (tester) async {
    final detail = _createDummyDetail();
    final fakeProvider = FakeRegistrationProvider(initialDetail: detail);

    await tester.pumpWidget(
      _buildTestApp(
        const ReassignmentProposalPage(registrationId: 'reg-uuid-1'),
        regProvider: fakeProvider,
      ),
    );
    await tester.pumpAndSettle();

    // Clic en botón Rechazar
    final rejectBtn = find.byKey(const Key('btn_reject_reassignment'));
    await tester.ensureVisible(rejectBtn);
    await tester.pumpAndSettle();
    await tester.tap(rejectBtn);
    await tester.pumpAndSettle();

    // Se muestra el diálogo de confirmación
    expect(find.text('Rechazar reasignación'), findsOneWidget);
    expect(find.text('Confirmar Rechazo'), findsOneWidget);

    // Clic en confirmar
    await tester.tap(find.text('Confirmar Rechazo'));
    await tester.pumpAndSettle();

    expect(fakeProvider.lastReplyAccept, isFalse);
    expect(fakeProvider.lastRepliedRegistrationId, 'reg-uuid-1');
  });

  testWidgets('Muestra banner informativo y oculta botones si no está pendiente de reasignación', (tester) async {
    final detail = _createDummyDetail(status: 'APPROVED');
    final fakeProvider = FakeRegistrationProvider(initialDetail: detail);

    await tester.pumpWidget(
      _buildTestApp(
        const ReassignmentProposalPage(registrationId: 'reg-uuid-1'),
        regProvider: fakeProvider,
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Esta solicitud ya no se encuentra pendiente de reasignación (Estado actual: APPROVED).'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('btn_accept_reassignment')), findsNothing);
    expect(find.byKey(const Key('btn_reject_reassignment')), findsNothing);
  });
}
