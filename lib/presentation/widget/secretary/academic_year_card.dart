import 'package:flutter/material.dart';
import '../../../config/theme/app_theme.dart';

class AcademicYearCard extends StatelessWidget {
  final int year;
  final bool isActive;
  final VoidCallback onManageCourses;
  final VoidCallback onCloneYear;

  const AcademicYearCard({
    super.key,
    required this.year,
    required this.isActive,
    required this.onManageCourses,
    required this.onCloneYear,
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
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Ciclo Lectivo $year',
                  style: AppTheme.lightTheme.textTheme.headlineMedium?.copyWith(
                    fontSize: 20,
                  ),
                ),
                Icon(
                  isActive ? Icons.check_circle : Icons.history,
                  color: isActive ? Colors.green : Colors.grey,
                )
              ],
            ),
            const SizedBox(height: 8),
            Text(
              isActive ? 'Estado: En curso / Activo' : 'Estado: Histórico',
              style: AppTheme.lightTheme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: onManageCourses,
                    child: const Text('Gestionar Cursos'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onCloneYear,
                    icon: const Icon(Icons.copy),
                    label: const Text('Clonar para próximo año', textAlign: TextAlign.center,),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}