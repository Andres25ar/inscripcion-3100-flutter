import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/routes/app_routes.dart';
import '../../config/theme/app_theme.dart';
import '../../core/formatters/cuil_formatter.dart';
import '../../core/services/toast_service.dart';
import '../../core/validators/validator.dart';
import '../../data/models/auth/register_request_model.dart';
import '../../data/providers/auth_provider.dart';
import '../widget/custom_button.dart';
import '../widget/custom_textfield.dart';
import '../widget/dni_scanner_widget.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _lastnameController = TextEditingController();
  final _dniController = TextEditingController();
  final _cuilController = TextEditingController();
  final _fechaNController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _lastnameController.dispose();
    _dniController.dispose();
    _cuilController.dispose();
    _fechaNController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _scanDni() async {
    final scannedData = await Navigator.push<Map<String, String>>(
      context,
      MaterialPageRoute(builder: (_) => const DniScannerWidget()),
    );

    if (scannedData != null) {
      setState(() {
        _nameController.text = scannedData['firstName'] ?? '';
        _lastnameController.text = scannedData['lastName'] ?? '';
        _dniController.text = scannedData['dni'] ?? '';
        _fechaNController.text = scannedData['birthdate'] ?? '';
      });
      ToastService.success('DNI escaneado correctamente');
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.primaryColor,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked == null) return;

    if (!Validators.isAdult(picked, DateTime.now())) {
      ToastService.error('Debés ser mayor de 18 años para registrarte');
      return;
    }

    setState(() {
      final year = picked.year.toString().padLeft(4, '0');
      final month = picked.month.toString().padLeft(2, '0');
      final day = picked.day.toString().padLeft(2, '0');
      _fechaNController.text = '$year-$month-$day';
    });
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();

    final request = RegisterRequestModel(
      name: _nameController.text.trim(),
      lastname: _lastnameController.text.trim(),
      dni: _dniController.text.trim(),
      cuil: _cuilController.text.replaceAll('-', '').replaceAll(' ', '').trim(),
      birthdate: _fechaNController.text.trim(),
      email: _emailController.text.trim(),
      userPhone: _phoneController.text.trim(),
      password: _passwordController.text.trim(),
    );

    final success = await authProvider.register(request);

    if (!mounted) return;

    if (success) {
      ToastService.success('Registro exitoso. Verificá tu correo.');
      Navigator.pushReplacementNamed(context, AppRoutes.verifyEmail);
    } else {
      ToastService.error(authProvider.errorMessage ?? 'Error al registrar usuario');
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final fieldErrors = authProvider.fieldErrors;

    return Scaffold(
      appBar: AppBar(title: const Text('Registro')),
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
                    controller: _nameController,
                    label: 'Nombre',
                    icon: Icons.person,
                    validator: (value) => Validators.requiredField(value, 'nombre'),
                  ),
                  const SizedBox(height: 20),
                  CustomTextField(
                    controller: _lastnameController,
                    label: 'Apellido',
                    icon: Icons.person,
                    validator: (value) => Validators.requiredField(value, 'apellido'),
                  ),
                  const SizedBox(height: 20),
                  CustomTextField(
                    controller: _dniController,
                    label: 'DNI',
                    icon: Icons.badge,
                    keyboardType: TextInputType.number,
                    validator: Validators.dni,
                    errorText: _firstError(fieldErrors, 'dni'),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.qr_code_scanner, color: AppTheme.primaryColor),
                      onPressed: _scanDni,
                    ),
                  ),
                  const SizedBox(height: 20),
                  CustomTextField(
                    controller: _cuilController,
                    label: 'CUIL',
                    icon: Icons.badge,
                    keyboardType: TextInputType.number,
                    inputFormatters: [CuilInputFormatter()],
                    validator: Validators.cuil,
                    errorText: _firstError(fieldErrors, 'cuil'),
                  ),
                  const SizedBox(height: 20),
                  InkWell(
                    onTap: () => _selectDate(context),
                    child: IgnorePointer(
                      child: CustomTextField(
                        controller: _fechaNController,
                        label: 'Fecha de Nacimiento',
                        icon: Icons.calendar_today,
                        validator: Validators.fechaAdulto,
                        errorText: _firstError(fieldErrors, 'birthdate'),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  CustomTextField(
                    controller: _emailController,
                    label: 'Email',
                    icon: Icons.email,
                    keyboardType: TextInputType.emailAddress,
                    validator: Validators.email,
                    errorText: _firstError(fieldErrors, 'email'),
                  ),
                  const SizedBox(height: 20),
                  CustomTextField(
                    controller: _phoneController,
                    label: 'Teléfono (opcional)',
                    icon: Icons.phone,
                    keyboardType: TextInputType.phone,
                    validator: Validators.telefono,
                    errorText: _firstError(fieldErrors, 'user_phone'),
                  ),
                  const SizedBox(height: 20),
                  CustomTextField(
                    controller: _passwordController,
                    label: 'Contraseña',
                    icon: Icons.lock,
                    obscureText: true,
                    validator: Validators.password,
                    errorText: _firstError(fieldErrors, 'password'),
                  ),
                  const SizedBox(height: 20),
                  CustomTextField(
                    controller: _confirmPasswordController,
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
                    text: 'REGISTRARSE',
                    loading: authProvider.isLoading,
                    onPressed: _register,
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.login),
                    child: const Text(
                      'Iniciar sesión',
                      style: TextStyle(color: AppTheme.linkColor),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String? _firstError(Map<String, List<String>> errors, String field) {
    final list = errors[field];
    if (list == null || list.isEmpty) return null;
    return list.first;
  }
}
