import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/routes/app_routes.dart';
import '../../core/services/toast_service.dart';
import '../../data/models/course/course_response_model.dart';
import '../../data/models/inscription/inscription_request_model.dart';
import '../../data/models/student/student_response_model.dart';
import '../../data/providers/auth_provider.dart';
import '../../data/providers/course_provider.dart';
import '../../data/providers/registration_provider.dart';
import '../../data/providers/student_provider.dart';
import '../widget/academic_selection_section.dart';
import '../widget/app_drawer.dart';
import '../widget/custom_appbar.dart';
import '../widget/custom_button.dart';
import '../widget/health_details_section.dart';

class NewInscriptionPage extends StatefulWidget {
  const NewInscriptionPage({super.key});

  @override
  State<NewInscriptionPage> createState() => _NewInscriptionPageState();
}

class _NewInscriptionPageState extends State<NewInscriptionPage> {
  final _formKey = GlobalKey<FormState>();

  StudentResponseModel? _selectedStudent;
  CourseResponseModel? _selectedCourse;
  late int _selectedYear;
  late List<int> _availableYears;

  String? _relationship;
  final _phoneController = TextEditingController();
  final _institutionController = TextEditingController();

  bool _photoAuth = true;
  bool _healthProblem = false;
  bool _inclusionStudent = false;
  bool _contactImpediment = false;
  bool _legalProceedings = false;

  String? _healthCertPath;
  String? _inclusionCertPath;
  String? _contactCertPath;
  String? _legalCertPath;

