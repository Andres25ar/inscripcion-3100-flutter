import 'package:flutter/material.dart';
import '../../../data/models/course/course_response_model.dart';
import '../../../config/theme/app_theme.dart';

class CourseCard extends StatelessWidget {
  final CourseResponseModel course;
  final VoidCallback onViewDetails;
  final VoidCallback onEdit;

  const CourseCard({
    super.key,
    required this.course,
    required this.onViewDetails,
    required this.onEdit,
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
            //getter de models
            Text(
              course.displayName,
              style: AppTheme.lightTheme.textTheme.headlineMedium?.copyWith(
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 8),

            //variables de spring para mostrar lugares disponibles y solicitudes pendientes
            Text(
              'Lugares Disponibles: ${course.availablePlaces}',
              style: AppTheme.lightTheme.textTheme.bodyMedium,
            ),
            Text(
              'Solicitudes Pendientes: ${course.pendingRequests}',
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                color: course.pendingRequests > 0 ? AppTheme.accentColor : Colors.grey,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: onViewDetails,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                    ),
                    child: const Text('Ver Detalles'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    onPressed: onEdit,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.primaryColor,
                      side: const BorderSide(color: AppTheme.primaryColor),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text('Editar'),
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