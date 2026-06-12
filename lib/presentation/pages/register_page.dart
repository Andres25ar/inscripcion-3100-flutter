import 'package:flutter/material.dart';
import 'package:provider/provider.dart';


import '../../Data/providers/auth_provider.dart';
import '../../core/services/toast_service.dart';
import '../../core/validators/validator.dart';
import '../widget/custom_button.dart';
import '../widget/custom_textfield.dart';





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

  final _nameController =
  TextEditingController();

  final _lastnameController =
  TextEditingController();

  final _emailController =
  TextEditingController();

  final _phoneController =
  TextEditingController();

  final _passwordController =
  TextEditingController();

  @override
  void dispose() {

    _nameController.dispose();

    _lastnameController.dispose();

    _emailController.dispose();

    _phoneController.dispose();

    _passwordController.dispose();

    super.dispose();
  }

  Future<void> _register() async {

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final authProvider =
    context.read<AuthProvider>();

    try {

      await authProvider.register(
        name: _nameController.text.trim(),
        lastname:
        _lastnameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        password:
        _passwordController.text.trim(),
      );

      if (!mounted) return;

      ToastService.success(
        'Registro exitoso',
      );

      Navigator.pop(context);

    } catch (e) {

      ToastService.error(
        e.toString(),
      );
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
                    validator: (value) {

                      return Validators
                          .requiredField(
                        value,
                        'teléfono',
                      );
                    },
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