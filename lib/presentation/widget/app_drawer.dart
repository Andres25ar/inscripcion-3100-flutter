import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/routes/app_routes.dart';
import '../../config/theme/app_theme.dart';
import '../../data/models/auth/role_resolver.dart';
import '../../data/providers/auth_provider.dart';
import '../../data/providers/notification_provider.dart';

class AppDrawer extends StatefulWidget {
  const AppDrawer({super.key});

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final token = context.read<AuthProvider>().token;
      if (token != null && token.isNotEmpty) {
        context.read<NotificationProvider>().fetchInbox(token);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final notificationProvider = context.watch<NotificationProvider>();
    final currentUser = authProvider.currentUser;
    final role = authProvider.role;
    final isTutor = role == roleTutor;
    final homeRoute = (role == roleAdministrativo || role == roleAdministrador)
        ? AppRoutes.secretary
        : AppRoutes.tutor;
    final unreadCount = notificationProvider.unreadCount;

    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: Text(
                (currentUser?.user.name ?? '').isNotEmpty
                    ? currentUser!.user.name.substring(0, 1).toUpperCase()
                    : 'U',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryColor,
                ),
              ),
            ),
            accountName: Text(
              '${currentUser?.user.name ?? ''} ${currentUser?.user.lastname ?? ''}',
            ),
            accountEmail: Text(currentUser?.user.email ?? ''),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                ListTile(
                  leading: const Icon(Icons.home),
                  title: const Text('Inicio'),
                  onTap: () {
                    final currentRoute = ModalRoute.of(context)?.settings.name;
                    Navigator.pop(context);
                    if (currentRoute != homeRoute) {
                      Navigator.pushNamedAndRemoveUntil(
                        context,
                        homeRoute,
                        (route) => false,
                      );
                    }
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.person),
                  title: const Text('Mi Perfil'),
                  onTap: () => Navigator.pushNamed(context, AppRoutes.profile),
                ),
                if (isTutor) ...[
                  ListTile(
                    leading: const Icon(Icons.notifications),
                    title: const Text('Notificaciones'),
                    trailing: unreadCount > 0
                        ? Badge(
                            label: Text('$unreadCount'),
                            backgroundColor: AppTheme.accentColor,
                            textColor: Colors.white,
                          )
                        : null,
                    onTap: () => Navigator.pushNamed(context, AppRoutes.notifications),
                  ),
                  ListTile(
                    leading: const Icon(Icons.people),
                    title: const Text('Hijos / Alumnos'),
                    onTap: () => Navigator.pushNamed(context, AppRoutes.students),
                  ),
                  ListTile(
                    leading: const Icon(Icons.check_circle),
                    title: const Text('Mis inscripciones'),
                    onTap: () => Navigator.pushNamed(context, AppRoutes.myInscriptions),
                  ),
                  ListTile(
                    leading: const Icon(Icons.assignment),
                    title: const Text('Nueva inscripción'),
                    onTap: () => Navigator.pushNamed(context, AppRoutes.newInscription),
                  ),
                ],
              ],
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Cerrar sesión'),
            onTap: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Cerrar sesión'),
                  content: const Text('¿Desea salir?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancelar'),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Salir'),
                    ),
                  ],
                ),
              );

              if (confirm == true) {
                await authProvider.logout();
                if (!context.mounted) return;
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  AppRoutes.login,
                  (_) => false,
                );
              }
            },
          ),
        ],
      ),
    );
  }
}
