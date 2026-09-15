import 'package:inscripcion_eet31k00/data/models/student/student_response_model.dart';

class UserProfileModel {
  final int userId;
  final String userEmail;
  final int dni;
  final String cuil;
  final String firstName;
  final String lastName;
  final String? userPhone;
  final String? userAddress;
  final DateTime birthdate;
  final List<StudentResponseModel> studentInCharge;
  final String? role;

  UserProfileModel({
      required this.userId,
      required this.userEmail,
      required this.dni,
      required this.cuil,
      required this.firstName,
      required this.lastName,
      this.userPhone,
      this.userAddress,
      required this.birthdate,
      required this.studentInCharge,
      required this.role
  });

  factory UserProfileModel.fromJson(Map<String, dynamic> json){
    return UserProfileModel(
        userId: json['userId'] ?? 0,
        userEmail: json['userEmail'] ?? '',
        dni: json['dni'] ?? 0,
        cuil: json['cuil'] ?? '',
        firstName: json['firstName'] ?? '',
        lastName: json['lastName'] ?? '',
        birthdate: DateTime.tryParse(json['birthdate']?.toString() ?? '') ?? DateTime.now(),
        studentInCharge: json['studentInCharge'] != null
            ? List<StudentResponseModel>.from(
            json['studentInCharge'].map((x) => StudentResponseModel.fromJson(x))
        )
            : [],
        role: json['role'] ?? ''
    );
  }
}