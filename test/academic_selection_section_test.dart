import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:inscripcion_eet31k00/data/models/course/course_response_model.dart';
import 'package:inscripcion_eet31k00/data/models/student/student_response_model.dart';
import 'package:inscripcion_eet31k00/presentation/widget/academic_selection_section.dart';

void main() {
  testWidgets(
    'AcademicSelectionSection permite seleccionar años futuros y muestra turnos en español',
    (tester) async {
      final students = [
        StudentResponseModel(
          studentId: 'student-1',
          firstName: 'Juan',
          lastName: 'Pérez',
          studentDni: '45123456',
          studentCuil: '20451234561',
          gender: 'M',
          birthdate: DateTime(2012, 5, 10),
        ),
      ];
      final courses = [
        CourseResponseModel(
          id: 'course-2027',
          year: 2027,
          studyYear: 1,
          division: '1',
          cycle: 'basic',
          shift: 'morning',
          maxCapacity: 30,
          currentCapacity: 5,
          availablePlaces: 25,
          status: 'active',
        ),
      ];

      int? selectedYear = 2026;
      CourseResponseModel? selectedCourse;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                return AcademicSelectionSection(
                  students: students,
                  courses: courses,
                  selectedStudent: null,
                  selectedCourse: selectedCourse,
                  availableYears: const [2026, 2027, 2028],
                  selectedYear: selectedYear,
                  onYearChanged: (val) => setState(() {
                    selectedYear = val;
                    selectedCourse = null;
                  }),
                  onStudentChanged: (_) {},
                  onCourseChanged: (val) => setState(() => selectedCourse = val),
                );
              },
            ),
          ),
        ),
      );

      // Verifica selector de ciclo lectivo y turno en español al abrir el dropdown de cursos
      expect(find.text('Ciclo Lectivo 2026'), findsOneWidget);

      await tester.tap(find.text('Seleccionar Curso'));
      await tester.pumpAndSettle();
      expect(find.text('1° 1° (Mañana) | Ciclo Básico'), findsOneWidget);
      await tester.tap(find.text('1° 1° (Mañana) | Ciclo Básico').last);
      await tester.pumpAndSettle();
      expect(selectedCourse?.id, 'course-2027');

      // Cambiar a año futuro 2027 y verificar que se resetea el curso seleccionado
      await tester.tap(find.text('Ciclo Lectivo 2026'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ciclo Lectivo 2027').last);
      await tester.pumpAndSettle();

      expect(selectedYear, 2027);
      expect(selectedCourse, isNull);
      expect(find.text('Ciclo Lectivo 2027'), findsOneWidget);
    },
  );

  test('StudentResponseModel compara igualdad por studentId o datos de respaldo', () {
    final s1 = StudentResponseModel.fromJson({
      'id': 'uuid-1',
      'studentDni': '45123456',
      'studentCuil': '20451234561',
      'firstName': 'Juan',
      'lastName': 'Pérez',
      'gender': 'M',
      'birthdate': '2012-05-10',
    });
    final s1Copy = StudentResponseModel.fromJson({
      'studentId': 'uuid-1',
      'studentDni': '45123456',
      'studentCuil': '20451234561',
      'firstName': 'Juan',
      'lastName': 'Pérez',
      'gender': 'M',
      'birthdate': '2012-05-10',
    });
    final sEmptyA = StudentResponseModel(
      studentId: '',
      studentDni: '11111111',
      studentCuil: '20111111111',
      lastName: 'A',
      firstName: 'Uno',
      birthdate: DateTime(2012, 1, 1),
      gender: 'M',
    );
    final sEmptyB = StudentResponseModel(
      studentId: '',
      studentDni: '22222222',
      studentCuil: '20222222221',
      lastName: 'B',
      firstName: 'Dos',
      birthdate: DateTime(2012, 1, 1),
      gender: 'F',
    );

    expect(s1 == s1Copy, isTrue);
    expect(s1.hashCode, s1Copy.hashCode);
    expect(sEmptyA == sEmptyB, isFalse);
  });

  testWidgets(
    'AcademicSelectionSection tolera alumnos duplicados, otra instancia igual y alumno huérfano',
    (tester) async {
      final studentA = StudentResponseModel(
        studentId: 'student-1',
        firstName: 'Juan',
        lastName: 'Pérez',
        studentDni: '45123456',
        studentCuil: '20451234561',
        gender: 'M',
        birthdate: DateTime(2012, 5, 10),
      );
      final studentADuplicate = StudentResponseModel(
        studentId: 'student-1',
        firstName: 'Juan',
        lastName: 'Pérez',
        studentDni: '45123456',
        studentCuil: '20451234561',
        gender: 'M',
        birthdate: DateTime(2012, 5, 10),
      );
      final orphanStudent = StudentResponseModel(
        studentId: 'student-999',
        firstName: 'Ana',
        lastName: 'Gómez',
        studentDni: '46000000',
        studentCuil: '27460000001',
        gender: 'F',
        birthdate: DateTime(2013, 3, 15),
      );

      // Caso 1: lista con duplicado y selectedStudent es otra instancia con el mismo ID
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AcademicSelectionSection(
              students: [studentA, studentADuplicate],
              courses: const [],
              selectedStudent: studentADuplicate,
              selectedCourse: null,
              onStudentChanged: (_) {},
              onCourseChanged: (_) {},
            ),
          ),
        ),
      );
      expect(find.text('Juan Pérez'), findsOneWidget);

      // Caso 2: selectedStudent no existe en la lista (huérfano) -> no lanza assertion
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AcademicSelectionSection(
              students: [studentA],
              courses: const [],
              selectedStudent: orphanStudent,
              selectedCourse: null,
              onStudentChanged: (_) {},
              onCourseChanged: (_) {},
            ),
          ),
        ),
      );
      expect(find.text('Ana Gómez'), findsNothing);
    },
  );
}
