import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/theme/app_theme.dart';
import '../../core/services/toast_service.dart';
import '../../core/validators/validator.dart';
import '../../data/models/course/course_response_model.dart';
import '../../data/models/inscription/inscription_detail_response_model.dart';
import '../../data/models/inscription/update_inscription_request_model.dart';
import '../../data/providers/auth_provider.dart';
import '../../data/providers/course_provider.dart';
import '../../data/providers/registration_provider.dart';
import '../widget/custom_appbar.dart';
import '../widget/custom_button.dart';
import '../widget/custom_textfield.dart';

class EditInscriptionPage extends StatefulWidget {
  final String registrationId;
  final InscriptionDetailResponseModel? initialDetail;

  const EditInscriptionPage({
    super.key,
    required this.registrationId,
    this.initialDetail,
  });

  @override
  State<EditInscriptionPage> createState() => _EditInscriptionPageState();
}

class _EditInscriptionPageState extends State<EditInscriptionPage> {
  static const List<String> _relationshipOptions = [
    'Padre',
    'Madre',
    'Tutor Legal',
    'Otro',
  ];

  final _formKey = GlobalKey<FormState>();

  InscriptionDetailResponseModel? _detail;
  CourseResponseModel? _selectedCourse;
  late int _selectedYear;
  late List<int> _availableYears;

  String? _relationship;
  final _institutionController = TextEditingController();
  final _phoneController = TextEditingController();

  bool _photoAuth = true;
  bool _healthProblem = false;
  bool _inclusionStudent = false;
  bool _contactImpediment = false;
  bool _legalProceedings = false;

  bool _hasServerHealthCert = false;
  bool _hasServerInclusionCert = false;
  bool _hasServerContactCert = false;
  bool _hasServerLegalCert = false;

  String? _newHealthCertPath;
  String? _newInclusionCertPath;
  String? _newContactCertPath;
  String? _newLegalCertPath;

  bool _dataInitialized = false;

