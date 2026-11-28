import 'package:flutter/material.dart';
import 'package:inscripcion_eet31k00/presentation/pages/notifications_page.dart';

import '../../presentation/pages/add_student_page.dart';
import '../../presentation/pages/edit_inscription_page.dart';
import '../../presentation/pages/forgot_password_page.dart';
import '../../presentation/pages/inscription_detail_page.dart';
import '../../presentation/pages/login_page.dart';
import '../../presentation/pages/my_inscriptions_page.dart';
import '../../presentation/pages/new_inscription_page.dart';
import '../../presentation/pages/complete_profile_page.dart';
import '../../presentation/pages/profile_page.dart';
import '../../presentation/pages/reassignment_proposal_page.dart';
import '../../presentation/pages/request_role_change_page.dart';
import '../../presentation/pages/register_page.dart';
import '../../presentation/pages/reset_password_page.dart';
import '../../presentation/pages/splash_page.dart';
import '../../presentation/pages/verify_email_page.dart';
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
  static const String splash = '/splash';
  static const String verifyEmail = '/verify-email';
  static const String forgotPassword = '/forgot-password';
  static const String resetPassword = '/reset-password';
  static const String students = '/students';
  static const String addStudent = '/student/add';
  static const String newInscription = '/inscription/new';
  static const String editInscription = '/inscription/edit';
  static const String inscriptionDetail = '/inscription/detail';
  static const String profile = '/profile';
  static const String completeProfile = '/profile/complete';
  static const String roleRequest = '/role-request';
  static const String myInscriptions = '/inscriptions';
  static const String reassignmentProposal = '/inscription/reassignment';
  static const String notifications = '/notifications';
  static const String staff = '/staff';

  static Map<String, WidgetBuilder> routes = {
    welcome: (_) => const WelcomeScreen(),
    tutor: (_) => const TutorHomePage(),
    secretary: (_) => const SecretaryHomePage(),
    students: (_) => const StudentsPage(),
    addStudent: (_) => const AddStudentPage(),
    newInscription: (_) => const NewInscriptionPage(),
    editInscription: (context) {
      final regId = (ModalRoute.of(context)?.settings.arguments as String?) ?? '';
      return EditInscriptionPage(registrationId: regId);
    },
    inscriptionDetail: (context) {
      final regId = (ModalRoute.of(context)?.settings.arguments as String?) ?? '';
      return InscriptionDetailPage(registrationId: regId);
    },
    login: (_) => const LoginPage(),
    register: (_) => const RegisterPage(),
    splash: (_) => const SplashPage(),
    verifyEmail: (_) => const VerifyEmailPage(),
    forgotPassword: (_) => const ForgotPasswordPage(),
    resetPassword: (context) {
      final email = (ModalRoute.of(context)?.settings.arguments as String?) ?? '';
      return ResetPasswordPage(email: email);
    },
    profile: (_) => const ProfilePage(),
    completeProfile: (_) => const CompleteProfilePage(),
    roleRequest: (_) => const RequestRoleChangePage(),
    myInscriptions: (_) => const MyInscriptionsPage(),
    reassignmentProposal: (context) {
      final regId = (ModalRoute.of(context)?.settings.arguments as String?) ?? '';
      return ReassignmentProposalPage(registrationId: regId);
    },
    notifications: (_) => const NotificationsPage(),
    staff: (_) => const StaffPage(),
  };
}
