import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/theme/app_theme.dart';
import '../../core/services/toast_service.dart';
import '../../data/models/course/course_response_model.dart';
import '../../data/providers/auth_provider.dart';
import '../../data/providers/registration_provider.dart';
import '../widget/custom_appbar.dart';

class ReassignmentProposalPage extends StatefulWidget {
  final String registrationId;

  const ReassignmentProposalPage({
    super.key,
    required this.registrationId,
  });

  @override
  State<ReassignmentProposalPage> createState() =>
      _ReassignmentProposalPageState();
}

class _ReassignmentProposalPageState extends State<ReassignmentProposalPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadDetail();
    });
  }

  void _loadDetail() {
    final token = context.read<AuthProvider>().token;
    if (token != null) {
      context.read<RegistrationProvider>().fetchRegistrationDetail(
            token,
            widget.registrationId,
          );
    }
  }

  bool _isReassignmentPending(String status) {
    final s = status.toUpperCase().trim();
    return s == 'PROPOSED_REASSIGNMENT' ||
        s == 'REASSIGNED' ||
        s == 'REASIGNADA' ||
        s == 'REASIGNADO' ||
        s == 'REASSIGNMENT_PROPOSED' ||
        s == 'PROPUESTA_REASIGNACION';
  }

  Future<void> _handleResponse({required bool accept}) async {
    final title = accept ? 'Aceptar reasignación' : 'Rechazar reasignación';
    final content = accept
        ? '¿Confirmas que deseas aceptar el curso propuesto? La inscripción quedará aprobada con vacante en el nuevo curso.'
        : '¿Confirmas que deseas rechazar la propuesta? La solicitud de inscripción pasará a estado rechazada.';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          title,
          style: const TextStyle(
            color: AppTheme.textMain,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: accept ? Colors.green : Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(accept ? 'Confirmar y Aceptar' : 'Confirmar Rechazo'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final token = context.read<AuthProvider>().token;
    if (token == null) {
      ToastService.error('Sesión no válida');
      return;
    }

    final regProvider = context.read<RegistrationProvider>();
    final success = await regProvider.replyReassignment(
      token: token,
      registrationId: widget.registrationId,
      accept: accept,
    );

    if (!mounted) return;

    if (success) {
      ToastService.success(
        accept
            ? 'Propuesta de reasignación aceptada exitosamente'
            : 'Propuesta de reasignación rechazada',
      );
      Navigator.pop(context, true);
    } else {
      ToastService.error(
        regProvider.replyErrorMessage ?? 'Error al procesar la respuesta',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: const CustomAppBar(title: 'Propuesta de Reasignación'),
      body: Consumer<RegistrationProvider>(
        builder: (context, provider, child) {
          if (provider.isLoadingDetail) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.detailErrorMessage != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Colors.redAccent,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No se pudo cargar el detalle de la inscripción.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        color: AppTheme.textMain,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      provider.detailErrorMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: _loadDetail,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Reintentar'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final detail = provider.currentDetail;
          if (detail == null) {
            return const Center(
              child: Text('No hay datos disponibles para esta inscripción.'),
            );
          }

          final canReply = _isReassignmentPending(detail.status);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!canReply)
                  Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.orange.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.orange),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline, color: Colors.orange),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Esta solicitud ya no se encuentra pendiente de reasignación (Estado actual: ${detail.status}).',
                            style: const TextStyle(
                              color: AppTheme.textMain,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                // 1. Datos del Alumno
                _buildCard(
                  title: 'Datos del Alumno',
                  icon: Icons.person_outline,
                  child: Column(
                    children: [
                      _buildInfoRow('Apellido', detail.student.lastName),
                      _buildInfoRow('Nombre', detail.student.firstName),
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

                // 2. Curso Solicitado Originalmente
                _buildCard(
                  title: 'Curso Solicitado Originalmente',
                  icon: Icons.history_edu_outlined,
                  child: _buildCourseDetails(detail.course),
                ),
                const SizedBox(height: 16),

                // 3. Nuevo Curso Propuesto
                _buildCard(
                  title: 'Nuevo Curso Propuesto',
                  icon: Icons.school_outlined,
                  accentBorder: true,
                  child: detail.proposedCourse != null
                      ? _buildCourseDetails(detail.proposedCourse!)
                      : const Text(
                          'No hay curso propuesto especificado.',
                          style: TextStyle(
                            fontStyle: FontStyle.italic,
                            color: Colors.grey,
                          ),
                        ),
                ),
                const SizedBox(height: 16),

                // 4. Motivo y Observaciones
                _buildCard(
                  title: 'Motivo y Observaciones',
                  icon: Icons.comment_outlined,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildInfoBlock(
                        'Motivo de la reasignación',
                        detail.reassignmentReason,
                      ),
                      const Divider(height: 24),
                      _buildInfoBlock(
                        'Observaciones',
                        detail.observations,
                      ),
                      const Divider(height: 24),
                      _buildInfoBlock(
                        'Materias pendientes',
                        detail.pendingSubjects,
                      ),
                      const Divider(height: 24),
                      _buildInfoBlock(
                        'Documentación faltante',
                        detail.missingDocumentation,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // 5. Botones Aceptar / Rechazar
                if (canReply)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        height: 50,
                        child: ElevatedButton.icon(
                          key: const Key('btn_accept_reassignment'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: provider.isSubmittingReply
                              ? null
                              : () => _handleResponse(accept: true),
                          icon: provider.isSubmittingReply
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor:
                                        AlwaysStoppedAnimation(Colors.white),
                                  ),
                                )
                              : const Icon(Icons.check_circle_outline),
                          label: const Text(
                            'Aceptar Reasignación',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 50,
                        child: OutlinedButton.icon(
                          key: const Key('btn_reject_reassignment'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.redAccent,
                            side: const BorderSide(
                              color: Colors.redAccent,
                              width: 1.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: provider.isSubmittingReply
                              ? null
                              : () => _handleResponse(accept: false),
                          icon: const Icon(Icons.cancel_outlined),
                          label: const Text(
                            'Rechazar Reasignación',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCard({
    required String title,
    required IconData icon,
    required Widget child,
    bool accentBorder = false,
  }) {
    return Card(
      elevation: 2,
      color: AppTheme.surfaceColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: accentBorder
            ? const BorderSide(color: AppTheme.accentColor, width: 2)
            : BorderSide.none,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  size: 22,
                  color: accentBorder
                      ? AppTheme.accentColor
                      : AppTheme.primaryColor,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: accentBorder
                          ? AppTheme.accentColor
                          : AppTheme.textMain,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildCourseDetails(CourseResponseModel course) {
    return Column(
      children: [
        _buildInfoRow('Año de Estudio', '${course.studyYear}° Año'),
        _buildInfoRow('División', '${course.division}° División'),
        _buildInfoRow('Turno', _translateShift(course.shift)),
        _buildInfoRow(
          'Ciclo',
          course.cycle.toLowerCase() == 'superior'
              ? 'Ciclo Superior'
              : 'Ciclo Básico',
        ),
        if (course.speciality != null && course.speciality!.isNotEmpty)
          _buildInfoRow('Especialidad', course.speciality!),
      ],
    );
  }

  String _translateShift(String shift) {
    final s = shift.toLowerCase().trim();
    if (s == 'morning' || s == 'mañana') return 'Mañana';
    if (s == 'afternoon' || s == 'tarde') return 'Tarde';
    if (s == 'night' || s == 'vespertino' || s == 'noche') return 'Vespertino';
    return shift;
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(
                color: Color(0xFF7F8C8D),
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppTheme.textMain,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoBlock(String label, String? content) {
    final hasContent = content != null && content.trim().isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF7F8C8D),
            fontWeight: FontWeight.w500,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          hasContent ? content : 'Ninguna',
          style: TextStyle(
            color: hasContent ? AppTheme.textMain : Colors.grey,
            fontWeight: hasContent ? FontWeight.w600 : FontWeight.normal,
            fontStyle: hasContent ? FontStyle.normal : FontStyle.italic,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}
