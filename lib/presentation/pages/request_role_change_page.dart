import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/services/toast_service.dart';
import '../../core/validators/validator.dart';
import '../../data/models/auth/role_resolver.dart';
import '../../data/providers/auth_provider.dart';
import '../widget/custom_appbar.dart';
import '../widget/custom_button.dart';
import '../widget/custom_textfield.dart';

class RequestRoleChangePage extends StatefulWidget {
  const RequestRoleChangePage({super.key});

  @override
  State<RequestRoleChangePage> createState() => _RequestRoleChangePageState();
}

class _RequestRoleChangePageState extends State<RequestRoleChangePage> {
  final _formKey = GlobalKey<FormState>();
  final _reasonController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.requestRoleChange(
      reason: _reasonController.text.trim(),
    );

    if (!mounted) return;

    if (success) {
      ToastService.success('Solicitud enviada correctamente');
      Navigator.pop(context);
    } else {
      ToastService.error(
        authProvider.errorMessage ?? 'Error al enviar la solicitud',
      );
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
    final fieldErrors = authProvider.fieldErrors;

    return Scaffold(
      appBar: const CustomAppBar(title: 'Solicitar Cambio de Rol'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Cambio de rol',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Al enviar la solicitud, un administrador revisará tu pedido '
                'para asignarte el rol solicitado.',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 20),
              CustomTextField(
                controller: TextEditingController(text: roleAdministrativo),
                label: 'Rol solicitado',
                icon: Icons.verified_user,
                enabled: false,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _reasonController,
                maxLines: 4,
                keyboardType: TextInputType.multiline,
                decoration: InputDecoration(
                  labelText: 'Motivo',
                  prefixIcon: const Icon(Icons.edit_note),
                  errorText: _firstError(fieldErrors, 'reason'),
                ),
                validator: (val) =>
                    Validators.requiredField(val, 'el motivo'),
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: CustomButton(
                  text: 'ENVIAR SOLICITUD',
                  loading: authProvider.isLoading,
                  onPressed: _submit,
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
