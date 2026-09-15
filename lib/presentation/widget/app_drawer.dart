import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/providers/auth_provider.dart';
import '../../config/routes/app_routes.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final currentUser = authProvider.currentUser;

    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              //mostramos la inicial del nombre como avatar o foto de perfil por ahora
              child: Text(
                currentUser?.firstName.isNotEmpty == true
                    ? currentUser!.firstName.substring(0, 1).toUpperCase()
                    : 'U',
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF041E88)),
              ),
            ),
            accountName: Text('${currentUser?.firstName ?? ''} ${currentUser?.lastName ?? ''}'),
            accountEmail: Text(currentUser?.email ?? ''),
          ),

          // Opciones principales
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text('Inicio'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('Mi Perfil'),
            onTap: () => Navigator.pushNamed(context, AppRoutes.profile),
          ),
          ListTile(
            leading: const Icon(Icons.people),
            title: const Text('Hijos / Alumnos'),
            onTap: () => Navigator.pushNamed(context, AppRoutes.students),
          ),
          ListTile(
            leading: const Icon(Icons.check_circle),
            title: const Text('Mis inscripciones'),
            onTap: () => Navigator.pushNamed(context, AppRoutes.myInscriptions), // 👈
          ),
          ListTile(
            leading: const Icon(Icons.assignment),
            title: const Text('Nueva inscripción'),
            onTap: () => Navigator.pushNamed(context, AppRoutes.newInscription),
          ),
          const Spacer(),
          const Divider(),

          //logout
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
                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
                    ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Salir')),
                  ],
                ),
              );

              if (confirm == true) {
                authProvider.logout();
                if (!context.mounted) return;
                Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (_) => false);
              }
            },
          ),
        ],
      ),
    );
  }
}