class StudentResponseModel {
  final String studentId;
  final String studentDni;
  final String studentCuil;
  final String lastName;
  final String firstName;
  final String? studentEmail;
  final String? studentPhone;
  final DateTime birthdate;  // DateTime
  final String gender;
  final String? birthplace;
  final String? address;

  StudentResponseModel({
    required this.studentId,
    required this.studentDni,
    required this.studentCuil,
    required this.lastName,
    required this.firstName,
    this.studentEmail,
    this.studentPhone,
    required this.birthdate,
    required this.gender,
    this.birthplace,
    this.address,
  });

  static String _parseId(Map<String, dynamic> json) {
    for (final candidate in [json['id'], json['studentId'], json['student_id']]) {
      final value = candidate?.toString().trim() ?? '';
      if (value.isNotEmpty) return value;
    }
    return '';
  }

  factory StudentResponseModel.fromJson(Map<String, dynamic> json) {
    return StudentResponseModel(
      studentId: _parseId(json),
      studentDni: json['studentDni']?.toString() ?? '',
      studentCuil: json['studentCuil']?.toString() ?? '',
      lastName: json['lastName']?.toString() ?? '',
      firstName: json['firstName']?.toString() ?? '',
      studentEmail: json['studentEmail']?.toString(),
      studentPhone: json['studentPhone']?.toString(),
      birthdate:
          DateTime.tryParse(json['birthdate']?.toString() ?? '') ??
          DateTime.now(),
      gender: json['gender']?.toString() ?? '',
      birthplace: json['birthplace']?.toString(),
      address: json['address']?.toString(),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! StudentResponseModel || runtimeType != other.runtimeType) {
      return false;
    }
    if (studentId.isNotEmpty && other.studentId.isNotEmpty) {
      return studentId == other.studentId;
    }
    return studentDni == other.studentDni &&
        firstName == other.firstName &&
        lastName == other.lastName;
  }

  @override
  int get hashCode => studentId.isNotEmpty
      ? studentId.hashCode
      : Object.hash(studentDni, firstName, lastName);

  /*  REDUNDANTE
  Map<String, dynamic> toJson() {
    return {
      'studentId': studentId,
      'studentDni': studentDni,
      'studentCuil': studentCuil,
      'lastName': lastName,
      'firstName': firstName,
      'studentEmail': studentEmail,
      'studentPhone': studentPhone,
      'birthdate': birthdate.toIso8601String(),
      'birthplace': birthplace,
      'address': address,
    };
  }

   */
}
