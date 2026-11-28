import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:inscripcion_eet31k00/data/providers/auth_provider.dart';
import 'package:inscripcion_eet31k00/presentation/pages/verify_email_page.dart';

void main() {
  testWidgets('muestra error al ingresar un código inválido', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AuthProvider(),
        child: const MaterialApp(home: VerifyEmailPage()),
      ),
    );
    await tester.pumpAndSettle();

    // Ingresar un código que no tiene 5 dígitos.
    await tester.enterText(find.byType(TextFormField), '12');
    await tester.tap(find.text('VERIFICAR'));
    await tester.pump();

    expect(find.text('El código debe tener 5 dígitos'), findsOneWidget);
  });
}
