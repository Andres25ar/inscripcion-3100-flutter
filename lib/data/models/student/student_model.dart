class StudentModel {
  final int studentId;
  final int studentDni;
  final String studentCuil;
  final String firstName;
  final String lastName;
  final String? studentEmail;
  final String? studentPhone;
  final String birthdate; // Viene como Date desde Java, lo manejamos como String ISO
  final String birthplace;
  final String address;

  StudentModel({
    required this.studentId,
    required this.studentDni,
    required this.studentCuil,
    required this.firstName,
    required this.lastName,
    this.studentEmail,
    this.studentPhone,
    required this.birthdate,
    required this.birthplace,
    required this.address,
  });

  factory StudentModel.fromJson(Map<String, dynamic> json) {
    return StudentModel(
      studentId: json['studentId'],
      studentDni: json['studentDni'],
      studentCuil: json['studentCuil'] ?? '',
      // Ojo al mapeo: Spring Boot usa firstName y lastName
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      studentEmail: json['studentEmail'],
      studentPhone: json['studentPhone'],
      birthdate: json['birthdate'] ?? '',
      birthplace: json['birthplace'] ?? '',
      address: json['address'] ?? '',
    );
  }
}