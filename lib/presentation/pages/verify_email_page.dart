import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/routes/app_routes.dart';
import '../../core/services/registration_cache_service.dart';
import '../../core/services/toast_service.dart';
import '../../data/providers/auth_provider.dart';
import '../widget/custom_button.dart';
import '../widget/custom_textfield.dart';

class VerifyEmailPage extends StatefulWidget {
  const VerifyEmailPage({super.key});

  @override
  State<VerifyEmailPage> createState() => _VerifyEmailPageState();
}

class _VerifyEmailPageState extends State<VerifyEmailPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  final RegistrationCacheService _cache = RegistrationCacheService();

  RegistrationCache? _cacheData;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadCache();
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _loadCache() async {
    try {
      final data = await _cache.load();
      if (!mounted) return;

      if (data != null && !isRegistrationCacheValid(data.registeredAt)) {
        // La caché venció (más de 7 días): se descarta.
        await _cache.clear();
        setState(() => _cacheData = null);
        return;
      }

      setState(() => _cacheData = data);
    } catch (_) {
      // Sin plataforma (tests) o error de lectura: se deja null.
    }
  }

  Future<void> _verify() async {
    if (!_formKey.currentState!.validate()) return;

    final data = _cacheData;
    if (data == null) {
      ToastService.error('No hay registro pendiente');
      return;
    }

    setState(() => _loading = true);
    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.verifyEmail(
      userId: data.userId,
      code: _codeController.text.trim(),
    );

    if (!mounted) return;
    setState(() => _loading = false);

    if (success) {
      ToastService.success('Correo verificado. Iniciá sesión.');
      await _cache.clear();
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, AppRoutes.login);
    } else {
      ToastService.error(authProvider.errorMessage ?? 'Código inválido');
    }
  }

  Future<void> _resend() async {
    final data = _cacheData;
    if (data == null) {
      ToastService.error('No hay registro pendiente');
      return;
    }

    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.resendCode(email: data.email);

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
      appBar: AppBar(title: const Text('Verificar correo')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  const Text(
                    'Ingresá el código de 5 dígitos que recibiste por correo.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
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
                  const SizedBox(height: 24),
                  CustomButton(
                    text: 'VERIFICAR',
                    loading: _loading,
                    onPressed: _verify,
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