  @override
  void initState() {
    super.initState();
    final currentYear = DateTime.now().year;
    _selectedYear = currentYear;
    _availableYears = [currentYear, currentYear + 1, currentYear + 2];
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      context.read<CourseProvider>().fetchAvailableCourses(auth, _selectedYear);
      context.read<StudentProvider>().fetchMyStudents(auth);
    });
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _institutionController.dispose();
    super.dispose();
  }

  Future<String?> _pickCertificate() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png', 'webp'],
    );
    if (result != null && result.files.isNotEmpty) {
      return result.files.first.path;
    }
    return null;
  }

  Future<void> _pickHealthCert() async {
    final path = await _pickCertificate();
    if (path != null && mounted) setState(() => _healthCertPath = path);
  }

  Future<void> _pickInclusionCert() async {
    final path = await _pickCertificate();
    if (path != null && mounted) setState(() => _inclusionCertPath = path);
  }

  Future<void> _pickContactCert() async {
    final path = await _pickCertificate();
    if (path != null && mounted) setState(() => _contactCertPath = path);
  }

  Future<void> _pickLegalCert() async {
    final path = await _pickCertificate();
    if (path != null && mounted) setState(() => _legalCertPath = path);
  }

  String? _fileName(String? path) {
    if (path == null) return null;
    return path.split(RegExp(r'[/\\]')).last;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedStudent == null || _selectedCourse == null) {
      ToastService.error('Debes seleccionar un Alumno y un Curso');
      return;
    }

    if (_relationship == null || _relationship!.isEmpty) {
      ToastService.error('Debes indicar el vínculo con el alumno');
      return;
    }

    final auth = context.read<AuthProvider>();
    final regProvider = context.read<RegistrationProvider>();
    final requiresPhone =
        !(auth.currentUser?.user.userPhone?.isNotEmpty == true);

    final request = InscriptionRequestModel(
      studentId: _selectedStudent!.studentId,
      idCourse: _selectedCourse!.id,
      relationship: _relationship!,
      institutionOfOrigin: _institutionController.text.trim(),
      userPhone: requiresPhone ? _phoneController.text.trim() : null,
      photoAuthorization: _photoAuth,
      healthProblem: _healthProblem,
      inclusionStudent: _inclusionStudent,
      contactImpediment: _contactImpediment,
      legalProceedings: _legalProceedings,
    );

    final certificates = <String, String>{};
    if (_healthProblem && _healthCertPath != null) {
      certificates['healthProblemCertificate'] = _healthCertPath!;
    }
    if (_inclusionStudent && _inclusionCertPath != null) {
      certificates['inclusionStudentCertificate'] = _inclusionCertPath!;
    }
    if (_contactImpediment && _contactCertPath != null) {
      certificates['contactImpedimentCertificate'] = _contactCertPath!;
    }
    if (_legalProceedings && _legalCertPath != null) {
      certificates['legalProceedingsCertificate'] = _legalCertPath!;
    }

    final success = await regProvider.submitRegistration(
      token: auth.token!,
      request: request,
      certificates: certificates,
    );

    if (!mounted) return;

    if (success) {
      setState(() {
        _selectedStudent = null;
        _selectedCourse = null;
      });
      ToastService.success('¡Inscripción enviada exitosamente!');
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      } else {
        Navigator.pushReplacementNamed(context, AppRoutes.myInscriptions);
      }
    } else {
      final fieldErrors = regProvider.fieldErrors;
      if (fieldErrors.containsKey('occupation') ||
          fieldErrors.containsKey('education_level')) {
        ToastService.error('Debés completar tu perfil antes de iniciar una inscripción.');
        Navigator.pushNamed(context, AppRoutes.completeProfile);
      } else {
        ToastService.error(regProvider.errorMessage ?? 'Error al enviar la solicitud');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final courseProv = context.watch<CourseProvider>();
    final studentProv = context.watch<StudentProvider>();
    final regProv = context.watch<RegistrationProvider>();
    final auth = context.watch<AuthProvider>();

    final requiresPhone =
        !(auth.currentUser?.user.userPhone?.isNotEmpty == true);

    final formValid = _selectedStudent != null &&
        _selectedCourse != null &&
        (_relationship?.isNotEmpty == true) &&
        !(requiresPhone && _phoneController.text.trim().isEmpty);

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
                    if (courseProv.errorMessage != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(
                          'Error al cargar cursos: ${courseProv.errorMessage}',
                          style: const TextStyle(color: Colors.red),
                        ),
                      )
                    else if (courseProv.availableCourses.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(
                          'No hay cursos disponibles cargados para el ciclo lectivo $_selectedYear.',
                          style: const TextStyle(color: Colors.orange),
                        ),
                      ),
                    AcademicSelectionSection(
                      students: studentProv.myStudents,
                      courses: courseProv.availableCourses,
                      selectedStudent: _selectedStudent,
                      selectedCourse: _selectedCourse,
                      availableYears: _availableYears,
                      selectedYear: _selectedYear,
                      onYearChanged: (val) {
                        if (val != null && val != _selectedYear) {
                          setState(() {
                            _selectedYear = val;
                            _selectedCourse = null;
                          });
                          context
                              .read<CourseProvider>()
                              .fetchAvailableCourses(auth, val);
                        }
                      },
                      onStudentChanged: (val) =>
                          setState(() => _selectedStudent = val),
                      onCourseChanged: (val) =>
                          setState(() => _selectedCourse = val),
                    ),
                    const SizedBox(height: 16),
                    HealthDetailsSection(
                      institutionController: _institutionController,
                      relationship: _relationship,
                      onRelationshipChanged: (val) =>
                          setState(() => _relationship = val),
                      requiresPhone: requiresPhone,
                      phoneController: _phoneController,
                      photoAuth: _photoAuth,
                      onPhotoAuthChanged: (val) =>
                          setState(() => _photoAuth = val),
                      healthProblem: _healthProblem,
                      onHealthChanged: (val) =>
                          setState(() => _healthProblem = val),
                      healthCertName: _fileName(_healthCertPath),
                      onPickHealthCert: _pickHealthCert,
                      inclusionStudent: _inclusionStudent,
                      onInclusionChanged: (val) =>
                          setState(() => _inclusionStudent = val),
                      inclusionCertName: _fileName(_inclusionCertPath),
                      onPickInclusionCert: _pickInclusionCert,
                      contactImpediment: _contactImpediment,
                      onContactChanged: (val) =>
                          setState(() => _contactImpediment = val),
                      contactCertName: _fileName(_contactCertPath),
                      onPickContactCert: _pickContactCert,
                      legalProceedings: _legalProceedings,
                      onLegalChanged: (val) =>
                          setState(() => _legalProceedings = val),
                      legalCertName: _fileName(_legalCertPath),
                      onPickLegalCert: _pickLegalCert,
                    ),
                    const SizedBox(height: 24),
                    CustomButton(
                      text: 'ENVIAR SOLICITUD',
                      loading: regProv.isLoading,
                      enabled: formValid,
                      onPressed: _submit,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
