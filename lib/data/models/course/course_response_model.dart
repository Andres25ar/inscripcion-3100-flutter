class CourseResponseModel {
  final String id;
  final String? code;
  final int year;
  final int studyYear;
  final String division;
  final String cycle;
  final String? speciality;
  final String shift;
  final int maxCapacity;
  final int currentCapacity;
  final int availablePlaces;
  final String status;
  final int pendingRequests;

  CourseResponseModel({
    required this.id,
    this.code,
    required this.year,
    required this.studyYear,
    required this.division,
    required this.cycle,
    this.speciality,
    required this.shift,
    required this.maxCapacity,
    required this.currentCapacity,
    required this.availablePlaces,
    required this.status,
    this.pendingRequests = 0,
  });

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  factory CourseResponseModel.fromJson(Map<String, dynamic> json) {
    return CourseResponseModel(
      id: json['id']?.toString() ?? '',
      code: json['code']?.toString(),
      year: _parseInt(json['year']),
      studyYear: _parseInt(json['studyYear']),
      division: json['division']?.toString() ?? '',
      cycle: json['cycle']?.toString() ?? 'basic',
      speciality: json['speciality']?.toString(),
      shift: json['shift']?.toString() ?? 'SIN TURNO',
      maxCapacity: _parseInt(json['maxCapacity']),
      currentCapacity: _parseInt(json['currentCapacity']),
      availablePlaces: _parseInt(json['availablePlaces']),
      status: json['status']?.toString() ?? 'active',
      pendingRequests: _parseInt(json['pendingRequests']),
    );
  }

  static String formatShift(String shift) {
    switch (shift.toLowerCase().trim()) {
      case 'morning':
      case 'mañana':
        return 'Mañana';
      case 'afternoon':
      case 'tarde':
        return 'Tarde';
      case 'evening':
      case 'night':
      case 'vespertino':
      case 'noche':
        return 'Vespertino';
      default:
        return shift;
    }
  }

  static String formatSpeciality(String? speciality) {
    if (speciality == null || speciality.trim().isEmpty) return '';
    switch (speciality.toLowerCase().trim()) {
      case 'basic':
      case 'basico':
      case 'básico':
        return '';
      case 'informatics':
      case 'informatica':
      case 'informática':
        return 'Informática';
      case 'electronics':
      case 'electronica':
      case 'electrónica':
        return 'Electrónica';
      default:
        return speciality;
    }
  }

  String get formattedShift => formatShift(shift);

  String get formattedSpeciality => formatSpeciality(speciality);

  String get displayName {
    final ciclo = cycle.toLowerCase().trim() == 'superior'
        ? 'Ciclo Superior'
        : 'Ciclo Básico';
    final especialidad =
    formattedSpeciality.isNotEmpty ? ' - $formattedSpeciality' : '';
    return '$studyYear° $division° ($formattedShift) | $ciclo$especialidad';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is CourseResponseModel &&
              runtimeType == other.runtimeType &&
              id == other.id;

  @override
  int get hashCode => id.hashCode;
}