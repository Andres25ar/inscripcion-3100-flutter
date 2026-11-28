import 'package:flutter/material.dart';
import '../../../config/theme/app_theme.dart';
// import '../../../data/models/inscription/inscription_response_model.dart';

class RegistrationCard extends StatelessWidget {
  final String registrationId;
  final String studentFullName;
  final String studentDni;
  final String institutionOfOrigin;
  final String status; // Ej: 'PENDING', 'APPROVED'

  final VoidCallback onApprove;
  final VoidCallback onReject;
  final VoidCallback onReassign;

  const RegistrationCard({
    super.key,
    required this.registrationId,
    required this.studentFullName,
    required this.studentDni,
    required this.institutionOfOrigin,
    required this.status,
    required this.onApprove,
    required this.onReject,
    required this.onReassign,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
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
                        studentFullName,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      Text('DNI: $studentDni', style: AppTheme.lightTheme.textTheme.bodyMedium),
                    ],
                  ),
                ),
                _buildStatusChip(status),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Procedencia: $institutionOfOrigin',
              style: AppTheme.lightTheme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),

            // Si está pendiente, mostramos los 3 botones
            if (status == 'PENDING')
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: onApprove,
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                      child: const Text('Aprobar'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: onReject,
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                      child: const Text('Rechazar'),
                    ),
                  ),
                ],
              ),
            if (status == 'PENDING')
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: onReassign,
                    child: const Text('Proponer Reasignación'),
                  ),
                ),
              )
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(String currentStatus) {
    Color color;
    String label;
    switch (currentStatus) {
      case 'APPROVED': color = Colors.green; label = 'Aprobado'; break;
      case 'REJECTED': color = Colors.red; label = 'Rechazado'; break;
      case 'REASSIGNED': color = AppTheme.accentColor; label = 'Reasignado'; break;
      default: color = Colors.orange; label = 'Pendiente'; break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12),
      ),
    );
  }
}