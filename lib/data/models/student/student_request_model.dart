class StudentRequestModel {
  final String studentDni;
  final String studentCuil;
  final String firstName;
  final String lastName;
  final String? studentEmail;
  final String? studentPhone;
  final DateTime birthdate;
  final String gender;
  final String? birthplace;
  final String? address;

  StudentRequestModel({
    required this.studentDni,
    required this.studentCuil,
    required this.firstName,
    required this.lastName,
    this.studentEmail,
    this.studentPhone,
    required this.birthdate,
    required this.gender,
    this.birthplace,
    this.address,
  });

  Map<String, dynamic> toJson() {
    final year = birthdate.year.toString().padLeft(4, '0');
    final month = birthdate.month.toString().padLeft(2, '0');
    final day = birthdate.day.toString().padLeft(2, '0');

    return {
      'studentDni': studentDni,
      'studentCuil': studentCuil,
      'firstName': firstName,
      'lastName': lastName,
      'studentEmail': studentEmail,
      'studentPhone': studentPhone,
      'birthdate': '$year-$month-$day',
      'gender': gender,
      'birthplace': birthplace,
      'address': address,
    };
  }
}
