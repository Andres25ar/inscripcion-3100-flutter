class CourseRequestModel {
  final int year;
  final int studyYear;
  final int division;
  final bool advancedCycle;
  final int maxCapacity;
  final String shift;
  final String speciality;

  CourseRequestModel({
    required this.year,
    required this.studyYear,
    required this.division,
    required this.advancedCycle,
    required this.maxCapacity,
    required this.shift,
    required this.speciality
  });

  Map<String, dynamic> toJson() {
    return {
      'year': year,
      'studyYear': studyYear,
      'division': division,
      'advancedCycle': advancedCycle,
      'maxCapacity': maxCapacity,
      'shift': shift,
      'speciality': speciality,
    };
  }
}