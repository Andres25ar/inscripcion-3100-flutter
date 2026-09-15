import 'package:flutter/material.dart';
import 'package:inscripcion_eet31k00/data/models/student/student_response_model.dart';
import 'package:provider/provider.dart';

import '../../data/models/student/student_response_model.dart';
import '../../data/providers/auth_provider.dart';
import '../../data/providers/course_provider.dart';
import '../../data/providers/student_provider.dart';
import '../../data/providers/registration_provider.dart';

import '../../data/models/course/course_response_model.dart';
import '../../core/services/toast_service.dart';
import '../widget/academic_selection_section.dart';
import '../widget/custom_appbar.dart';
import '../widget/custom_button.dart';
import '../widget/app_drawer.dart';
import '../widget/health_details_section.dart';




class NewInscriptionPage extends StatefulWidget {
  const NewInscriptionPage({super.key});

  @override
  State<NewInscriptionPage> createState() => _NewInscriptionPageState();
}

class _NewInscriptionPageState extends State<NewInscriptionPage> {
  final _formKey = GlobalKey<FormState>();

  // --- VARIABLES DE ESTADO ÚNICAS (Sin duplicados) ---
  StudentResponseModel? _selectedStudent;
  CourseResponseModel? _selectedCourse;

  final _institutionController = TextEditingController();
  bool _photoAuth = true;

  bool _healthProblem = false;
  final _healthDetailsController = TextEditingController();

  bool _inclusionStudent = false;
  final _inclusionDetailsController = TextEditingController();
  String? _inclusionCertName;

  bool _legalProceedings = false;
  final _legalDetailsController = TextEditingController();
  String? _legalCertName;

  bool _contactImpediment = false;
  final _contactDetailsController = TextEditingController();
  // Este "getter" revisa todas las reglas y devuelve true o false
  bool get _isFormValid {
    //revisar datos necesarios
    if (_selectedStudent == null || _selectedCourse == null) return false;
    if (_healthProblem && _healthDetailsController.text.trim().isEmpty) return false;
    if (_inclusionStudent && _inclusionDetailsController.text.trim().isEmpty) return false;
    if (_legalProceedings && _legalDetailsController.text.trim().isEmpty) return false;
    if (_contactImpediment && _contactDetailsController.text.trim().isEmpty) return false;

    return true; // Si superó todas las pruebas, está válido
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      context.read<CourseProvider>().fetchAvailableCourses(auth, 2026);
      context.read<StudentProvider>().fetchMyStudents(auth);
    });
  }

  @override
  void dispose() {
    _institutionController.dispose();
    _healthDetailsController.dispose();
    _inclusionDetailsController.dispose(); // ✅ Faltaba este
    _legalDetailsController.dispose();
    _contactDetailsController.dispose();
    super.dispose();
  }

  // Funciones simuladas para seleccionar archivos
  void _pickInclusionFile() {
    setState(() => _inclusionCertName = "certificado_discapacidad.pdf");
  }

  void _pickLegalFile() {
    setState(() => _legalCertName = "orden_judicial.pdf");
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedStudent == null || _selectedCourse == null) {
      ToastService.error('Debes seleccionar un Alumno y un Curso');
      return;
    }

    final auth = context.read<AuthProvider>();
    final regProvider = context.read<RegistrationProvider>();

    try {
      final success = await regProvider.submitRegistration(
        token: auth.token!,
        courseId: _selectedCourse!.courseId,
        studentId: _selectedStudent!.studentId,
        institution: _institutionController.text.trim(),
        photoAuth: _photoAuth,
        healthProblem: _healthProblem,
        healthDetails: _healthDetailsController.text.trim(),

        //  OJO: Si actualizaste tu RegistrationProvider, debes enviarle estos datos también:
        inclusionStudent: _inclusionStudent,
        inclusionDetails: _inclusionDetailsController.text.trim(),
        inclusionCertificate: _inclusionCertName ?? "",
        legalProceedings: _legalProceedings,
        legalDetails: _legalDetailsController.text.trim(),
        legalCertificate: _legalCertName ?? "",
        contactImpediment: _contactImpediment,
        contactDetails: _contactDetailsController.text.trim(),
      );


      if ( mounted) {
        ToastService.success('¡Inscripción enviada exitosamente!');
        Navigator.pop(context);
      }
    } catch (e) {
      ToastService.error(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final courseProv = context.watch<CourseProvider>();
    final studentProv = context.watch<StudentProvider>();
    final regProv = context.watch<RegistrationProvider>();

    return Scaffold(
      appBar: const CustomAppBar(title: 'Nueva Inscripción'),
      drawer: const AppDrawer(),
      body: (courseProv.isLoading || studentProv.isLoading)
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          onChanged: () => setState(() {}),
          child: Column(
            children: [
              AcademicSelectionSection(
                students: studentProv.myStudents,
                courses: courseProv.availableCourses,
                selectedStudent: _selectedStudent,
                selectedCourse: _selectedCourse,
                onStudentChanged: (val) => setState(() => _selectedStudent = val as StudentResponseModel?),
                onCourseChanged: (val) => setState(() => _selectedCourse = val),
              ),
              const SizedBox(height: 16),

              HealthDetailsSection(
                institutionController: _institutionController,

                photoAuth: _photoAuth,
                onPhotoAuthChanged: (val) => setState(() => _photoAuth = val),

                healthProblem: _healthProblem,
                onHealthChanged: (val) => setState(() => _healthProblem = val),
                healthDetailsController: _healthDetailsController,

                inclusionStudent: _inclusionStudent,
                onInclusionChanged: (val) => setState(() => _inclusionStudent = val),
                inclusionDetailsController: _inclusionDetailsController,
                inclusionCertName: _inclusionCertName,
                onPickInclusionCert: _pickInclusionFile,

                legalProceedings: _legalProceedings,
                onLegalChanged: (val) => setState(() => _legalProceedings = val),
                legalDetailsController: _legalDetailsController,
                legalCertName: _legalCertName,
                onPickLegalCert: _pickLegalFile,

                contactImpediment: _contactImpediment,
                onContactChanged: (val) => setState(() => _contactImpediment = val),
                contactDetailsController: _contactDetailsController,
              ),

              const SizedBox(height: 24),
              CustomButton(
                text: 'ENVIAR SOLICITUD',
                loading: regProv.isLoading,
                enabled: _isFormValid,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}