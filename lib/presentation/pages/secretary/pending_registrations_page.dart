import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../config/theme/app_theme.dart';
import '../../../core/services/toast_service.dart';
import '../../../data/models/inscription/inscription_response_model.dart';
import '../../../data/models/course/course_response_model.dart';
import '../../../data/providers/auth_provider.dart';
import '../../../data/providers/course_provider.dart';
import '../../../data/providers/registration_admin_provider.dart';
import '../../widget/custom_appbar.dart';
import '../../widget/secretary/registration_card.dart'; // Ajusta la ruta a donde guardaste la tarjeta

class PendingRegistrationsPage extends StatefulWidget {
  const PendingRegistrationsPage({super.key});

  @override
  State<PendingRegistrationsPage> createState() => _PendingRegistrationsPageState();
}

class _PendingRegistrationsPageState extends State<PendingRegistrationsPage> {

  @override
  void initState() {
    super.initState();
    // Cargamos las inscripciones pendientes y los cursos disponibles al abrir la pantalla
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      context.read<RegistrationAdminProvider>().fetchPendingRegistrations(auth);
      // Asumimos que quieres cargar los cursos del año actual (ej: 2026) para posibles reasignaciones
      context.read<CourseProvider>().fetchAvailableCourses(auth, 2026);
    });
  }

  // --- MÉTODOS DE ACCIÓN ---

  Future<void> _handleApprove(InscriptionResponseModel reg) async {
    final auth = context.read<AuthProvider>();
    final success = await context.read<RegistrationAdminProvider>().approveRegistration(auth, reg.registrationId);

    if (success && mounted) {
      ToastService.success('Inscripción de ${reg.student.firstName} aprobada');
    } else if (mounted) {
      final error = context.read<RegistrationAdminProvider>().errorMessage;
      ToastService.error('Error al aprobar: $error');
    }
  }

  Future<void> _handleReject(InscriptionResponseModel reg) async {
    // Es buena práctica pedir confirmación antes de rechazar
    final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Confirmar Rechazo'),
          content: Text('¿Está seguro que desea rechazar la inscripción de ${reg.student.firstName} ${reg.student.lastName}?'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Rechazar', style: TextStyle(color: Colors.white)),
            ),
          ],
        )
    );

    if (confirm != true || !mounted) return;

    final auth = context.read<AuthProvider>();
    final success = await context.read<RegistrationAdminProvider>().rejectRegistration(auth, reg.registrationId);

    if (success && mounted) {
      ToastService.success('Inscripción rechazada correctamente');
    } else if (mounted) {
      final error = context.read<RegistrationAdminProvider>().errorMessage;
      ToastService.error('Error al rechazar: $error');
    }
  }

  Future<void> _handleReassign(InscriptionResponseModel reg) async {
    final courses = context.read<CourseProvider>().availableCourses;

    if (courses.isEmpty) {
      ToastService.error('No hay cursos disponibles cargados para reasignar.');
      return;
    }

    CourseResponseModel? selectedCourse;

    // Mostramos un modal para que el secretario elija el nuevo curso
    final confirm = await showDialog<bool>(
        context: context,
        builder: (context) {
          return StatefulBuilder(
              builder: (context, setStateDialog) {
                return AlertDialog(
                  title: const Text('Proponer Reasignación'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Seleccione un nuevo curso para ${reg.student.firstName}:'),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<CourseResponseModel>(
                        decoration: const InputDecoration(
                          labelText: 'Nuevo Curso',
                          border: OutlineInputBorder(),
                        ),
                        value: selectedCourse,
                        items: courses.map((c) => DropdownMenuItem(
                            value: c,
                            child: Text(c.displayName)
                        )).toList(),
                        onChanged: (val) => setStateDialog(() => selectedCourse = val),
                      ),
                    ],
                  ),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
                    ElevatedButton(
                      onPressed: selectedCourse == null ? null : () => Navigator.pop(context, true),
                      child: const Text('Reasignar'),
                    ),
                  ],
                );
              }
          );
        }
    );

    if (confirm == true && selectedCourse != null && mounted) {
      final auth = context.read<AuthProvider>();
      final success = await context.read<RegistrationAdminProvider>()
          .proposeReassignment(auth, reg.registrationId, selectedCourse!.courseId);

      if (success && mounted) {
        ToastService.info('Se ha enviado la propuesta de reasignación al tutor.');
      } else if (mounted) {
        final error = context.read<RegistrationAdminProvider>().errorMessage;
        ToastService.error('Error al reasignar: $error');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Inscripciones Pendientes'),
      body: Consumer<RegistrationAdminProvider>(
        builder: (context, regProvider, child) {

          // 1. Estado de carga
          if (regProvider.isLoading && regProvider.pendingRequests.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          // 2. Estado de error
          if (regProvider.errorMessage != null && regProvider.pendingRequests.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 60),
                  const SizedBox(height: 16),
                  Text(regProvider.errorMessage!, textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      final auth = context.read<AuthProvider>();
                      regProvider.fetchPendingRegistrations(auth);
                    },
                    child: const Text('Reintentar'),
                  )
                ],
              ),
            );
          }

          // 3. Estado vacío (¡Todo al día!)
          if (regProvider.pendingRequests.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle_outline, size: 80, color: Colors.green.shade400),
                  const SizedBox(height: 16),
                  const Text(
                    '¡Excelente!\nNo hay inscripciones pendientes.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          // 4. Lista de solicitudes
          return RefreshIndicator(
            onRefresh: () async {
              final auth = context.read<AuthProvider>();
              await regProvider.fetchPendingRegistrations(auth);
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: regProvider.pendingRequests.length,
              itemBuilder: (context, index) {
                final reg = regProvider.pendingRequests[index];

                return RegistrationCard(
                  registrationId: reg.registrationId,
                  studentFullName: '${reg.student.firstName} ${reg.student.lastName}',
                  studentDni: reg.student.studentDni.toString(),
                  institutionOfOrigin: reg.institutionOfOrigin ?? 'No especificado',
                  status: reg.status,
                  onApprove: () => _handleApprove(reg),
                  onReject: () => _handleReject(reg),
                  onReassign: () => _handleReassign(reg),
                );
              },
            ),
          );
        },
      ),
    );
  }
}