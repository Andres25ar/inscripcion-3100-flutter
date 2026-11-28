import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../config/theme/app_theme.dart';
import '../../../core/services/toast_service.dart';
import '../../../data/providers/auth_provider.dart';
import '../../../data/providers/course_provider.dart';
import '../../../data/providers/course_admin_provider.dart'; // El nuevo provider que creaste
import '../../widget/custom_appbar.dart';
// import '../../widget/secretary/course_card.dart'; // Asume que guardaste la CourseCard aquí

class ManageCoursesPage extends StatefulWidget {
  const ManageCoursesPage({super.key});

  @override
  State<ManageCoursesPage> createState() => _ManageCoursesPageState();
}

class _ManageCoursesPageState extends State<ManageCoursesPage> {
  int _selectedYear = DateTime.now().year; // Por defecto el año actual
  final List<int> _years = [2025, 2026, 2027]; // Años seleccionables

  @override
  void initState() {
    super.initState();
    _loadCourses();
  }

  void _loadCourses() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      context.read<CourseProvider>().fetchAvailableCourses(auth, _selectedYear);
    });
  }

  Future<void> _handleCloneYear() async {
    final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Clonar Ciclo Lectivo'),
          content: Text('¿Desea copiar todos los cursos del año $_selectedYear para el próximo ciclo?'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Sí, Clonar'),
            ),
          ],
        )
    );

    if (confirm != true || !mounted) return;

    final auth = context.read<AuthProvider>();
    final success = await context.read<CourseAdminProvider>().cloneYear(auth.token!, _selectedYear);

    if (success && mounted) {
      ToastService.success('Cursos clonados exitosamente para el nuevo año.');
      // Refrescamos la lista para ver si aparecen (cambiando al próximo año)
      setState(() => _selectedYear++);
      _loadCourses();
    } else if (mounted) {
      final error = context.read<CourseAdminProvider>().errorMessage;
      ToastService.error('Error al clonar: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Gestión Académica'),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.accentColor,
        onPressed: _handleCloneYear,
        icon: const Icon(Icons.copy, color: Colors.white),
        label: const Text('Clonar Ciclo', style: TextStyle(color: Colors.white)),
      ),
      body: Column(
        children: [
          // Selector de Año
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Ciclo Lectivo:',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                DropdownButton<int>(
                  value: _selectedYear,
                  items: _years.map((y) => DropdownMenuItem(
                      value: y, child: Text(y.toString())
                  )).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() => _selectedYear = val);
                      _loadCourses();
                    }
                  },
                ),
              ],
            ),
          ),

          // Lista de Cursos
          Expanded(
            child: Consumer<CourseProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (provider.availableCourses.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.school_outlined, size: 60, color: Colors.grey.shade400),
                        const SizedBox(height: 16),
                        const Text('No hay cursos cargados para este año.'),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: provider.availableCourses.length,
                  itemBuilder: (context, index) {
                    final course = provider.availableCourses[index];

                    // Si tienes el CourseCard implementado, úsalo. Aquí te dejo un ListTile estándar como fallback
                    return Card(
                      elevation: 2,
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        title: Text(course.displayName, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('Cupos: ${course.availablePlaces} / Inscriptos: ${course.pendingRequests}'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          // Navegar al detalle del curso para ver inscriptos (Se hará en el próximo paso)
                        },
                      ),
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