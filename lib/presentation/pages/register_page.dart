import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/auth/register_request_model.dart';
import '../../data/models/inscription/inscription_request_model.dart';
import '../../data/providers/auth_provider.dart';
import '../../config/routes/app_routes.dart';
import '../../core/services/toast_service.dart';
import '../../core/validators/validator.dart';
import '../widget/custom_button.dart';
import '../widget/custom_textfield.dart';
import '../widget/dni_scanner_widget.dart';

class RegisterPage extends StatefulWidget {

  const RegisterPage({super.key});
  @override
  State<RegisterPage> createState() =>
      _RegisterPageState();
}

class _RegisterPageState
    extends State<RegisterPage> {

  final GlobalKey<FormState> _formKey =
  GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _lastnameController = TextEditingController();
  final _dniController = TextEditingController();
  final _cuilControlller = TextEditingController();
  final _fechaNController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {

    _nameController.dispose();

    _lastnameController.dispose();

    _dniController.dispose();

    _cuilControlller.dispose();

    _fechaNController.dispose();

    _emailController.dispose();

    _phoneController.dispose();

    _passwordController.dispose();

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


  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();

    try {
      // Creamos el modelo empaquetado que espera tu Provider
      final request = RegisterRequestModel(
        firstName: _nameController.text.trim(),
        lastName: _lastnameController.text.trim(),
        dni: _dniController.text.trim(),
        cuil: _cuilControlller.text.trim(),
        birthdate: _fechaNController.text.trim(),
        email: _emailController.text.trim(),
        userPhone: _phoneController.text.trim(),
        password: _passwordController.text.trim(),
        userAddress: 'No especificado',
        ocupation: 'No especificada',
        relationship: 'Tutor',
      );

      final success = await authProvider.register(request);

      if (success && mounted) {
        ToastService.success('Registro exitoso. Por favor, inicia sesión.');
        Navigator.pushReplacementNamed(context, AppRoutes.login);
      } else if(mounted){
        ToastService.error(authProvider.errorMessage ?? 'Error al registrar usuario');
      }
    } catch (e) {
      ToastService.error(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {

    final authProvider =
    context.watch<AuthProvider>();

    return Scaffold(

      appBar: AppBar(
        title: const Text('Registro'),
      ),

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
                    validator: (value) {

                      return Validators
                          .requiredField(
                        value,
                        'nombre',
                      );
                    },
                  ),

                  const SizedBox(height: 20),

                  CustomTextField(
                    controller:
                    _lastnameController,
                    label: 'Apellido',
                    icon: Icons.person,
                    validator: (value) {

                      return Validators
                          .requiredField(
                        value,
                        'apellido',
                      );
                    },
                  ),
                  //
                  CustomTextField(
                    controller: _dniController,
                    label: 'DNI',
                    icon: Icons.badge,
                    keyboardType: TextInputType.number,
                    validator: Validators.dni,
                    // Agregamos el botón de la cámara
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.qr_code_scanner, color: Color(0xFF041E88)),
                      onPressed: _scanDni,
                    ),
                  ),

                  const SizedBox(height: 20),

                  CustomTextField(
                      controller: _cuilControlller,
                      label: 'CUIL',
                      icon: Icons.badge,
                      validator: Validators.cuil
                  ),

                  const SizedBox(height: 20),

                  CustomTextField(
                      controller:
                      _fechaNController,
                      label: 'Fecha de Nacimiento',
                      icon: Icons.calendar_today,
                      keyboardType:
                      TextInputType.datetime,
                      validator: Validators.fecha
                  ),

                  const SizedBox(height: 20),

                  CustomTextField(
                    controller:
                    _emailController,
                    label: 'Email',
                    icon: Icons.email,
                    validator:
                    Validators.email,
                  ),

                  const SizedBox(height: 20),

                  CustomTextField(
                    controller:
                    _phoneController,
                    label: 'Teléfono',
                    icon: Icons.phone,
                    keyboardType:
                    TextInputType.phone,
                    validator:
                    Validators.telefono,
                  ),

                  const SizedBox(height: 20),

                  CustomTextField(
                    controller:
                    _passwordController,
                    label: 'Contraseña',
                    icon: Icons.lock,
                    obscureText: true,
                    validator:
                    Validators.password,
                  ),

                  const SizedBox(height: 30),

                  CustomButton(
                    text: 'REGISTRARSE',
                    loading:
                    authProvider.isLoading,
                    onPressed: _register,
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