  @override
  void initState() {
    super.initState();
    final currentYear = DateTime.now().year;
    _selectedYear = currentYear;
    _availableYears = [currentYear, currentYear + 1, currentYear + 2];
    if (widget.initialDetail != null) {
      _detail = widget.initialDetail;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  @override
  void dispose() {
    _institutionController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final auth = context.read<AuthProvider>();
    final token = auth.token;
    if (token == null) return;

    final courseProv = context.read<CourseProvider>();
    final regProv = context.read<RegistrationProvider>();

    if (_detail == null) {
      final fetched = await regProv.fetchRegistrationDetail(token, widget.registrationId);
      if (fetched != null && mounted) {
        _populate(fetched);
      }
    } else {
      _populate(_detail!);
    }

    if (!mounted) return;
    final targetYear = _detail?.course.year ?? _selectedYear;
    if (courseProv.loadedYear != targetYear || courseProv.availableCourses.isEmpty) {
      await courseProv.fetchAvailableCourses(auth, targetYear);
    }
  }

  void _populate(InscriptionDetailResponseModel detail) {
    if (_dataInitialized) return;
    setState(() {
      _detail = detail;
      _selectedYear = detail.course.year;
      if (!_availableYears.contains(detail.course.year)) {
        _availableYears = [..._availableYears, detail.course.year]..sort();
      }
      _relationship = detail.relationship;
      _institutionController.text = detail.institutionOfOrigin ?? '';
      _photoAuth = detail.photoAuthorization;
      _healthProblem = detail.healthProblem;
      _inclusionStudent = detail.inclusionStudent;
      _contactImpediment = detail.contactImpediment;
      _legalProceedings = detail.legalProceedings;

      _hasServerHealthCert = detail.hasHealthProblemCertificate;
      _hasServerInclusionCert = detail.hasInclusionStudentCertificate;
      _hasServerContactCert = detail.hasContactImpedimentCertificate;
      _hasServerLegalCert = detail.hasLegalProceedingsCertificate;

      final auth = context.read<AuthProvider>();
      if (_phoneController.text.isEmpty && auth.currentUser?.user.userPhone?.isNotEmpty == true) {
        _phoneController.text = auth.currentUser!.user.userPhone!;
      }

      // Si los cursos ya están cargados, buscamos el curso original
      final courses = context.read<CourseProvider>().availableCourses;
      if (courses.isNotEmpty) {
        _matchCourse(courses, detail.course);
      } else {
        _selectedCourse = detail.course;
      }

      _dataInitialized = true;
    });
  }

  void _matchCourse(List<CourseResponseModel> availableCourses, CourseResponseModel current) {
    final match = availableCourses.firstWhere(
      (c) => c.id == current.id,
      orElse: () => current,
    );
    _selectedCourse = match;
  }

  Future<String?> _pickFile() async {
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
    final path = await _pickFile();
    if (path != null && mounted) setState(() => _newHealthCertPath = path);
  }

  Future<void> _pickInclusionCert() async {
    final path = await _pickFile();
    if (path != null && mounted) setState(() => _newInclusionCertPath = path);
  }

  Future<void> _pickContactCert() async {
    final path = await _pickFile();
    if (path != null && mounted) setState(() => _newContactCertPath = path);
  }

  Future<void> _pickLegalCert() async {
    final path = await _pickFile();
    if (path != null && mounted) setState(() => _newLegalCertPath = path);
  }

  String? _fileName(String? path) {
    if (path == null) return null;
    return path.split(RegExp(r'[/\\]')).last;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedCourse == null) {
      ToastService.error('Debes seleccionar un curso');
      return;
    }

    if (_relationship == null || _relationship!.isEmpty) {
      ToastService.error('Debes seleccionar el vínculo con el alumno');
      return;
    }

    final auth = context.read<AuthProvider>();
    final token = auth.token;
    if (token == null) {
      ToastService.error('Sesión inválida');
      return;
    }

    final regProvider = context.read<RegistrationProvider>();

    final request = UpdateInscriptionRequestModel(
      idCourse: _selectedCourse!.id,
      relationship: _relationship!,
      institutionOfOrigin: _institutionController.text.trim(),
      userPhone: _phoneController.text.trim().isNotEmpty ? _phoneController.text.trim() : null,
      photoAuthorization: _photoAuth,
      healthProblem: _healthProblem,
      inclusionStudent: _inclusionStudent,
      contactImpediment: _contactImpediment,
      legalProceedings: _legalProceedings,
    );

    final certificates = <String, String>{};
    if (_healthProblem && _newHealthCertPath != null) {
      certificates['healthProblemCertificate'] = _newHealthCertPath!;
    }
    if (_inclusionStudent && _newInclusionCertPath != null) {
      certificates['inclusionStudentCertificate'] = _newInclusionCertPath!;
    }
    if (_contactImpediment && _newContactCertPath != null) {
      certificates['contactImpedimentCertificate'] = _newContactCertPath!;
    }
    if (_legalProceedings && _newLegalCertPath != null) {
      certificates['legalProceedingsCertificate'] = _newLegalCertPath!;
    }

    final success = await regProvider.updateRegistration(
      token: token,
      registrationId: widget.registrationId,
      request: request,
      certificates: certificates,
    );

    if (!mounted) return;

    if (success) {
      ToastService.success('Solicitud actualizada con éxito');
      Navigator.pop(context, true);
    } else {
      ToastService.error(regProvider.updateErrorMessage ?? 'Error al actualizar la solicitud');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: const CustomAppBar(title: 'Editar Inscripción'),
      body: Consumer2<RegistrationProvider, CourseProvider>(
        builder: (context, regProv, courseProv, _) {
          if (regProv.isLoadingDetail && _detail == null) {
            return const Center(child: CircularProgressIndicator());
          }

          if (regProv.detailErrorMessage != null && _detail == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 64, color: Colors.redAccent),
                    const SizedBox(height: 16),
                    Text(
                      'No se pudo cargar la inscripción: ${regProv.detailErrorMessage}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppTheme.textMain, fontSize: 16),
                    ),
                    const SizedBox(height: 24),
                    CustomButton(
                      text: 'Reintentar',
                      onPressed: _loadData,
                    ),
                  ],
                ),
              ),
            );
          }

