class CourseResponseModel {
  final int courseId;
  final int year;
  final int studyYear;
  final int division;
  final bool advancedCycle;
  final int maxCapacity;
  final String shift;
  final String? speciality; // Puede ser null si es ciclo básico
  final int availablePlaces;
  final int pendingRequests;

  CourseResponseModel({
    required this.courseId,
    required this.year,
    required this.studyYear,
    required this.division,
    required this.advancedCycle,
    required this.maxCapacity,
    required this.shift,
    this.speciality,
    required this.availablePlaces,
    required this.pendingRequests,
  });

  // Este método transforma el JSON de Spring Boot a nuestro objeto de Dart
  factory CourseResponseModel.fromJson(Map<String, dynamic> json) {
    return CourseResponseModel(
      courseId: json['courseId'] ?? 0,
      year: json['year'] ?? 0,
      studyYear: json['studyYear'] ?? 0,
      division: json['division'] ?? 0,
      advancedCycle: json['advancedCycle'] ?? false,
      maxCapacity: json['maxCapacity'] ?? 0,
      shift: json['shift'] ?? 'SIN TURNO',
      speciality: json['speciality'], // Este lo dejamos pasar como null si no viene
      availablePlaces: json['availablePlaces'] ?? 0,
      pendingRequests: json['pendingRequests'] ?? 0,
    );
  }

  // Un pequeño método de ayuda para mostrar el nombre del curso bonito en la pantalla
  String get displayName {
    final ciclo = advancedCycle ? 'Ciclo Superior' : 'Ciclo Básico';
    final especialidad = speciality != null ? ' - $speciality' : '';
    return '$studyYear° $division° ($shift) | $ciclo$especialidad';
  }
}