import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../config/theme/app_theme.dart';
import '../../../data/providers/auth_provider.dart';
import '../../widget/app_drawer.dart';
import '../../widget/custom_appbar.dart';
import '../../widget/dashboar_card.dart';
// Importa las rutas de las siguientes pantallas (ajusta los nombres según tu app_routes)
import 'manage_courses_page.dart';
import 'pending_registrations_page.dart';
import 'notifications_page.dart';
import 'staff_page.dart';

class SecretaryHomePage extends StatelessWidget {
  const SecretaryHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;

    return Scaffold(
      appBar: const CustomAppBar(title: 'Panel de Control'),
      drawer: const AppDrawer(),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hola, ${user?.firstName ?? 'Secretario'}',
              style: AppTheme.lightTheme.textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            const Text(
              '¿Qué deseas gestionar hoy?',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 30),

            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: [
                  DashboardCard(
                    title: 'Inscripciones',
                    subtitle: 'Pendientes de revisión',
                    icon: Icons.assignment_ind,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const PendingRegistrationsPage()),
                      );
                    },
                  ),
                  DashboardCard(
                    title: 'Ciclo y Cursos',
                    subtitle: 'Gestión académica',
                    icon: Icons.school,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ManageCoursesPage()),
                      );
                    },
                  ),
                  DashboardCard(
                    title: 'Notificaciones',
                    subtitle: 'Avisos a tutores',
                    icon: Icons.notifications_active,
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsPage()));
                    },
                  ),
                  // Mostrar solo si el rol incluye Administrador
                  if (context.read<AuthProvider>().role == 'ADMINISTRADOR')
                    DashboardCard(
                      title: 'Personal',
                      subtitle: 'Roles y docentes',
                      icon: Icons.manage_accounts,
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const StaffPage()));
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}