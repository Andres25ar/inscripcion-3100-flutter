import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/providers/auth_provider.dart';

import '../widget/custom_textfield.dart';




class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context
        .watch<AuthProvider>()
        .currentUser;

    //if (user == null) {
    //return Scaffold(
    //  appBar: AppBar(title: const Text('Mi Perfil')),
    //  body: const Center(child: CircularProgressIndicator()),
    //);


    return Scaffold(
      appBar: AppBar(title: const Text('Mi Perfil')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 55,
              backgroundColor: Color(0xFF041E88),
              child: Icon(Icons.person, size: 60, color: Colors.white),
            ),
            const SizedBox(height: 30),

            // --- Datos básicos ---
            CustomTextField(
              controller: TextEditingController(text: user?.firstName),
              label: 'Nombre',
              icon: Icons.person,
              enabled: false, // 👈 Solo lectura
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: TextEditingController(text: user?.lastName),
              label: 'Apellido',
              icon: Icons.badge,
              enabled: false,
            ),
            const SizedBox(height: 16),
            /* CustomTextField(
              controller: TextEditingController(text: user.email),
              label: 'Email',
              icon: Icons.email,
              enabled: false,
            ),*/
            const SizedBox(height: 16),
            CustomTextField(
              controller: TextEditingController(text: ''),
              label: 'Teléfono',
              icon: Icons.phone,
              enabled: false,
            ),

            const Divider(height: 40),

            // --- Datos del legajo ---
            CustomTextField(
              controller: TextEditingController(text: ''),
              label: 'DNI',
              icon: Icons.credit_card,
              enabled: false,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: TextEditingController(text: ''),
              label: 'CUIL',
              icon: Icons.numbers,
              enabled: false,
            ),
            const SizedBox(height: 16),
            /* CustomTextField(
              controller: TextEditingController(text: user.ocupation ?? 'Completar'),
              label: 'Ocupación',
              icon: Icons.work,
              enabled: false,
            ),*/
            const SizedBox(height: 16),
            /* CustomTextField(
              controller: TextEditingController(text: user.completedStudies ?? 'Completar'),
              label: 'Estudios Terminados',
              icon: Icons.school,
              enabled: false,
            ),*/
            const SizedBox(height: 16),
            /* CustomTextField(
              controller: TextEditingController(text: user.relationship ?? 'Completar'),
              label: 'Parentesco',
              icon: Icons.family_restroom,
              enabled: false,
            ),*/
            const SizedBox(height: 16),
            CustomTextField(
              controller: TextEditingController(
                  text: 'Completar'),
              label: 'Domicilio',
              icon: Icons.home,
              enabled: false,
            ),
            const SizedBox(height: 16),
            /*CustomTextField(
              controller: TextEditingController(text: user.emergencyPhone ?? 'Completar'),
              label: 'Teléfono de emergencia',
              icon: Icons.contact_phone,
              enabled: false,
            ),*/
          ],
        ),
      ),
    );

  }
}
