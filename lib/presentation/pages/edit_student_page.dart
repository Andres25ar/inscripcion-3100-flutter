import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/theme/app_theme.dart';
import '../../core/api/api_exception.dart';
import '../../core/services/toast_service.dart';
import '../../core/validators/validator.dart';
import '../../data/models/student/student_response_model.dart';
import '../../data/providers/auth_provider.dart';
import '../../data/providers/student_provider.dart';
import '../widget/custom_appbar.dart';
import '../widget/custom_button.dart';
import '../widget/custom_textfield.dart';

class EditStudentPage extends StatefulWidget {
  final StudentResponseModel student;

  const EditStudentPage({super.key, required this.student});

  @override
  State<EditStudentPage> createState() => _EditStudentPageState();
}

class _EditStudentPageState extends State<EditStudentPage> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _lastNameController;
  late TextEditingController _dniController;
  late TextEditingController _cuilController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _birthdateController;
  late TextEditingController _birthplaceController;
  late TextEditingController _addressController;

  String? _selectedGender;
  static const List<String> _genderOptions = ['Masculino', 'Femenino', 'Otro'];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.student.firstName);
    _lastNameController = TextEditingController(text: widget.student.lastName);
    _dniController = TextEditingController(text: widget.student.studentDni);
    _cuilController = TextEditingController(text: widget.student.studentCuil);
    _emailController = TextEditingController(text: widget.student.studentEmail ?? '');
    _phoneController = TextEditingController(text: widget.student.studentPhone ?? '');

    String formattedDate = "${widget.student.birthdate.year.toString().padLeft(4, '0')}-"
        "${widget.student.birthdate.month.toString().padLeft(2, '0')}-"
        "${widget.student.birthdate.day.toString().padLeft(2, '0')}";
    _birthdateController = TextEditingController(text: formattedDate);

    _selectedGender = widget.student.gender;
    if (_selectedGender != null && !_genderOptions.contains(_selectedGender)) {
      _selectedGender = null;
    }

    _birthplaceController = TextEditingController(text: widget.student.birthplace ?? '');
    _addressController = TextEditingController(text: widget.student.address ?? '');
  }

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

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: widget.student.birthdate,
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
        _birthdateController.text = "$year-$month-$day";
      });
    }
  }

  Future<void> _updateStudent() async {
    if (!_formKey.currentState!.validate()) return;

    final studentProvider = context.read<StudentProvider>();
    final authProvider = context.read<AuthProvider>();

    try {
      final cleanPhone = _phoneController.text.replaceAll('-', '').replaceAll(' ', '').replaceAll('+', '');
      final finalPhone = cleanPhone.isEmpty ? null : cleanPhone;
      final emailText = _emailController.text.trim();
      final finalEmail = emailText.isEmpty ? null : emailText;
      final birthplaceText = _birthplaceController.text.trim();
      final addressText = _addressController.text.trim();

      await studentProvider.updateStudent(
        token: authProvider.token!,
        studentId: widget.student.studentId,
        firstName: _nameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        birthdate: DateTime.parse(_birthdateController.text.trim()),
        gender: _selectedGender!,
        birthplace: birthplaceText.isEmpty ? null : birthplaceText,
        address: addressText.isEmpty ? null : addressText,
        email: finalEmail,
        phone: finalPhone,
      );

      if (!mounted) return;

      ToastService.success('Alumno actualizado correctamente');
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
      appBar: const CustomAppBar(title: 'Editar Alumno'),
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
                'Modifica los datos que necesites corregir.',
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
                      label: 'DNI (Inmutable)',
                      icon: Icons.credit_card,
                      enabled: false,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CustomTextField(
                      controller: _cuilController,
                      label: 'CUIL (Inmutable)',
                      icon: Icons.credit_card,
                      enabled: false,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Selector de Género
              DropdownButtonFormField<String>(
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
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _addressController,
                label: 'Domicilio y Barrio',
                icon: Icons.home,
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
                  text: 'ACTUALIZAR ALUMNO',
                  loading: isLoading,
                  onPressed: _updateStudent,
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
