import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/routes/app_routes.dart';
import '../../core/services/toast_service.dart';
import '../../core/validators/validator.dart';
import '../../data/providers/auth_provider.dart';
import '../widget/custom_button.dart';
import '../widget/custom_textfield.dart';

class ResetPasswordPage extends StatefulWidget {
  final String email;

  const ResetPasswordPage({super.key, required this.email});

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.resetPassword(
      email: widget.email,
      code: _codeController.text.trim(),
      password: _passwordController.text.trim(),
      passwordConfirmation: _confirmController.text.trim(),
    );

    if (!mounted) return;

    if (success) {
      ToastService.success('Contraseña restablecida. Iniciá sesión.');
      Navigator.pushReplacementNamed(context, AppRoutes.login);
    } else {
      ToastService.error(authProvider.errorMessage ?? 'Error al restablecer la contraseña');
    }
  }

  Future<void> _resend() async {
    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.forgotPassword(email: widget.email);
    if (!mounted) return;

    if (success) {
      ToastService.success('Código reenviado');
    } else {
      ToastService.error(authProvider.errorMessage ?? 'No se pudo reenviar el código');
    }
  }

  String? _firstError(Map<String, List<String>> errors, String field) {
    final list = errors[field];
    if (list == null || list.isEmpty) return null;
    return list.first;
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Restablecer contraseña')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  CustomTextField(
                    controller: _codeController,
                    label: 'Código',
                    icon: Icons.lock,
                    keyboardType: TextInputType.number,
                    errorText: _firstError(authProvider.fieldErrors, 'code'),
                    validator: (value) {
                      final code = value?.trim() ?? '';
                      if (code.isEmpty) return 'Ingrese el código';
                      if (!RegExp(r'^\d{5}$').hasMatch(code)) {
                        return 'El código debe tener 5 dígitos';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  CustomTextField(
                    controller: _passwordController,
                    label: 'Nueva contraseña',
                    icon: Icons.lock,
                    obscureText: true,
                    validator: Validators.password,
                    errorText: _firstError(authProvider.fieldErrors, 'password'),
                  ),
                  const SizedBox(height: 20),
                  CustomTextField(
                    controller: _confirmController,
                    label: 'Confirmar contraseña',
                    icon: Icons.lock,
                    obscureText: true,
                    validator: (value) => Validators.confirmPassword(
                      _passwordController.text,
                      value,
                    ),
                  ),
                  const SizedBox(height: 30),
                  CustomButton(
                    text: 'RESTABLECER',
                    loading: authProvider.isLoading,
                    onPressed: _submit,
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: _resend,
                    child: const Text('Reenviar código'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
