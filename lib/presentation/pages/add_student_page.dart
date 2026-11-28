import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/theme/app_theme.dart';
import '../../core/api/api_exception.dart';
import '../../core/formatters/cuil_formatter.dart';
import '../../core/services/toast_service.dart';
import '../../core/validators/validator.dart';
import '../../data/providers/auth_provider.dart';
import '../../data/providers/student_provider.dart';
import '../widget/custom_appbar.dart';
import '../widget/custom_button.dart';
import '../widget/custom_textfield.dart';
import '../widget/dni_scanner_widget.dart';

class AddStudentPage extends StatefulWidget {
  const AddStudentPage({super.key});

  @override
  State<AddStudentPage> createState() => _AddStudentPageState();
}

class _AddStudentPageState extends State<AddStudentPage> {
  final _formKey = GlobalKey<FormState>();

  // Controladores para los campos que exige el StudentRequestModel
  final _nameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _dniController = TextEditingController();
  final _cuilController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _birthdateController = TextEditingController();
  final _birthplaceController = TextEditingController();
  final _addressController = TextEditingController();

  String? _selectedGender;
  static const List<String> _genderOptions = ['Masculino', 'Femenino', 'Otro'];

  @override
  void dispose() {
    _nameController.dispose();
    _lastNameController.dispose();
    _dniController.dispose();
    _cuilController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _birthdateController.dispose();
    _birthplaceController.dispose();
    _addressController.dispose();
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
        _lastNameController.text = scannedData['lastName'] ?? '';
        _dniController.text = scannedData['dni'] ?? '';
        _birthdateController.text = scannedData['birthdate'] ?? '';

        final scannedGender = scannedData['gender'];
        if (scannedGender != null && _genderOptions.contains(scannedGender)) {
          _selectedGender = scannedGender;
        }
      });
      ToastService.success('DNI escaneado correctamente');
    }
  }

  // Función para mostrar el calendario
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2010),
      firstDate: DateTime(1990),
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

    if (picked != null) {
      setState(() {
        String year = picked.year.toString().padLeft(4, '0');
        String month = picked.month.toString().padLeft(2, '0');
        String day = picked.day.toString().padLeft(2, '0');
        _birthdateController.text = '$year-$month-$day';
      });
    }
  }

  Future<void> _saveStudent() async {
    if (!_formKey.currentState!.validate()) return;

    final studentProvider = context.read<StudentProvider>();
    final authProvider = context.read<AuthProvider>();

    try {
      final cleanCuil = _cuilController.text.replaceAll('-', '').replaceAll(' ', '');
      final cleanPhone = _phoneController.text.replaceAll('-', '').replaceAll(' ', '').replaceAll('+', '');

      final finalPhone = cleanPhone.isEmpty ? null : cleanPhone;
      final emailText = _emailController.text.trim();
      final finalEmail = emailText.isEmpty ? null : emailText;
      final birthplaceText = _birthplaceController.text.trim();
      final addressText = _addressController.text.trim();

      await studentProvider.registerStudent(
        token: authProvider.token!,
        dni: _dniController.text.trim(),
        cuil: cleanCuil,
        firstName: _nameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        birthdate: DateTime.parse(_birthdateController.text.trim()),
        gender: _selectedGender!,
        birthplace: birthplaceText,
        address: addressText,
        email: finalEmail,
        phone: finalPhone,
      );

      if (!mounted) return;

      ToastService.success('Alumno registrado correctamente');
      studentProvider.fetchMyStudents(authProvider);
      Navigator.pop(context);
    } on ApiException catch (e) {
      ToastService.error(e.message);
    } catch (e) {
      ToastService.error(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<StudentProvider>().isLoading;

    return Scaffold(
      appBar: const CustomAppBar(title: 'Nuevo Alumno'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Datos Personales del Alumno',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 5),
              const Text(
                'Completa estos datos tal cual figuran en el DNI.',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 20),

              CustomTextField(
                controller: _nameController,
                label: 'Nombres',
                icon: Icons.person,
                validator: (val) => Validators.requiredField(val, 'nombres'),
              ),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _lastNameController,
                label: 'Apellidos',
                icon: Icons.badge,
                validator: (val) => Validators.requiredField(val, 'apellidos'),
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: _dniController,
                      label: 'DNI',
                      icon: Icons.credit_card,
                      keyboardType: TextInputType.number,
                      validator: Validators.dni,
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.qr_code_scanner, color: AppTheme.primaryColor),
                        onPressed: _scanDni,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CustomTextField(
                      controller: _cuilController,
                      label: 'CUIL',
                      icon: Icons.credit_card,
                      keyboardType: TextInputType.number,
                      validator: Validators.cuil,
                      inputFormatters: [CuilInputFormatter()],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Selector de Género
              DropdownButtonFormField<String>(
                key: ValueKey(_selectedGender),
                initialValue: _selectedGender,
                decoration: InputDecoration(
                  labelText: 'Género',
                  prefixIcon: const Icon(Icons.wc, color: AppTheme.textMain),
                  filled: true,
                  fillColor: AppTheme.surfaceColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                items: _genderOptions.map((g) {
                  return DropdownMenuItem<String>(
                    value: g,
                    child: Text(g),
                  );
                }).toList(),
                onChanged: (val) => setState(() => _selectedGender = val),
                validator: (val) => (val == null || val.isEmpty) ? 'Seleccione el género' : null,
              ),
              const SizedBox(height: 16),

              // Campo de Fecha con Calendario
              InkWell(
                onTap: () => _selectDate(context),
                child: IgnorePointer(
                  child: CustomTextField(
                    controller: _birthdateController,
                    label: 'Fecha de Nacimiento',
                    icon: Icons.calendar_today,
                    validator: Validators.fecha,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _birthplaceController,
                label: 'Lugar de Nacimiento (Ciudad, Prov)',
                icon: Icons.location_city,
                validator: (val) => Validators.requiredField(val, 'lugar de nacimiento'),
              ),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _addressController,
                label: 'Domicilio y Barrio',
                icon: Icons.home,
                validator: (val) => Validators.requiredField(val, 'domicilio'),
              ),
              const SizedBox(height: 16),

              const Divider(),
              const SizedBox(height: 16),
              const Text(
                'Datos de Contacto (Opcionales)',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _emailController,
                label: 'Correo Electrónico del Alumno',
                icon: Icons.email,
                keyboardType: TextInputType.emailAddress,
                validator: (val) => (val != null && val.isNotEmpty) ? Validators.email(val) : null,
              ),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _phoneController,
                label: 'Teléfono del Alumno',
                icon: Icons.phone,
                keyboardType: TextInputType.phone,
                validator: Validators.telefono,
              ),
              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                child: CustomButton(
                  text: 'GUARDAR ALUMNO',
                  loading: isLoading,
                  onPressed: _saveStudent,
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
