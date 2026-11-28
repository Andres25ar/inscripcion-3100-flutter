import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/routes/app_routes.dart';
import '../../config/theme/app_theme.dart';
import '../../data/models/auth/role_resolver.dart';
import '../../data/providers/auth_provider.dart';
import '../widget/app_drawer.dart';
import '../widget/custom_appbar.dart';
import '../widget/custom_button.dart';
import '../widget/custom_textfield.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.currentUser?.user;
    final isTutor = authProvider.role == roleTutor;

    return Scaffold(
      drawer: const AppDrawer(),
      appBar: const CustomAppBar(title: 'Mi Perfil'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 55,
              backgroundColor: AppTheme.primaryColor,
              child: Icon(Icons.person, size: 60, color: Colors.white),
            ),
            const SizedBox(height: 30),
            CustomTextField(
              controller: TextEditingController(text: user?.name),
              label: 'Nombre',
              icon: Icons.person,
              enabled: false,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: TextEditingController(text: user?.lastname),
              label: 'Apellido',
              icon: Icons.badge,
              enabled: false,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: TextEditingController(text: user?.email),
              label: 'Email',
              icon: Icons.email,
              enabled: false,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: TextEditingController(text: user?.userPhone ?? ''),
              label: 'Teléfono',
              icon: Icons.phone,
              enabled: false,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: TextEditingController(text: authProvider.role ?? ''),
              label: 'Rol',
              icon: Icons.verified_user,
              enabled: false,
            ),
            if (isTutor) ...[
              const SizedBox(height: 30),
              CustomButton(
                text: 'COMPLETAR PERFIL',
                onPressed: () =>
                    Navigator.pushNamed(context, AppRoutes.completeProfile),
              ),
            ],
            const SizedBox(height: 16),
            CustomButton(
              text: 'SOLICITAR CAMBIO DE ROL',
              onPressed: () =>
                  Navigator.pushNamed(context, AppRoutes.roleRequest),
            ),
          ],
        ),
      ),
    );
  }
}
