import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:inscripcion_eet31k00/presentation/pages/welcome_page.dart';

void main() {
  testWidgets('WelcomeScreen muestra los accesos principales', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: WelcomeScreen()));

    expect(find.text('¡Bienvenido!'), findsOneWidget);
    expect(find.text('Iniciar sesión'), findsOneWidget);
    expect(find.text('Registrarse'), findsOneWidget);
    expect(find.text('¿Olvidaste tu contraseña?'), findsOneWidget);
  });
}
