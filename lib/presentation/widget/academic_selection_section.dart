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
            _CourseSearchDropdown(
              key: ValueKey('${selectedYear}_${effectiveCourse?.id}'),
              courses: uniqueCourses,
              selectedCourse: effectiveCourse,
              onChanged: onCourseChanged,
              decoration: _inputDecoration('Seleccionar Curso', Icons.school),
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

class _CourseSearchDropdown extends StatefulWidget {
  final List<CourseResponseModel> courses;
  final CourseResponseModel? selectedCourse;
  final ValueChanged<CourseResponseModel?> onChanged;
  final InputDecoration decoration;

  const _CourseSearchDropdown({
    super.key,
    required this.courses,
    required this.selectedCourse,
    required this.onChanged,
    required this.decoration,
  });

  @override
  State<_CourseSearchDropdown> createState() => _CourseSearchDropdownState();
}

class _CourseSearchDropdownState extends State<_CourseSearchDropdown> {
  final OverlayPortalController _overlayController = OverlayPortalController();
  final LayerLink _layerLink = LayerLink();
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleDropdown() {
    if (_overlayController.isShowing) {
      _overlayController.hide();
    } else {
      setState(() {
        _searchQuery = '';
        _searchController.clear();
      });
      _overlayController.show();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormField<CourseResponseModel>(
      initialValue: widget.selectedCourse,
      validator: (val) => val == null ? 'Requerido' : null,
      builder: (formFieldState) {
        return OverlayPortal(
          controller: _overlayController,
          overlayChildBuilder: (overlayContext) {
            final filtered = widget.courses.where((c) {
              return c.displayName
                  .toLowerCase()
                  .contains(_searchQuery.toLowerCase());
            }).toList();

            // Altura de cada fila (48px) x 4 visibles = 192px
            const double itemHeight = 48.0;
            const double maxVisibleItems = 4.0;
            final double listHeight = filtered.isEmpty
                ? 60.0
                : (filtered.length < maxVisibleItems
                ? filtered.length * itemHeight
                : maxVisibleItems * itemHeight);

            return Stack(
              children: [
                // Cierra el menú al tocar fuera de la lista
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onTap: () => _overlayController.hide(),
                  ),
                ),
                CompositedTransformFollower(
                  link: _layerLink,
                  showWhenUnlinked: false,
                  targetAnchor: Alignment.bottomLeft,
                  followerAnchor: Alignment.topLeft,
                  offset: const Offset(0, 4),
                  child: Material(
                    elevation: 6,
                    borderRadius: BorderRadius.circular(10),
                    color: Colors.white,
                    child: Container(
                      width: _layerLink.leaderSize?.width ?? 300,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: TextField(
                              controller: _searchController,
                              autofocus: false,
                              style: const TextStyle(fontSize: 14),
                              decoration: InputDecoration(
                                isDense: true,
                                hintText: 'Buscar por año, división, turno o especialidad...',
                                prefixIcon: const Icon(Icons.search, size: 20),
                                suffixIcon: _searchQuery.isNotEmpty
                                    ? IconButton(
                                  icon: const Icon(Icons.clear, size: 18),
                                  onPressed: () {
                                    setState(() {
                                      _searchQuery = '';
                                      _searchController.clear();
                                    });
                                  },
                                )
                                    : null,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 8,
                                ),
                              ),
                              onChanged: (val) {
                                setState(() => _searchQuery = val);
                              },
                            ),
                          ),
                          const Divider(height: 1),
                          if (filtered.isEmpty)
                            const SizedBox(
                              height: 60,
                              child: Center(
                                child: Text(
                                  'No se encontraron cursos',
                                  style: TextStyle(color: Colors.grey),
                                ),
                              ),
                            )
                          else
                            SizedBox(
                              height: listHeight,
                              child: ListView.separated(
                                padding: EdgeInsets.zero,
                                itemCount: filtered.length,
                                separatorBuilder: (_, __) =>
                                const Divider(height: 1),
                                itemBuilder: (context, index) {
                                  final course = filtered[index];
                                  final isSelected =
                                      course == widget.selectedCourse;
                                  return InkWell(
                                    onTap: () {
                                      formFieldState.didChange(course);
                                      widget.onChanged(course);
                                      _overlayController.hide();
                                    },
                                    child: Container(
                                      height: itemHeight,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 14),
                                      color: isSelected
                                          ? Colors.grey.shade200
                                          : null,
                                      alignment: Alignment.centerLeft,
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              course.displayName,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: isSelected
                                                    ? FontWeight.w600
                                                    : FontWeight.normal,
                                              ),
                                            ),
                                          ),
                                          if (isSelected)
                                            const Icon(Icons.check,
                                                size: 18, color: Colors.green),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
          child: CompositedTransformTarget(
            link: _layerLink,
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: _toggleDropdown,
              child: InputDecorator(
                isEmpty: widget.selectedCourse == null,
                decoration: widget.decoration.copyWith(
                  errorText: formFieldState.errorText,
                  suffixIcon: Icon(
                    _overlayController.isShowing
                        ? Icons.arrow_drop_up
                        : Icons.arrow_drop_down,
                  ),
                ),
                child: widget.selectedCourse != null
                    ? Text(
                  widget.selectedCourse!.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                )
                    : null,
              ),
            ),
          ),
        );
      },
    );
  }
}