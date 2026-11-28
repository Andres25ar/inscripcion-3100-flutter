import 'package:flutter/material.dart';

import '../../../data/models/student/student_response_model.dart';
import '../../../data/models/course/course_response_model.dart';

class AcademicSelectionSection extends StatelessWidget {
  final List<StudentResponseModel> students;
  final List<CourseResponseModel> courses;
  final StudentResponseModel? selectedStudent;
  final CourseResponseModel? selectedCourse;
  final ValueChanged<StudentResponseModel?> onStudentChanged;
  final ValueChanged<CourseResponseModel?> onCourseChanged;

  const AcademicSelectionSection({
    super.key,
    required this.students,
    required this.courses,
    required this.selectedStudent,
    required this.selectedCourse,
    required this.onStudentChanged,
    required this.onCourseChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '1. Selección Académica',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<StudentResponseModel>(
              value: selectedStudent,
              initialValue: selectedStudent,
              decoration: _inputDecoration('Seleccionar Alumno', Icons.person),
              items: students
                  .map((s) => DropdownMenuItem(
                        value: s,
                        child: Text('${s.firstName} ${s.lastName}'),
                      ))
                  .toList(),
              onChanged: onStudentChanged,
              validator: (val) => val == null ? 'Requerido' : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<CourseResponseModel>(
              value: selectedCourse,
              initialValue: selectedCourse,
              decoration: _inputDecoration('Seleccionar Curso', Icons.school),
              isExpanded: true,
              items: courses
                  .map((c) => DropdownMenuItem(
                        value: c,
                        child: Text(c.displayName),
                      ))
                  .toList(),
              onChanged: onCourseChanged,
              validator: (val) => val == null ? 'Requerido' : null,
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      prefixIcon: Icon(icon),
    );
  }
}
