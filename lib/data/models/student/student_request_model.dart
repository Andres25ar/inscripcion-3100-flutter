class StudentRequestModel {
  final int studentDni;
  final String studentCuil;
  final String lastName;
  final String firstName;
  final String? studentEmail;
  final String? studentPhone;
  final DateTime birthdate;
  final String birthplace;
  final String address;

  StudentRequestModel({
    required this.studentDni,
    required this.studentCuil,
    required this.lastName,
    required this.firstName,
    this.studentEmail,
    this.studentPhone,
    required this.birthdate,
    required this.birthplace,
    required this.address
  });

  /*  REDUNDANTE
  factory StudentRequestModel.fromJson(Map<String, dynamic> json) {
    return StudentRequestModel(
      studentDni: json['studentDni'],
      studentCuil: json['studentCuil'],
      lastName: json['lastName'],
      firstName: json['firstName'],
      studentEmail: json['studentEmail'],
      studentPhone: json['studentPhone'],
      birthdate: DateTime.parse(json['birthdate']),
      birthplace: json['birthplace'],
    );
  }

   */

  Map<String, dynamic> toJson() {
    return {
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
}
