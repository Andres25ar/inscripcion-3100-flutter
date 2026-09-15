class StudentResponseModel {
  final int studentId;
  final int studentDni;
  final String studentCuil;
  final String lastName;
  final String firstName;
  final String? studentEmail;
  final String? studentPhone;
  final DateTime birthdate;  // DateTime
  final String birthplace;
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
    required this.birthplace,
    this.address,
  });

  factory StudentResponseModel.fromJson(Map<String, dynamic> json) {
    return StudentResponseModel(
      studentId: json['studentId'],
      studentDni: json['studentDni'],
      studentCuil: json['studentCuil'],
      lastName: json['lastName'],
      firstName: json['firstName'],
      studentEmail: json['studentEmail'],
      studentPhone: json['studentPhone'],
      birthdate: DateTime.tryParse(json['birthdate'] ?? '') ?? DateTime.now(),
      birthplace: json['birthplace'],
      address: json['address'],
    );
  }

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
