import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../config/routes/app_routes.dart';
import '../../config/theme/app_theme.dart';
import '../../data/providers/auth_provider.dart';
import '../../data/providers/registration_provider.dart';
import '../widget/app_drawer.dart';
import '../widget/custom_appbar.dart';

class MyInscriptionsPage extends StatefulWidget {
  const MyInscriptionsPage({super.key});

  @override
  State<MyInscriptionsPage> createState() => _MyInscriptionsPageState();
}

class _MyInscriptionsPageState extends State<MyInscriptionsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      context.read<RegistrationProvider>().fetchMyRegistrations(auth.token!);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(),
      appBar: const CustomAppBar(title: 'Mis Inscripciones'),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.primaryColor,
        onPressed: () {
          // 👉 Aquí llamamos al formulario de Nueva Inscripción
          Navigator.pushNamed(context, AppRoutes.newInscription);
        },
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Nueva Solicitud', style: TextStyle(color: Colors.white)),
      ),
      body: Consumer<RegistrationProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.myInscriptions.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.errorMessage != null) {
            return Center(child: Text('Error: ${provider.errorMessage}'));
          }

          if (provider.myInscriptions.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.assignment_outlined, size: 80, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  const Text('No tienes inscripciones registradas.'),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: provider.myInscriptions.length,
            itemBuilder: (context, index) {
              final reg = provider.myInscriptions[index];
              return Card(
                elevation: 3,
                margin: const EdgeInsets.only(bottom: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  title: Text(
                    '${reg.student.firstName} ${reg.student.lastName}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),
                      Text('Curso: ${reg.course.studyYear}° ${reg.course.division}° ${reg.course.shift}'),
                      Text('Fecha: ${DateFormat('dd/MM/yyyy').format(reg.registrationDate)}'),
                    ],
                  ),
                  trailing: _buildStatusChip(reg.status),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color color;
    String label;
    switch (status) {
      case 'APPROVED': color = Colors.green; label = 'Aprobada'; break;
      case 'REJECTED': color = Colors.red; label = 'Rechazada'; break;
      case 'REASSIGNED': color = Colors.blue; label = 'Reasignada'; break;
      default: color = Colors.orange; label = 'Pendiente'; break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
    );
  }
}