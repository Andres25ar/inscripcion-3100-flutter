import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/providers/auth_provider.dart';
import '../widget/app_drawer.dart';
import '../widget/custom_appbar.dart';
import '../../config/theme/app_theme.dart';

class TutorHomePage extends StatelessWidget {
  const TutorHomePage({super.key});



  @override
  Widget build(BuildContext context) {

    final user = context.watch<AuthProvider>().currentUser;
    return Scaffold(
      drawer: const AppDrawer(), //  Drawer con tus opciones
      appBar: const CustomAppBar(title: 'ETT N°3100'),
      body: Padding(
        padding: const EdgeInsets.all(50),
        child: Column(

          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              '¡Bienvenido/a, Pedro Perez!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppTheme.textMain,
              ),
            ),
            SizedBox(height: 20),
            Text(
              'Gracias por elegirnos y confiar en la Escuela Secundaria Técnica N°3100 República de la India. '
                  'Este sistema está diseñado para acompañarte en tu inscripción al ciclo lectivo 2026.',
              style: TextStyle(
                fontSize: 19,
                color: Colors.black87,
              ),

            ),
          ],
        ),
      ),
    );
  }
}
