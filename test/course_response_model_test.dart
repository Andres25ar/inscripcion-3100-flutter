import 'package:flutter_test/flutter_test.dart';
import 'package:inscripcion_eet31k00/data/models/course/course_response_model.dart';

CourseResponseModel _buildCourse({
  String shift = 'morning',
  String cycle = 'basic',
  String? speciality,
}) {
  return CourseResponseModel(
    id: 'course-1',
    year: 2027,
    studyYear: 1,
    division: '1',
    cycle: cycle,
    speciality: speciality,
    shift: shift,
    maxCapacity: 30,
    currentCapacity: 10,
    availablePlaces: 20,
    status: 'active',
  );
}

void main() {
  group('CourseResponseModel.formatShift', () {
    test('traduce turnos en inglés a español', () {
      expect(CourseResponseModel.formatShift('morning'), 'Mañana');
      expect(CourseResponseModel.formatShift('MORNING'), 'Mañana');
      expect(CourseResponseModel.formatShift('afternoon'), 'Tarde');
      expect(CourseResponseModel.formatShift('evening'), 'Vespertino');
      expect(CourseResponseModel.formatShift('night'), 'Vespertino');
    });

    test('mantiene turnos ya en español y valores desconocidos', () {
      expect(CourseResponseModel.formatShift('Mañana'), 'Mañana');
      expect(CourseResponseModel.formatShift('tarde'), 'Tarde');
      expect(CourseResponseModel.formatShift('noche'), 'Vespertino');
      expect(CourseResponseModel.formatShift('vespertino'), 'Vespertino');
      expect(CourseResponseModel.formatShift('SIN TURNO'), 'SIN TURNO');
    });
  });

  group('CourseResponseModel.displayName', () {
    test('muestra el turno traducido al español en displayName', () {
      final morningCourse = _buildCourse(shift: 'morning');
      final afternoonCourse = _buildCourse(
        shift: 'afternoon',
        cycle: 'superior',
        speciality: 'Informática',
      );
      final eveningCourse = _buildCourse(shift: 'evening');

      expect(morningCourse.displayName, '1° 1° (Mañana) | Ciclo Básico');
      expect(
        afternoonCourse.displayName,
        '1° 1° (Tarde) | Ciclo Superior - Informática',
      );
      expect(eveningCourse.displayName, '1° 1° (Vespertino) | Ciclo Básico');
    });
  });
}
