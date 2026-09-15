import 'package:flutter/material.dart';

import 'package:inscripcion_eet31k00/config/routes/app_routes.dart';
import 'package:inscripcion_eet31k00/config/theme/app_theme.dart';
import 'package:provider/provider.dart';

// Providers generales
import 'data/providers/auth_provider.dart';
import 'data/providers/user_provider.dart';

// Providers del Tutor
import 'data/providers/course_provider.dart';
import 'data/providers/registration_provider.dart';
import 'data/providers/student_provider.dart';

// Providers de Administración (Secretario / Admin)
import 'data/providers/registration_admin_provider.dart';
import 'data/providers/course_admin_provider.dart';
import 'data/providers/user_admin_provider.dart';
import 'data/providers/notification_provider.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => CourseProvider()),
        ChangeNotifierProvider(create: (_) => StudentProvider()),
        ChangeNotifierProvider(create: (_) => RegistrationProvider()),

        // Capa Administrativa
        ChangeNotifierProvider(create: (_) => RegistrationAdminProvider()),
        ChangeNotifierProvider(create: (_) => CourseAdminProvider()),
        ChangeNotifierProvider(create: (_) => UserAdminProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'App Remoto',
        theme: AppTheme.lightTheme,
        initialRoute: AppRoutes.welcome,
        routes: AppRoutes.routes,
      ),
    );
  }
}