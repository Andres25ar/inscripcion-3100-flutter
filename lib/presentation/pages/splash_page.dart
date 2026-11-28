import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/routes/app_routes.dart';
import '../../data/models/auth/role_resolver.dart';
import '../../data/providers/auth_provider.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _restore();
  }

  Future<void> _restore() async {
    final authProvider = context.read<AuthProvider>();
    final logged = await authProvider.restoreSession();

    if (!mounted) return;

    if (!logged) {
      Navigator.pushReplacementNamed(context, AppRoutes.welcome);
      return;
    }

    final role = authProvider.role;
    if (role == roleAdministrativo || role == roleAdministrador) {
      Navigator.pushReplacementNamed(context, AppRoutes.secretary);
    } else {
      Navigator.pushReplacementNamed(context, AppRoutes.tutor);
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
