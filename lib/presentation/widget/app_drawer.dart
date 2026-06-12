import 'package:flutter/material.dart';
import 'package:provider/provider.dart';


import '../../Data/providers/auth_provider.dart';
import '../../config/routes/app_routes.dart';

class AppDrawer extends StatelessWidget {

  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {

    final authProvider =
    context.watch<AuthProvider>();

    final user = authProvider.user;

    return Drawer(

      child: Column(

        children: [

          UserAccountsDrawerHeader(

            currentAccountPicture:
            CircleAvatar(

              backgroundImage:
              user?.image != null
                  ? NetworkImage(
                user!.image!,
              )
                  : null,

              child: user?.image == null
                  ? const Icon(
                Icons.person,
              )
                  : null,
            ),

            accountName: Text(
              '${user?.name ?? ''} ${user?.lastname ?? ''}',
            ),

            accountEmail: Text(
              user?.email ?? '',
            ),
          ),

          ListTile(

            leading:
            const Icon(Icons.home),

            title: const Text(
              'Inicio',
            ),

            onTap: () {

              Navigator.pop(
                context,
              );
            },
          ),

          ListTile(

            leading:
            const Icon(Icons.person),

            title: const Text(
              'Mi Perfil',
            ),

            onTap: () {

              Navigator.pushNamed(
                context,
                AppRoutes.profile,
              );
            },
          ),

          const Spacer(),

          const Divider(),

          ListTile(

            leading: const Icon(
              Icons.logout,
              color: Colors.red,
            ),

            title: const Text(
              'Cerrar sesión',
            ),

            onTap: () async {

              final confirm =
              await showDialog<bool>(

                context: context,

                builder: (_) {

                  return AlertDialog(

                    title: const Text(
                      'Cerrar sesión',
                    ),

                    content: const Text(
                      '¿Desea salir?',
                    ),

                    actions: [

                      TextButton(

                        onPressed: () {

                          Navigator.pop(
                            context,
                            false,
                          );
                        },

                        child: const Text(
                          'Cancelar',
                        ),
                      ),

                      ElevatedButton(

                        onPressed: () {

                          Navigator.pop(
                            context,
                            true,
                          );
                        },

                        child: const Text(
                          'Salir',
                        ),
                      ),
                    ],
                  );
                },
              );

              if (confirm == true) {

                authProvider.logout();

                if (!context.mounted) {
                  return;
                }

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
