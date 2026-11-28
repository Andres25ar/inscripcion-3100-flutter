import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../config/theme/app_theme.dart';
import '../../../data/models/auth/role_resolver.dart';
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
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.currentUser?.user;
    final fullName = '${user?.name ?? ''} ${user?.lastname ?? ''}'.trim();
    final displayName = fullName.isNotEmpty ? fullName : 'Personal';
    final email = user?.email.trim() ?? '';

    return Scaffold(
      appBar: const CustomAppBar(title: 'Panel de Control'),
      drawer: const AppDrawer(),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hola, $displayName',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            if (email.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                email,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
            const SizedBox(height: 16),
            Card(
              elevation: 0,
              color: AppTheme.accentColor.withValues(alpha: 0.1),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: AppTheme.accentColor, width: 1.2),
              ),
              child: const Padding(
                padding: EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: AppTheme.accentColor,
                      size: 26,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Funcionalidades limitadas en la app móvil',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textMain,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Las funcionalidades para los roles Administrativo y '
                            'Administrador en la aplicación móvil están limitadas. '
                            'Es mejor acceder al panel web.',
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.35,
                              color: AppTheme.textMain,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '¿Qué deseas gestionar hoy?',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 16),
            ),
            const SizedBox(height: 16),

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
                  if (authProvider.role == roleAdministrador)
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