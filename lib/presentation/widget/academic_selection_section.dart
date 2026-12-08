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
  final List<int>? availableYears;
  final int? selectedYear;
  final ValueChanged<int?>? onYearChanged;

  const AcademicSelectionSection({
    super.key,
    required this.students,
    required this.courses,
    required this.selectedStudent,
    required this.selectedCourse,
    required this.onStudentChanged,
    required this.onCourseChanged,
    this.availableYears,
    this.selectedYear,
    this.onYearChanged,
  });

  @override
  Widget build(BuildContext context) {
    final uniqueStudents = <StudentResponseModel>[];
    final seenStudentKeys = <String>{};
    for (final student in students) {
      final key = student.studentId.isNotEmpty
          ? student.studentId
          : '${student.studentDni}_${student.firstName}_${student.lastName}';
      if (seenStudentKeys.add(key)) {
        uniqueStudents.add(student);
      }
    }

    final effectiveStudent =
        (selectedStudent != null && uniqueStudents.contains(selectedStudent))
            ? uniqueStudents.firstWhere((s) => s == selectedStudent)
            : null;

    final uniqueCourses = <CourseResponseModel>[];
    final seenCourseIds = <String>{};
    for (final course in courses) {
      if (course.id.isEmpty || seenCourseIds.add(course.id)) {
        uniqueCourses.add(course);
      }
    }

    final effectiveCourse =
        (selectedCourse != null && uniqueCourses.contains(selectedCourse))
            ? uniqueCourses.firstWhere((c) => c == selectedCourse)
            : null;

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
              key: ValueKey(effectiveStudent?.studentId),
              initialValue: effectiveStudent,
              decoration: _inputDecoration('Seleccionar Alumno', Icons.person),
              items: uniqueStudents
                  .map((s) => DropdownMenuItem(
                        value: s,
                        child: Text('${s.firstName} ${s.lastName}'),
                      ))
                  .toList(),
              onChanged: onStudentChanged,
              validator: (val) => val == null ? 'Requerido' : null,
            ),
            const SizedBox(height: 16),
            if (availableYears != null && availableYears!.isNotEmpty) ...[
              DropdownButtonFormField<int>(
                initialValue: selectedYear,
                decoration: _inputDecoration('Ciclo Lectivo', Icons.calendar_today),
                items: availableYears!
                    .map((y) => DropdownMenuItem<int>(
                          value: y,
                          child: Text('Ciclo Lectivo $y'),
                        ))
                    .toList(),
                onChanged: onYearChanged,
                validator: (val) => val == null ? 'Requerido' : null,
              ),
              const SizedBox(height: 16),
            ],
            DropdownButtonFormField<CourseResponseModel>(
              key: ValueKey('${selectedYear}_${effectiveCourse?.id}'),
              initialValue: effectiveCourse,
              decoration: _inputDecoration('Seleccionar Curso', Icons.school),
              isExpanded: true,
              items: uniqueCourses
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
