import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:inscripcion_eet31k00/config/routes/app_routes.dart';
import 'package:inscripcion_eet31k00/data/models/auth/auth_response_model.dart';
import 'package:inscripcion_eet31k00/data/models/auth/user_model.dart';
import 'package:inscripcion_eet31k00/data/models/student/student_response_model.dart';
import 'package:inscripcion_eet31k00/data/providers/auth_provider.dart';
import 'package:inscripcion_eet31k00/data/providers/notification_provider.dart';
import 'package:inscripcion_eet31k00/data/providers/student_provider.dart';
import 'package:inscripcion_eet31k00/presentation/pages/secretary/secretary_home_page.dart';
import 'package:inscripcion_eet31k00/presentation/pages/tutor_home_page.dart';
import 'package:inscripcion_eet31k00/presentation/widget/app_drawer.dart';

class _FakeAuthProvider extends AuthProvider {
  _FakeAuthProvider({required List<String> roles, String name = 'María', String lastname = 'Gómez', String email = 'maria@example.com'}) {
    currentUser = AuthResponseModel(
      token: 'fake-token',
      user: UserModel(
        id: 'user-1',
        name: name,
        lastname: lastname,
        email: email,
        roles: roles,
      ),
    );
  }
}

class _FakeStudentProvider extends StudentProvider {
  final List<StudentResponseModel> _items;

  _FakeStudentProvider([this._items = const []]);

  @override
  List<StudentResponseModel> get myStudents => _items;

  @override
  Future<void> fetchMyStudents(AuthProvider auth) async {}
}

class _FakeNotificationProvider extends NotificationProvider {
  @override
  int get unreadCount => 0;

  @override
  Future<void> fetchInbox(String token) async {}
}

Widget _wrapWithProviders({
  required AuthProvider auth,
  required StudentProvider student,
  required Widget child,
  Map<String, WidgetBuilder>? routes,
  String? initialRoute,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<AuthProvider>.value(value: auth),
      ChangeNotifierProvider<StudentProvider>.value(value: student),
      ChangeNotifierProvider<NotificationProvider>.value(
        value: _FakeNotificationProvider(),
      ),
    ],
    child: MaterialApp(
      initialRoute: initialRoute,
      routes: routes ?? const {},
      home: initialRoute == null ? child : null,
    ),
  );
}

void main() {
  testWidgets('TutorHomePage muestra nombre, email y alumnos a cargo para TUTOR',
      (tester) async {
    final auth = _FakeAuthProvider(roles: const ['ROLE_TUTOR']);
    final student = _FakeStudentProvider([
      StudentResponseModel(
        studentId: 's-1',
        studentDni: '45123456',
        studentCuil: '20-45123456-7',
        lastName: 'Gómez',
        firstName: 'Lucas',
        birthdate: DateTime(2012, 5, 10),
        gender: 'M',
      ),
    ]);

    await tester.pumpWidget(
      _wrapWithProviders(
        auth: auth,
        student: student,
        child: const TutorHomePage(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('¡Hola, María!'), findsOneWidget);
    expect(find.text('María Gómez'), findsOneWidget);
    expect(find.text('maria@example.com'), findsOneWidget);
    expect(find.text('Alumnos a cargo'), findsOneWidget);
    expect(find.text('Lucas Gómez'), findsOneWidget);
    expect(find.text('DNI: 45123456'), findsOneWidget);
    expect(
      find.text('Funcionalidades limitadas en la app móvil'),
      findsNothing,
    );
  });

  testWidgets(
      'TutorHomePage muestra aviso de funcionalidades limitadas para rol ADMINISTRATIVO',
      (tester) async {
    final auth = _FakeAuthProvider(
      roles: const ['ROLE_ADMINISTRATIVO'],
      name: 'Carlos',
      lastname: 'Ruiz',
      email: 'carlos@eet3100.edu.ar',
    );
    final student = _FakeStudentProvider();

    await tester.pumpWidget(
      _wrapWithProviders(
        auth: auth,
        student: student,
        child: const TutorHomePage(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('¡Hola, Carlos!'), findsOneWidget);
    expect(find.text('carlos@eet3100.edu.ar'), findsOneWidget);
    expect(
      find.text('Funcionalidades limitadas en la app móvil'),
      findsOneWidget,
    );
    expect(find.textContaining('panel web'), findsOneWidget);
    expect(find.text('Alumnos a cargo'), findsNothing);
  });

  testWidgets(
      'SecretaryHomePage muestra email y aviso de panel web para ADMINISTRADOR',
      (tester) async {
    final auth = _FakeAuthProvider(
      roles: const ['ROLE_ADMINISTRADOR'],
      name: 'Ana',
      lastname: 'López',
      email: 'ana@eet3100.edu.ar',
    );
    final student = _FakeStudentProvider();

    await tester.pumpWidget(
      _wrapWithProviders(
        auth: auth,
        student: student,
        child: const SecretaryHomePage(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hola, Ana López'), findsOneWidget);
    expect(find.text('ana@eet3100.edu.ar'), findsOneWidget);
    expect(
      find.text('Funcionalidades limitadas en la app móvil'),
      findsOneWidget,
    );
    expect(find.textContaining('panel web'), findsOneWidget);
  });

  testWidgets('AppDrawer Inicio navega a /tutor desde otra ruta para TUTOR',
      (tester) async {
    final auth = _FakeAuthProvider(roles: const ['ROLE_TUTOR']);
    final student = _FakeStudentProvider();

    await tester.pumpWidget(
      _wrapWithProviders(
        auth: auth,
        student: student,
        initialRoute: AppRoutes.profile,
        routes: {
          AppRoutes.profile: (_) => Scaffold(
                appBar: AppBar(title: const Text('Perfil')),
                drawer: const AppDrawer(),
                body: const Text('Pantalla Perfil'),
              ),
          AppRoutes.tutor: (_) => const TutorHomePage(),
          AppRoutes.secretary: (_) => const SecretaryHomePage(),
        },
        child: const SizedBox.shrink(),
      ),
    );
    await tester.pumpAndSettle();

    // Abrir drawer
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();

    // Tocar Inicio
    await tester.tap(find.text('Inicio'));
    await tester.pumpAndSettle();

    expect(find.text('¡Hola, María!'), findsOneWidget);
    expect(find.text('Pantalla Perfil'), findsNothing);
  });

  testWidgets(
      'AppDrawer Inicio navega a /secretary desde otra ruta para ADMINISTRADOR',
      (tester) async {
    final auth = _FakeAuthProvider(
      roles: const ['ROLE_ADMINISTRADOR'],
      name: 'Ana',
      lastname: 'López',
      email: 'ana@eet3100.edu.ar',
    );
    final student = _FakeStudentProvider();

    await tester.pumpWidget(
      _wrapWithProviders(
        auth: auth,
        student: student,
        initialRoute: AppRoutes.profile,
        routes: {
          AppRoutes.profile: (_) => Scaffold(
                appBar: AppBar(title: const Text('Perfil')),
                drawer: const AppDrawer(),
                body: const Text('Pantalla Perfil'),
              ),
          AppRoutes.tutor: (_) => const TutorHomePage(),
          AppRoutes.secretary: (_) => const SecretaryHomePage(),
        },
        child: const SizedBox.shrink(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Inicio'));
    await tester.pumpAndSettle();

    expect(find.text('Hola, Ana López'), findsOneWidget);
    expect(find.text('Pantalla Perfil'), findsNothing);
  });
}
