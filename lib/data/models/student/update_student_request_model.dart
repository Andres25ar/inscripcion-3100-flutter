class UpdateStudentRequestModel {
  final String firstName;
  final String lastName;
  final String? studentEmail;
  final String? studentPhone;
  final DateTime birthdate;
  final String gender;
  final String? birthplace;
  final String? address;

  UpdateStudentRequestModel({
    required this.firstName,
    required this.lastName,
    this.studentEmail,
    this.studentPhone,
    required this.birthdate,
    required this.gender,
    this.birthplace,
    this.address
  });


  Map<String, dynamic> toJson() {
    return {
      'firstName': firstName,
      'lastName': lastName,
      'studentEmail': studentEmail,
      'studentPhone': studentPhone,
      'birthdate': birthdate.toIso8601String(),
      'gender' : gender,
      'birthplace': birthplace,
      'address': address,
    };
  }
}
