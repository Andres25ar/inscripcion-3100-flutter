import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/providers/auth_provider.dart';
import '../../data/providers/student_provider.dart';
import '../../config/routes/app_routes.dart';
import '../widget/app_drawer.dart';
import '../widget/custom_appbar.dart'; // Tu AppBar reutilizable
import '../../config/theme/app_theme.dart';
import 'edit_student_page.dart';

class StudentsPage extends StatefulWidget {
  const StudentsPage({super.key});

  @override
  State<StudentsPage> createState() => _StudentsPageState();
}

class _StudentsPageState extends State<StudentsPage> {
  @override
  void initState() {
    super.initState();
    // Pedimos los datos al backend ni bien se construye la pantalla
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      context.read<StudentProvider>().fetchMyStudents(auth);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(), // Agregamos el Drawer aquí también
      appBar: const CustomAppBar(title: 'Mis Alumnos'),
      body: Consumer<StudentProvider>(
        builder: (context, studentProvider, child) {

          // 1. Cargando
          if (studentProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          // 2. Error
          if (studentProvider.errorMessage != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, color: Colors.red, size: 60),
                    const SizedBox(height: 16),
                    Text(
                      studentProvider.errorMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () {
                        final auth = context.read<AuthProvider>();
                        studentProvider.fetchMyStudents(auth);
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Reintentar'),
                    )
                  ],
                ),
              ),
            );
          }

          // 3. Lista Vacía
          if (studentProvider.myStudents.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.group_add_outlined, size: 80, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  Text(
                    'Aún no tienes alumnos a cargo.\n¡Agrega uno para comenzar!',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                  ),
                ],
              ),
            );
          }

          // 4. Lista de Alumnos
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: studentProvider.myStudents.length,
            itemBuilder: (context, index) {
              final student = studentProvider.myStudents[index];
              return Card(
                elevation: 3,
                margin: const EdgeInsets.only(bottom: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  leading: const CircleAvatar(
                    backgroundColor: AppTheme.primaryColor,
                    radius: 25,
                    child: Icon(Icons.person, color: Colors.white, size: 30),
                  ),
                  title: Text(
                    '${student.firstName} ${student.lastName}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4.0),
                    child: Text('DNI: ${student.studentDni}'),
                  ),
                  trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                  onTap: () {
                    // 👉 Abre la vista de edición pasándole el alumno seleccionado
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EditStudentPage(student: student),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF041E88), // Tu color azul oscuro
        elevation: 15,
        onPressed: () {
          Navigator.pushNamed(context, AppRoutes.addStudent);
        },
        child: const Icon(Icons.person_add, color: Colors.white, size: 28), // Un poco más grande para que destaque
      ),
    );
  }
}