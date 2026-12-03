import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/routes/app_routes.dart';
import '../../config/theme/app_theme.dart';
import '../../data/models/auth/role_resolver.dart';
import '../../data/providers/auth_provider.dart';
import '../../data/providers/student_provider.dart';
import '../widget/app_drawer.dart';
import '../widget/custom_appbar.dart';

class TutorHomePage extends StatefulWidget {
  const TutorHomePage({super.key});

  @override
  State<TutorHomePage> createState() => _TutorHomePageState();
}

class _TutorHomePageState extends State<TutorHomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final auth = context.read<AuthProvider>();
      if (auth.role == roleTutor && (auth.token?.isNotEmpty ?? false)) {
        context.read<StudentProvider>().fetchMyStudents(auth);
      }
    });
  }

  Future<void> _refreshStudents() async {
    final auth = context.read<AuthProvider>();
    if (auth.role == roleTutor && (auth.token?.isNotEmpty ?? false)) {
      await context.read<StudentProvider>().fetchMyStudents(auth);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.currentUser?.user;
    final role = authProvider.role;
    final isTutor = role == roleTutor;

    final firstName = user?.name.trim() ?? '';
    final lastName = user?.lastname.trim() ?? '';
    final fullName = '$firstName $lastName'.trim();
    final displayName = fullName.isNotEmpty ? fullName : 'Usuario';
    final email = user?.email.trim() ?? '';
    final initial = firstName.isNotEmpty ? firstName[0].toUpperCase() : 'U';

    return Scaffold(
      drawer: const AppDrawer(),
      appBar: const CustomAppBar(title: 'EET N° 3100'),
      body: RefreshIndicator(
        onRefresh: _refreshStudents,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _WelcomeHeaderCard(
                initial: initial,
                greetingName: firstName.isNotEmpty ? firstName : displayName,
                fullName: displayName,
                email: email,
              ),
              const SizedBox(height: 16),
              if (!isTutor) ...[
                const _LimitedRoleNoticeCard(),
                const SizedBox(height: 16),
              ],
              if (isTutor) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Alumnos a cargo',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontSize: 20,
                          ),
                    ),
                    TextButton.icon(
                      onPressed: () => Navigator.pushNamed(context, AppRoutes.students),
                      icon: const Icon(Icons.open_in_new, size: 18),
                      label: const Text('Ver todos'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Consumer<StudentProvider>(
                  builder: (context, studentProvider, _) {
                    if (studentProvider.isLoading) {
                      return const Card(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: Center(child: CircularProgressIndicator()),
                        ),
                      );
                    }

                    if (studentProvider.errorMessage != null) {
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            children: [
                              const Icon(
                                Icons.error_outline,
                                color: AppTheme.accentColor,
                                size: 36,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                studentProvider.errorMessage!,
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 12),
                              OutlinedButton.icon(
                                onPressed: _refreshStudents,
                                icon: const Icon(Icons.refresh),
                                label: const Text('Reintentar'),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    final students = studentProvider.myStudents;
                    if (students.isEmpty) {
                      return Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const Icon(
                                Icons.group_add_outlined,
                                size: 42,
                                color: AppTheme.primaryColor,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'Aún no tienes alumnos registrados a tu cargo.',
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                              const SizedBox(height: 12),
                              ElevatedButton.icon(
                                onPressed: () => Navigator.pushNamed(
                                  context,
                                  AppRoutes.addStudent,
                                ),
                                icon: const Icon(Icons.person_add),
                                label: const Text('Registrar alumno'),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return Column(
                      children: students.map((student) {
                        final studentName =
                            '${student.firstName} ${student.lastName}'.trim();
                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor:
                                  AppTheme.primaryColor.withValues(alpha: 0.12),
                              child: const Icon(
                                Icons.school,
                                color: AppTheme.primaryColor,
                              ),
                            ),
                            title: Text(
                              studentName.isNotEmpty ? studentName : 'Alumno',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textMain,
                              ),
                            ),
                            subtitle: Text('DNI: ${student.studentDni}'),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => Navigator.pushNamed(
                              context,
                              AppRoutes.students,
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _WelcomeHeaderCard extends StatelessWidget {
  final String initial;
  final String greetingName;
  final String fullName;
  final String email;

  const _WelcomeHeaderCard({
    required this.initial,
    required this.greetingName,
    required this.fullName,
    required this.email,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: AppTheme.surfaceColor,
                child: Text(
                  initial,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '¡Hola, $greetingName!',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.surfaceColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      fullName,
                      style: TextStyle(
                        fontSize: 15,
                        color: AppTheme.surfaceColor.withValues(alpha: 0.9),
                      ),
                    ),
                    if (email.isNotEmpty)
                      Text(
                        email,
                        style: TextStyle(
                          fontSize: 13,
                          color: AppTheme.surfaceColor.withValues(alpha: 0.8),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Bienvenido/a a la EET N° 3100 "República de la India". '
            'Desde aquí podés gestionar tus alumnos e inscripciones para el ciclo lectivo vigente y próximos ciclos.',
            style: TextStyle(
              fontSize: 14,
              height: 1.4,
              color: AppTheme.surfaceColor.withValues(alpha: 0.92),
            ),
          ),
        ],
      ),
    );
  }
}

class _LimitedRoleNoticeCard extends StatelessWidget {
  const _LimitedRoleNoticeCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: AppTheme.accentColor.withValues(alpha: 0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppTheme.accentColor, width: 1.2),
      ),
      child: const Padding(
        padding: EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline, color: AppTheme.accentColor, size: 28),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Funcionalidades limitadas en la app móvil',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textMain,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Las funcionalidades para los roles Administrativo y Administrador '
                    'en la aplicación móvil están limitadas. Para una gestión completa, '
                    'te recomendamos acceder al panel web.',
                    style: TextStyle(
                      fontSize: 13.5,
                      height: 1.35,
                      color: AppTheme.textMain,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
