import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/theme/app_theme.dart';
import '../../core/services/toast_service.dart';
import '../../core/validators/validator.dart';
import '../../data/models/profile/education_level.dart';
import '../../data/providers/auth_provider.dart';
import '../widget/custom_appbar.dart';
import '../widget/custom_button.dart';
import '../widget/custom_textfield.dart';

class CompleteProfilePage extends StatefulWidget {
  const CompleteProfilePage({super.key});

  @override
  State<CompleteProfilePage> createState() => _CompleteProfilePageState();
}

class _CompleteProfilePageState extends State<CompleteProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _occupationController = TextEditingController();
  String? _educationLevel;

  @override
  void dispose() {
    _occupationController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.completeTutorProfile(
      occupation: _occupationController.text.trim(),
      educationLevel: _educationLevel!,
    );

    if (!mounted) return;

    if (success) {
      ToastService.success('Perfil completado correctamente');
      Navigator.pop(context);
    } else {
      ToastService.error(
        authProvider.errorMessage ?? 'Error al completar el perfil',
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
      appBar: const CustomAppBar(title: 'Completar Perfil'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Datos del Tutor',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              CustomTextField(
                controller: _occupationController,
                label: 'Ocupación',
                icon: Icons.work,
                validator: (val) => Validators.requiredField(val, 'la ocupación'),
                errorText: _firstError(fieldErrors, 'occupation'),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                key: ValueKey(_educationLevel),
                initialValue: _educationLevel,
                decoration: InputDecoration(
                  labelText: 'Nivel educativo',
                  prefixIcon: const Icon(Icons.school, color: AppTheme.textMain),
                  filled: true,
                  fillColor: AppTheme.surfaceColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  errorText: _firstError(fieldErrors, 'education_level'),
                ),
                items: EducationLevel.options.map((level) {
                  return DropdownMenuItem<String>(
                    value: level,
                    child: Text(level),
                  );
                }).toList(),
                onChanged: (val) => setState(() => _educationLevel = val),
                validator: (val) =>
                    (val == null || val.isEmpty)
                        ? 'Seleccione el nivel educativo'
                        : null,
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: CustomButton(
                  text: 'GUARDAR',
                  loading: authProvider.isLoading,
                  onPressed: _save,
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
