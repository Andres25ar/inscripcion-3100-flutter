import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../config/routes/app_routes.dart';
import '../../config/theme/app_theme.dart';
import '../../data/models/inscription/inscription_response_model.dart';
import '../../data/providers/auth_provider.dart';
import '../../data/providers/registration_provider.dart';
import 'edit_inscription_page.dart';
import 'inscription_detail_page.dart';
import 'reassignment_proposal_page.dart';
import '../widget/app_drawer.dart';
import '../widget/custom_appbar.dart';

enum _InscriptionAction {
  viewDetails,
  edit,
  acceptReassignment,
}

class MyInscriptionsPage extends StatefulWidget {
  const MyInscriptionsPage({super.key});

  @override
  State<MyInscriptionsPage> createState() => _MyInscriptionsPageState();
}

class _MyInscriptionsPageState extends State<MyInscriptionsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      context.read<RegistrationProvider>().fetchMyRegistrations(auth.token!);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(),
      appBar: const CustomAppBar(title: 'Mis Inscripciones'),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTheme.primaryColor,
        onPressed: () {
          Navigator.pushNamed(context, AppRoutes.newInscription);
        },
        tooltip: 'Nueva Solicitud', // Opcional, pero recomendado para accesibilidad
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Consumer<RegistrationProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.myInscriptions.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.errorMessage != null) {
            return Center(child: Text('Error: ${provider.errorMessage}'));
          }

          if (provider.myInscriptions.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.assignment_outlined, size: 80, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  const Text('No tienes inscripciones registradas.'),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: provider.myInscriptions.length,
            itemBuilder: (context, index) {
              final reg = provider.myInscriptions[index];
              return Card(
                elevation: 3,
                margin: const EdgeInsets.only(bottom: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  onTap: () => _handleAction(_InscriptionAction.viewDetails, reg),
                  title: Text(
                    '${reg.student.firstName} ${reg.student.lastName}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),
                      Text(
                        'Curso: ${reg.course.studyYear}° ${reg.course.division}° ${reg.course.formattedShift} (${reg.course.year})',
                      ),
                      Text('Fecha: ${DateFormat('dd/MM/yyyy').format(reg.registrationDate)}'),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildStatusChip(reg.status),
                      _buildOptionsMenu(reg),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  bool _canEdit(String status) {
    final s = status.toUpperCase().trim();
    if (s == 'APPROVED' ||
        s == 'APROBADA' ||
        s == 'APROBADO' ||
        s == 'REJECTED' ||
        s == 'RECHAZADA' ||
        s == 'RECHAZADO' ||
        _canAcceptReassignment(status)) {
      return false;
    }
    return true;
  }

  bool _canAcceptReassignment(String status) {
    final s = status.toUpperCase().trim();
    return s == 'REASSIGNED' ||
        s == 'REASIGNADA' ||
        s == 'REASIGNADO' ||
        s == 'REASSIGNMENT_PROPOSED' ||
        s == 'PROPUESTA_REASIGNACION' ||
        s == 'PROPOSED_REASSIGNMENT';
  }

  Widget _buildOptionsMenu(InscriptionResponseModel reg) {
    return PopupMenuButton<_InscriptionAction>(
      icon: const Icon(Icons.more_vert, color: AppTheme.textMain),
      tooltip: 'Opciones',
      onSelected: (action) => _handleAction(action, reg),
      itemBuilder: (context) {
        final List<PopupMenuEntry<_InscriptionAction>> items = [
          const PopupMenuItem<_InscriptionAction>(
            value: _InscriptionAction.viewDetails,
            child: Row(
              children: [
                Icon(Icons.visibility_outlined, size: 20, color: AppTheme.textMain),
                SizedBox(width: 12),
                Flexible(
                  child: Text(
                    'Ver detalle',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ];

        if (_canEdit(reg.status)) {
          items.add(
            const PopupMenuItem<_InscriptionAction>(
              value: _InscriptionAction.edit,
              child: Row(
                children: [
                  Icon(Icons.edit_outlined, size: 20, color: AppTheme.textMain),
                  SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      'Editar',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        if (_canAcceptReassignment(reg.status)) {
          items.add(
            const PopupMenuItem<_InscriptionAction>(
              value: _InscriptionAction.acceptReassignment,
              child: Row(
                children: [
                  Icon(Icons.check_circle_outline, size: 20, color: Colors.green),
                  SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      'Aceptar reasignación',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return items;
      },
    );
  }

  void _handleAction(_InscriptionAction action, InscriptionResponseModel reg) {
    switch (action) {
      case _InscriptionAction.viewDetails:
        Navigator.push<bool>(
          context,
          MaterialPageRoute(
            builder: (_) => InscriptionDetailPage(
              registrationId: reg.registrationId,
            ),
          ),
        ).then((updated) {
          if (updated == true && mounted) {
            final auth = context.read<AuthProvider>();
            if (auth.token != null) {
              context.read<RegistrationProvider>().fetchMyRegistrations(auth.token!);
            }
          }
        });
        break;
      case _InscriptionAction.edit:
        Navigator.push<bool>(
          context,
          MaterialPageRoute(
            builder: (_) => EditInscriptionPage(
              registrationId: reg.registrationId,
            ),
          ),
        ).then((updated) {
          if (updated == true && mounted) {
            final auth = context.read<AuthProvider>();
            if (auth.token != null) {
              context.read<RegistrationProvider>().fetchMyRegistrations(auth.token!);
            }
          }
        });
        break;
      case _InscriptionAction.acceptReassignment:
        Navigator.push<bool>(
          context,
          MaterialPageRoute(
            builder: (_) => ReassignmentProposalPage(
              registrationId: reg.registrationId,
            ),
          ),
        ).then((updated) {
          if (updated == true && mounted) {
            final auth = context.read<AuthProvider>();
            if (auth.token != null) {
              context.read<RegistrationProvider>().fetchMyRegistrations(auth.token!);
            }
          }
        });
        break;
    }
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
      case 'REASSIGNED':
      case 'REASIGNADA':
      case 'REASIGNADO':
      case 'REASSIGNMENT_PROPOSED':
      case 'PROPUESTA_REASIGNACION':
      case 'PROPOSED_REASSIGNMENT':
        color = Colors.orangeAccent;
        label = 'Reasignada';
        break;
      case 'OBSERVED':
      case 'OBSERVADA':
      case 'OBSERVADO':
      case 'DEVUELTA':
        color = Colors.cyan;
        label = 'Devuelta/Observada';
        break;
      default:
        color = Colors.purpleAccent;
        label = 'Pendiente';
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
    );
  }
}