          if (_detail == null) {
            return const Center(child: CircularProgressIndicator());
          }

          // Si los cursos acaban de cargarse y no teníamos match preciso:
          final courses = courseProv.availableCourses;
          if (courses.isNotEmpty && _selectedCourse != null && !courses.any((c) => c.id == _selectedCourse!.id)) {
            _matchCourse(courses, _detail!.course);
          }

          final isObserved = _detail!.status.toUpperCase() == 'OBSERVED';
          final courseItems = courses.isNotEmpty
              ? courses
              : (_selectedCourse != null
                  ? [_selectedCourse!]
                  : <CourseResponseModel>[]);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (isObserved) ...[
                    _buildObservationBanner(),
                    const SizedBox(height: 16),
                  ],
                  _buildStudentCard(),
                  const SizedBox(height: 16),
                  _buildAcademicCard(courseItems),
                  const SizedBox(height: 16),
                  _buildGeneralDataCard(),
                  const SizedBox(height: 16),
                  _buildConditionsAndCertificatesCard(),
                  const SizedBox(height: 24),
                  CustomButton(
                    text: 'Guardar Cambios',
                    loading: regProv.isUpdating,
                    onPressed: _save,
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildObservationBanner() {
    return Card(
      elevation: 0,
      color: AppTheme.accentColor.withValues(alpha: 0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppTheme.accentColor, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: AppTheme.accentColor, size: 26),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Solicitud Observada por Secretaría',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textMain,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Por favor corrige la siguiente información requerida por la institución antes de volver a enviar:',
              style: TextStyle(fontSize: 13, color: AppTheme.textMain),
            ),
            const SizedBox(height: 10),
            if (_detail?.observations != null && _detail!.observations!.isNotEmpty) ...[
              Text(
                '• Observaciones: ${_detail!.observations}',
                style: const TextStyle(fontWeight: FontWeight.w600, color: AppTheme.textMain),
              ),
              const SizedBox(height: 4),
            ],
            if (_detail?.pendingSubjects != null && _detail!.pendingSubjects!.isNotEmpty) ...[
              Text(
                '• Materias adeudadas: ${_detail!.pendingSubjects}',
                style: const TextStyle(color: AppTheme.textMain),
              ),
              const SizedBox(height: 4),
            ],
            if (_detail?.missingDocumentation != null && _detail!.missingDocumentation!.isNotEmpty) ...[
              Text(
                '• Documentación faltante: ${_detail!.missingDocumentation}',
                style: const TextStyle(color: AppTheme.textMain),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStudentCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  backgroundColor: AppTheme.primaryColor,
                  child: Icon(Icons.person, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_detail!.student.firstName} ${_detail!.student.lastName}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textMain,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'CUIL: ${_detail!.student.studentCuil}',
                        style: const TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                _buildStatusChip(_detail!.status),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                children: [
                  Icon(Icons.lock_outline, size: 16, color: Colors.grey),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'El alumno original se conserva y no puede modificarse en esta solicitud.',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAcademicCard(List<CourseResponseModel> courses) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '1. Curso Solicitado',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppTheme.textMain),
            ),
            const SizedBox(height: 8),
            const Text(
              'Puedes cambiar el curso o turno si fuera necesario:',
              style: TextStyle(fontSize: 13, color: Colors.grey),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<int>(
              initialValue: _selectedYear,
              decoration: InputDecoration(
                labelText: 'Ciclo Lectivo',
                prefixIcon: const Icon(Icons.calendar_today, color: AppTheme.primaryColor),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
              items: _availableYears
                  .map((y) => DropdownMenuItem<int>(
                        value: y,
                        child: Text('Ciclo Lectivo $y'),
                      ))
                  .toList(),
              onChanged: (val) {
                if (val != null && val != _selectedYear) {
                  setState(() {
                    _selectedYear = val;
                    _selectedCourse = null;
                  });
                  final auth = context.read<AuthProvider>();
                  context.read<CourseProvider>().fetchAvailableCourses(auth, val);
                }
              },
              validator: (val) => val == null ? 'Selecciona un ciclo lectivo' : null,
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<CourseResponseModel>(
              key: ValueKey(_selectedYear),
              initialValue: _selectedCourse,
              decoration: InputDecoration(
                labelText: 'Curso a postular',
                prefixIcon: const Icon(Icons.school, color: AppTheme.primaryColor),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
              isExpanded: true,
              items: courses.map((c) {
                return DropdownMenuItem<CourseResponseModel>(
                  value: c,
                  child: Text(
                    c.displayName,
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedCourse = val);
              },
              validator: (val) => val == null ? 'Selecciona un curso' : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGeneralDataCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '2. Datos de la Solicitud',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppTheme.textMain),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _relationship,
              decoration: InputDecoration(
                labelText: 'Vínculo con el alumno',
                prefixIcon: const Icon(Icons.family_restroom, color: AppTheme.primaryColor),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
              items: _relationshipOptions
                  .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                  .toList(),
              onChanged: (val) => setState(() => _relationship = val),
              validator: (val) => val == null || val.isEmpty ? 'Requerido' : null,
            ),
            const SizedBox(height: 14),
            CustomTextField(
              controller: _institutionController,
              label: 'Institución de origen (opcional)',
              icon: Icons.account_balance_outlined,
            ),
            const SizedBox(height: 14),
            CustomTextField(
              controller: _phoneController,
              label: 'Teléfono de contacto',
              icon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              validator: (val) {
                if (val != null && val.trim().isNotEmpty) {
                  return Validators.telefono(val.trim());
                }
                return null;
              },
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'Autorización de imagen institucional',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: AppTheme.textMain),
              ),
              subtitle: const Text(
                'Permite a la institución utilizar imágenes educativas del alumno.',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              value: _photoAuth,
              activeThumbColor: AppTheme.primaryColor,
              onChanged: (val) => setState(() => _photoAuth = val),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConditionsAndCertificatesCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '3. Aspectos Médicos, Inclusión y Legales',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppTheme.textMain),
            ),
            const SizedBox(height: 6),
            const Text(
              'Puedes conservar la documentación ya adjunta, reemplazarla por un nuevo archivo o darla de baja si ya no aplica.',
              style: TextStyle(fontSize: 13, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            _buildConditionItem(
              title: '¿Presenta problemas de salud?',
              subtitle: 'Alergias, asma, medicación crónica, etc.',
              value: _healthProblem,
              onChanged: (val) => setState(() {
                _healthProblem = val;
                if (!val) _newHealthCertPath = null;
              }),
              hasServerCert: _hasServerHealthCert,
              newCertPath: _newHealthCertPath,
              onPickNewCert: _pickHealthCert,
              onClearNewCert: () => setState(() => _newHealthCertPath = null),
            ),
            _buildConditionItem(
              title: '¿Es estudiante en inclusión?',
              subtitle: 'Requiere acompañamiento pedagógico específico.',
              value: _inclusionStudent,
              onChanged: (val) => setState(() {
                _inclusionStudent = val;
                if (!val) _newInclusionCertPath = null;
              }),
              hasServerCert: _hasServerInclusionCert,
              newCertPath: _newInclusionCertPath,
              onPickNewCert: _pickInclusionCert,
              onClearNewCert: () => setState(() => _newInclusionCertPath = null),
            ),
            _buildConditionItem(
              title: '¿Existe impedimento de contacto?',
              subtitle: 'Medidas cautelares o restricciones judiciales vigentes.',
              value: _contactImpediment,
              onChanged: (val) => setState(() {
                _contactImpediment = val;
                if (!val) _newContactCertPath = null;
              }),
              hasServerCert: _hasServerContactCert,
              newCertPath: _newContactCertPath,
              onPickNewCert: _pickContactCert,
              onClearNewCert: () => setState(() => _newContactCertPath = null),
            ),
            _buildConditionItem(
              title: '¿Posee causas o procesos judiciales?',
              subtitle: 'Actuaciones judiciales o tutelares en curso.',
              value: _legalProceedings,
              onChanged: (val) => setState(() {
                _legalProceedings = val;
                if (!val) _newLegalCertPath = null;
              }),
              hasServerCert: _hasServerLegalCert,
              newCertPath: _newLegalCertPath,
              onPickNewCert: _pickLegalCert,
              onClearNewCert: () => setState(() => _newLegalCertPath = null),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConditionItem({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    required bool hasServerCert,
    required String? newCertPath,
    required VoidCallback onPickNewCert,
    required VoidCallback onClearNewCert,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: AppTheme.textMain),
            ),
            subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            value: value,
            activeThumbColor: AppTheme.primaryColor,
            onChanged: onChanged,
          ),
          if (value) ...[
            const Divider(),
            const SizedBox(height: 4),
            if (newCertPath != null) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.attach_file, color: AppTheme.primaryColor, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Nuevo archivo seleccionado:',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                          Text(
                            _fileName(newCertPath) ?? '',
                            style: const TextStyle(fontSize: 13, color: AppTheme.textMain),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      tooltip: 'Quitar selección de archivo',
                      onPressed: onClearNewCert,
                    ),
                  ],
                ),
              ),
            ] else if (hasServerCert) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle_outline, color: Colors.green, size: 20),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Certificado ya adjunto en el sistema',
                        style: TextStyle(fontSize: 13, color: Colors.green, fontWeight: FontWeight.w500),
                      ),
                    ),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.primaryColor,
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        visualDensity: VisualDensity.compact,
                      ),
                      icon: const Icon(Icons.upload_file, size: 16),
                      label: const Text('Reemplazar', style: TextStyle(fontSize: 12)),
                      onPressed: onPickNewCert,
                    ),
                  ],
                ),
              ),
            ] else ...[
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.primaryColor,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                ),
                icon: const Icon(Icons.attach_file, size: 18),
                label: const Text('Adjuntar certificado (PDF/imagen <= 5MB)', style: TextStyle(fontSize: 12)),
                onPressed: onPickNewCert,
              ),
            ],
          ] else if (hasServerCert) ...[
            const SizedBox(height: 4),
            const Text(
              '⚠️ Al guardar con esta opción desactivada, el certificado previo quedará eliminado en el sistema.',
              style: TextStyle(fontSize: 12, color: Colors.orange),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color color;
    String label;
    final s = status.toUpperCase().trim();
    switch (s) {
      case 'APPROVED':
      case 'APROBADA':
      case 'APROBADO':
        color = Colors.green;
        label = 'Aprobada';
        break;
      case 'REJECTED':
      case 'RECHAZADA':
      case 'RECHAZADO':
        color = Colors.red;
        label = 'Rechazada';
        break;
      case 'OBSERVED':
      case 'OBSERVADA':
      case 'OBSERVADO':
        color = Colors.orange;
        label = 'Observada';
        break;
      default:
        color = Colors.blue;
        label = 'Pendiente';
        break;
    }

    return Chip(
      label: Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)),
      backgroundColor: color,
      padding: const EdgeInsets.symmetric(horizontal: 4),
    );
  }
}
