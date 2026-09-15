import 'package:flutter/material.dart';
import 'package:inscripcion_eet31k00/presentation/pages/secretary/notifications_page.dart';

import '../../presentation/pages/add_student_page.dart';
import '../../presentation/pages/login_page.dart';
import '../../presentation/pages/my_inscriptions_page.dart';
import '../../presentation/pages/new_inscription_page.dart';
import '../../presentation/pages/profile_page.dart';
import '../../presentation/pages/register_page.dart';
import '../../presentation/pages/secretary/staff_page.dart';
import '../../presentation/pages/welcome_page.dart';
import '../../presentation/pages/student_page.dart';
import '../../presentation/pages/tutor_home_page.dart';
import '../../presentation/pages/secretary/secretary_home_page.dart';

class AppRoutes {
  static const String welcome = '/welcome';
  static const String tutor = '/tutor';
  static const String secretary = '/secretary';
  static const String login = '/login';
  static const String register = '/register';
  static const String students = '/students';
  static const String addStudent = '/student/add';
  static const String newInscription = '/inscription/new';
  static const String profile = '/profile';
  static const String myInscriptions = '/inscriptions';
  static const String notifications = '/notifications';
  static const String staff = '/staff';

  static Map<String, WidgetBuilder> routes = {
    welcome: (_) => const WelcomeScreen(),
    tutor: (_) => const TutorHomePage(),
    secretary: (_) => const SecretaryHomePage(),
    students: (_) => const StudentsPage(),
    addStudent: (_) => const AddStudentPage(),
    newInscription: (_) => const NewInscriptionPage(),
    login: (_) => const LoginPage(),
    register: (_) => const RegisterPage(),
    profile: (_) => const ProfilePage(),
    myInscriptions: (_) => const MyInscriptionsPage(),
    notifications: (_) => const NotificationsPage(),
    staff: (_) => const StaffPage(),
  };
}