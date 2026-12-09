import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/theme/app_theme.dart';
import '../../core/services/toast_service.dart';
import '../../data/models/course/course_response_model.dart';
import '../../data/models/inscription/inscription_detail_response_model.dart';
import '../../data/providers/auth_provider.dart';
import '../../data/providers/registration_provider.dart';
import '../widget/custom_appbar.dart';
import '../widget/custom_button.dart';
import 'edit_inscription_page.dart';
import 'reassignment_proposal_page.dart';

/// 8/12/2026
import 'dart:io';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';



class InscriptionDetailPage extends StatefulWidget {
  final String registrationId;
  final InscriptionDetailResponseModel? initialDetail;

  const InscriptionDetailPage({
    super.key,
    required this.registrationId,
    this.initialDetail,
  });

  @override
  State<InscriptionDetailPage> createState() => _InscriptionDetailPageState();
}

class _InscriptionDetailPageState extends State<InscriptionDetailPage> {
  InscriptionDetailResponseModel? _detail;
  bool _wasModified = false;

  @override
  void initState() {
    super.initState();
    _detail = widget.initialDetail;
    if (_detail == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadDetail();
      });
    }
  }

  Future<void> _loadDetail() async {
    final token = context.read<AuthProvider>().token;
    if (token == null) return;
    final fetched = await context
        .read<RegistrationProvider>()
        .fetchRegistrationDetail(token, widget.registrationId);
    if (fetched != null && mounted) {
      setState(() {
        _detail = fetched;
      });
    }
  }

  String _normalizeStatus(String status) => status.toUpperCase().trim();

  bool _isPending(String status) {
    final s = _normalizeStatus(status);
    return s == 'PENDING' || s == 'PENDIENTE';
  }

  bool _isObserved(String status) {
    final s = _normalizeStatus(status);
    return s == 'OBSERVED' || s == 'OBSERVADA' || s == 'OBSERVADO';
  }

  bool _isProposedReassignment(String status) {
    final s = _normalizeStatus(status);
    return s == 'PROPOSED_REASSIGNMENT' ||
        s == 'REASSIGNED' ||
        s == 'REASIGNADA' ||
        s == 'REASIGNADO' ||
        s == 'REASSIGNMENT_PROPOSED' ||
        s == 'PROPUESTA_REASIGNACION';
  }

  bool _isApproved(String status) {
    final s = _normalizeStatus(status);
    return s == 'APPROVED' || s == 'APROBADA' || s == 'APROBADO';
  }

  bool _isRejected(String status) {
    final s = _normalizeStatus(status);
    return s == 'REJECTED' || s == 'RECHAZADA' || s == 'RECHAZADO';
  }

  String _formatCycle(String cycle) {
    switch (cycle.toLowerCase().trim()) {
      case 'basic':
        return 'Ciclo Básico';
      case 'upper':
      case 'superior':
        return 'Ciclo Superior';
      default:
        return cycle;
    }
  }

  String _formatShift(String shift) {
    switch (shift.toLowerCase().trim()) {
      case 'morning':
        return 'Mañana';
      case 'afternoon':
        return 'Tarde';
      case 'evening':
      case 'night':
        return 'Vespertino / Noche';
      default:
        return shift;
    }
  }

  String _formatSpeciality(String? speciality) {
    if (speciality == null || speciality.trim().isEmpty) return 'Ciclo Básico / General';
    switch (speciality.toLowerCase().trim()) {
      case 'basic':
        return 'Básico';
      case 'informatics':
        return 'Informática';
      case 'electromechanics':
        return 'Electromecánica';
      case 'electronics':
        return 'Electrónica';
      default:
        return speciality;
    }



  }


  Future<void> _handleDownloadReceipt(String registrationId) async {
    final token = context.read<AuthProvider>().token;
    if (token == null) {
      ToastService.error('Sesión no válida. Volvé a iniciar sesión.');
      return;
    }

    final provider = context.read<RegistrationProvider>();
    final bytes = await provider.downloadReceipt(
      token: token,
      registrationId: registrationId,
    );

    if (!mounted) return;

    if (bytes == null) {
      ToastService.error(
        provider.receiptErrorMessage ?? 'No se pudo descargar el comprobante.',
      );
      return;
    }

    try {
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/comprobante-inscripcion-$registrationId.pdf');
      await file.writeAsBytes(bytes, flush: true);

      final result = await OpenFilex.open(file.path);
      if (result.type != ResultType.done && mounted) {
        ToastService.info('Comprobante guardado en: ${file.path}');
      }
    } catch (_) {
      if (mounted) {
        ToastService.error(
          'El PDF se descargó, pero no se pudo abrir en este dispositivo.',
        );
      }
    }
  }
   /// 8/12
  Future<void> _handleSendReceiptEmail(String registrationId) async {
    final token = context.read<AuthProvider>().token;
    if (token == null) {
      ToastService.error('Sesión no válida. Volvé a iniciar sesión.');
      return;
    }

    final provider = context.read<RegistrationProvider>();
    final message = await provider.sendReceiptEmail(
      token: token,
      registrationId: registrationId,
    );

    if (!mounted) return;

    if (message != null) {
      ToastService.success(message);
    } else {
      ToastService.error(
        provider.receiptErrorMessage ??
            'No se pudo enviar el comprobante por correo.',
      );
    }
  }



  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          Navigator.of(context).pop(_wasModified);
        }
      },
      child: Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        appBar: const CustomAppBar(title: 'Detalle de Inscripción'),
        body: Consumer<RegistrationProvider>(
          builder: (context, provider, _) {
            if (provider.isLoadingDetail && _detail == null) {
              return const Center(child: CircularProgressIndicator());
            }

            if (provider.detailErrorMessage != null && _detail == null) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 64,
                        color: Colors.redAccent,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'No se pudo cargar el detalle',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textMain,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        provider.detailErrorMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 20),
                      CustomButton(
                        text: 'Reintentar',
                        onPressed: _loadDetail,
                      ),
                    ],
                  ),
                ),
              );
            }

            final detail = _detail ?? provider.currentDetail;
            if (detail == null) {
              return const Center(
                child: Text(
                  'No hay datos disponibles para esta inscripción.',
                  style: TextStyle(color: AppTheme.textMain),
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: _loadDetail,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildStatusBanner(detail.status),
                    const SizedBox(height: 16),
                    _buildSectionCard(
                      title: 'Datos del Alumno',
                      icon: Icons.person_outline,
                      child: Column(
                        children: [
                          _buildInfoRow(
                            'Nombre completo',
                            '${detail.student.firstName} ${detail.student.lastName}',
                          ),
                          _buildInfoRow(
                            'CUIL',
                            detail.student.studentCuil.isNotEmpty
                                ? detail.student.studentCuil
                                : 'No informado',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildSectionCard(
                      title: 'Curso Solicitado',
                      icon: Icons.school_outlined,
                      child: _buildCourseDetails(detail.course),
                    ),
                    const SizedBox(height: 16),
                    _buildSectionCard(
                      title: 'Datos de la Solicitud',
                      icon: Icons.assignment_outlined,
                      child: Column(
                        children: [
                          _buildInfoRow(
                            'Vínculo',
                            detail.relationship?.isNotEmpty == true
                                ? detail.relationship!
                                : 'No informado',
                          ),
                          _buildInfoRow(
                            'Institución de origen',
                            detail.institutionOfOrigin?.isNotEmpty == true
                                ? detail.institutionOfOrigin!
                                : 'No informada',
                          ),
                          _buildInfoRow(
                            'Autorización de imagen',
                            detail.photoAuthorization ? 'Sí' : 'No',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildSectionCard(
                      title: 'Condiciones Especiales y Certificados',
                      icon: Icons.medical_information_outlined,
                      child: Column(
                        children: [
                          _buildConditionRow(
                            label: 'Problemas de salud',
                            active: detail.healthProblem,
                            hasCert: detail.hasHealthProblemCertificate,
                            certMessage: detail.healthProblemCertificateMessage,
                          ),
                          const Divider(height: 20),
                          _buildConditionRow(
                            label: 'Estudiante en inclusión',
                            active: detail.inclusionStudent,
                            hasCert: detail.hasInclusionStudentCertificate,
                            certMessage:
                                detail.inclusionStudentCertificateMessage,
                          ),
                          const Divider(height: 20),
                          _buildConditionRow(
                            label: 'Impedimento de contacto',
                            active: detail.contactImpediment,
                            hasCert: detail.hasContactImpedimentCertificate,
                            certMessage:
                                detail.contactImpedimentCertificateMessage,
                          ),
                          const Divider(height: 20),
                          _buildConditionRow(
                            label: 'Procesos judiciales',
                            active: detail.legalProceedings,
                            hasCert: detail.hasLegalProceedingsCertificate,
                            certMessage:
                                detail.legalProceedingsCertificateMessage,
                          ),
                        ],
                      ),
                    ),
                    ..._buildStatusSpecificSections(detail),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  List<Widget> _buildStatusSpecificSections(
    InscriptionDetailResponseModel detail,
  ) {
    if (_isPending(detail.status)) {
      // PENDING: sin campos adicionales de resolución
      return const [];
    }

    if (_isObserved(detail.status)) {
      return [
        const SizedBox(height: 16),
        _buildSectionCard(
          title: 'Observaciones de Secretaría',
          icon: Icons.warning_amber_rounded,
          borderColor: AppTheme.accentColor,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInfoBlock('Observaciones', detail.observations),
              const Divider(height: 20),
              _buildInfoBlock('Materias pendientes', detail.pendingSubjects),
              const Divider(height: 20),
              _buildInfoBlock(
                'Documentación faltante',
                detail.missingDocumentation,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        CustomButton(
          text: 'Editar Inscripción',
          activeColor: AppTheme.accentColor,
          onPressed: () async {
            final updated = await Navigator.push<bool>(
              context,
              MaterialPageRoute(
                builder: (_) => EditInscriptionPage(
                  registrationId: detail.id,
                  initialDetail: detail,
                ),
              ),
            );
            if (updated == true && mounted) {
              setState(() => _wasModified = true);
              await _loadDetail();
            }
          },
        ),
      ];
    }

    if (_isProposedReassignment(detail.status)) {
      return [
        const SizedBox(height: 16),
        _buildSectionCard(
          title: 'Curso Propuesto (Reasignación)',
          icon: Icons.swap_horiz_rounded,
          borderColor: AppTheme.accentColor,
          child: detail.proposedCourse != null
              ? _buildCourseDetails(
                  detail.proposedCourse!,
                  showId: true,
                )
              : const Text(
                  'No especificado.',
                  style: TextStyle(color: Colors.grey),
                ),
        ),
        const SizedBox(height: 16),
        _buildSectionCard(
          title: 'Resolución y Motivos',
          icon: Icons.comment_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInfoBlock(
                'Motivo de reasignación',
                detail.reassignmentReason,
              ),
              const Divider(height: 20),
              _buildInfoBlock('Observaciones', detail.observations),
              const Divider(height: 20),
              _buildInfoBlock('Materias pendientes', detail.pendingSubjects),
              const Divider(height: 20),
              _buildInfoBlock(
                'Documentación faltante',
                detail.missingDocumentation,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        CustomButton(
          text: 'Responder Propuesta',
          activeColor: AppTheme.primaryColor,
          onPressed: () async {
            final updated = await Navigator.push<bool>(
              context,
              MaterialPageRoute(
                builder: (_) => ReassignmentProposalPage(
                  registrationId: detail.id,
                ),
              ),
            );
            if (updated == true && mounted) {
              setState(() => _wasModified = true);
              await _loadDetail();
            }
          },
        ),
      ];
    }

    if (_isApproved(detail.status)) {
      return [
        const SizedBox(height: 16),
        _buildSectionCard(
          title: 'Datos de Legajo y Resolución',
          icon: Icons.verified_outlined,
          borderColor: Colors.green,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInfoRow(
                'N° de Legajo',
                detail.fileNumber?.isNotEmpty == true
                    ? detail.fileNumber!
                    : 'No asignado',
              ),
              _buildInfoRow(
                'Libro',
                detail.book?.isNotEmpty == true ? detail.book! : 'No asignado',
              ),
              _buildInfoRow(
                'Folio',
                detail.folio?.isNotEmpty == true
                    ? detail.folio!
                    : 'No asignado',
              ),
              const Divider(height: 20),
              _buildInfoBlock('Observaciones', detail.observations),
              const Divider(height: 20),
              _buildInfoBlock('Materias pendientes', detail.pendingSubjects),
              const Divider(height: 20),
              _buildInfoBlock(
                'Documentación faltante',
                detail.missingDocumentation,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Consumer<RegistrationProvider>(
          builder: (context, regProvider, _) {
            final isBusy =
                regProvider.isDownloadingReceipt || regProvider.isSendingReceipt;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 50,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: isBusy
                        ? null
                        : () => _handleDownloadReceipt(detail.id),
                    icon: regProvider.isDownloadingReceipt
                        ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: Colors.white,
                      ),
                    )
                        : const Icon(Icons.download_rounded),
                    label: Text(
                      regProvider.isDownloadingReceipt
                          ? 'Descargando comprobante...'
                          : 'Descargar comprobante',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
               /* const SizedBox(height: 12),
                SizedBox(
                  height: 48,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.primaryColor,
                      side: const BorderSide(
                        color: AppTheme.primaryColor,
                        width: 1.4,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: isBusy
                        ? null
                        : () => _handleSendReceiptEmail(detail.id),
                    icon: regProvider.isSendingReceipt
                        ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppTheme.primaryColor,
                      ),
                    )
                        : const Icon(Icons.email_outlined),
                    label: Text(
                      regProvider.isSendingReceipt
                          ? 'Enviando correo...'
                          : 'Enviar por correo electrónico',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),*/
              ],
            );
          },
        ),
      ];
    }

    if (_isRejected(detail.status)) {
      return [
        const SizedBox(height: 16),
        _buildSectionCard(
          title: 'Detalle de Resolución',
          icon: Icons.cancel_outlined,
          borderColor: Colors.redAccent,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInfoBlock('Observaciones', detail.observations),
              const Divider(height: 20),
              _buildInfoBlock('Materias pendientes', detail.pendingSubjects),
              const Divider(height: 20),
              _buildInfoBlock(
                'Documentación faltante',
                detail.missingDocumentation,
              ),
            ],
          ),
        ),
      ];
    }

    return const [];
  }

  Widget _buildStatusBanner(String status) {
    Color color;
    IconData icon;
    String title;
    String subtitle;

    if (_isApproved(status)) {
      color = Colors.green;
      icon = Icons.check_circle_outline;
      title = 'Inscripción Aprobada';
      subtitle = 'La vacante del alumno ha sido confirmada.';
    } else if (_isObserved(status)) {
      color = AppTheme.accentColor;
      icon = Icons.warning_amber_rounded;
      title = 'Solicitud Observada';
      subtitle = 'Secretaría requiere correcciones o documentación.';
    } else if (_isProposedReassignment(status)) {
      color = AppTheme.accentColor;
      icon = Icons.swap_horiz_rounded;
      title = 'Propuesta de Reasignación';
      subtitle = 'Se ha ofrecido una vacante en un curso alternativo.';
    } else if (_isRejected(status)) {
      color = Colors.redAccent;
      icon = Icons.cancel_outlined;
      title = 'Solicitud Rechazada';
      subtitle = 'El trámite ha finalizado sin asignación de vacante.';
    } else {
      color = AppTheme.primaryColor;
      icon = Icons.hourglass_top_rounded;
      title = 'Solicitud Pendiente';
      subtitle = 'Tu solicitud está en espera de revisión por secretaría.';
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color, width: 1.5),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.textMain,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required Widget child,
    Color? borderColor,
  }) {
    return Card(
      elevation: 2,
      color: AppTheme.surfaceColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: borderColor != null
            ? BorderSide(color: borderColor, width: 1.5)
            : BorderSide.none,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: borderColor ?? AppTheme.primaryColor, size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textMain,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildCourseDetails(
    CourseResponseModel course, {
    bool showId = false,
  }) {
    return Column(
      children: [
        if (showId && course.id.isNotEmpty) _buildInfoRow('ID de Curso', course.id),
        _buildInfoRow('Ciclo lectivo', '${course.year}'),
        _buildInfoRow('Año de estudio', '${course.studyYear}°'),
        _buildInfoRow('División', '${course.division}°'),
        _buildInfoRow('Ciclo', _formatCycle(course.cycle)),
        _buildInfoRow('Turno', _formatShift(course.shift)),
        _buildInfoRow('Especialidad', _formatSpeciality(course.speciality)),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 145,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.grey,
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppTheme.textMain,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConditionRow({
    required String label,
    required bool active,
    required bool hasCert,
    String? certMessage,
  }) {
    final certText = certMessage?.isNotEmpty == true
        ? certMessage!
        : (hasCert ? 'Certificado adjunto.' : 'Sin certificado adjunto.');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppTheme.textMain,
                fontSize: 14,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: active
                    ? AppTheme.primaryColor.withValues(alpha: 0.12)
                    : Colors.grey.shade200,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                active ? 'Sí' : 'No',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: active ? AppTheme.primaryColor : Colors.grey.shade700,
                ),
              ),
            ),
          ],
        ),
        if (active || hasCert) ...[
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(
                hasCert ? Icons.check_circle_outline : Icons.info_outline,
                size: 15,
                color: hasCert ? Colors.green : Colors.grey,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  certText,
                  style: TextStyle(
                    fontSize: 12,
                    color: hasCert ? Colors.green.shade700 : Colors.grey.shade700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildInfoBlock(String title, String? value) {
    final text = (value != null && value.trim().isNotEmpty)
        ? value.trim()
        : 'Sin especificar';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.grey,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          text,
          style: TextStyle(
            color: (value != null && value.trim().isNotEmpty)
                ? AppTheme.textMain
                : Colors.grey,
            fontSize: 14,
            fontStyle: (value != null && value.trim().isNotEmpty)
                ? FontStyle.normal
                : FontStyle.italic,
          ),
        ),
      ],
    );
  }
}
