import 'package:flutter/material.dart';

import '../../presentation/pages/client_home_page.dart';
import '../../presentation/pages/login_page.dart';
import '../../presentation/pages/profile_page.dart';
import '../../presentation/pages/register_page.dart';
import '../../presentation/pages/welcome_page.dart';

class AppRoutes {

  static const String welcome = '/welcome';

  static const String login = '/login';

  static const String register = '/register';


  static const String clientHome =
      '/client/home';

  static const String profile =
      '/profile';

  static Map<String, WidgetBuilder> routes = {

    welcome: (_) => const WelcomeScreen(),

    login: (_) => const LoginPage(),

    register: (_) => const RegisterPage(),

    clientHome: (_) =>
    const ClientHomePage(),

    profile: (_) =>
    const ProfilePage(),
  };
}