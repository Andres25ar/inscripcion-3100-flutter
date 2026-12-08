import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../config/theme/app_theme.dart';
import '../../../data/models/course/course_response_model.dart';
import '../../../data/models/inscription/inscription_response_model.dart'; // Ajusta si el nombre es inscription_response_model
import '../../../data/providers/auth_provider.dart';
import '../../../data/services/registration_admin_service.dart';
import '../../widget/custom_appbar.dart';
import '../../widget/secretary/registration_card.dart';

class CourseDetailsPage extends StatefulWidget {
  final CourseResponseModel course;

  const CourseDetailsPage({super.key, required this.course});

  @override
  State<CourseDetailsPage> createState() => _CourseDetailsPageState();
}

class _CourseDetailsPageState extends State<CourseDetailsPage> {
  final RegistrationAdminService _registrationService = RegistrationAdminService();
  late Future<List<InscriptionResponseModel>> _registrationsFuture;

  @override
  void initState() {
    super.initState();
    final token = context.read<AuthProvider>().token ?? '';
    _registrationsFuture = _registrationService.getRegistrationsByCourse(token, widget.course.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: widget.course.displayName),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            color: AppTheme.primaryColor.withOpacity(0.1),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ciclo Lectivo: ${widget.course.year}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text('Turno: ${widget.course.formattedShift}'),
                Text('Capacidad Máxima: ${widget.course.maxCapacity}'),
                Text('Lugares Disponibles: ${widget.course.availablePlaces}'),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'Alumnos Asignados/Postulados',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<InscriptionResponseModel>>(
              future: _registrationsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                    child: Text('No hay alumnos registrados en este curso aún.'),
                  );
                }

                final registrations = snapshot.data!;

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: registrations.length,
                  itemBuilder: (context, index) {
                    final reg = registrations[index];
                    return RegistrationCard(
                      registrationId: reg.registrationId,
                      studentFullName: '${reg.student.firstName} ${reg.student.lastName}',
                      studentDni: reg.student.studentDni.toString(),
                      institutionOfOrigin: reg.institutionOfOrigin ?? 'No especificado',
                      status: reg.status,
                      onApprove: () {},
                      onReject: () {},
                      onReassign: () {},
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}