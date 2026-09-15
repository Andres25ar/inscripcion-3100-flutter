class RegisterRequestModel {
  final String email;
  final String password;
  final String dni;
  final String cuil;
  final String firstName;
  final String lastName;
  final String userPhone;
  final String userAddress;
  final String birthdate; // Formato "YYYY-MM-DD"
  final String ocupation;
  final String relationship;
  final String? studiesAchieved; // Lo mantenemos opcional, pero mapeado

  RegisterRequestModel({
    required this.email,
    required this.password,
    required this.dni,
    required this.cuil,
    required this.firstName,
    required this.lastName,
    required this.userPhone,
    required this.userAddress,
    required this.birthdate,
    required this.ocupation,
    required this.relationship,
    this.studiesAchieved,
  });

  /*  Para convertir desde JSON (si backend devuelve algo)
  factory RegisterRequest.fromJson(Map<String, dynamic> json) {
    return RegisterRequest(
      dni: json['dni'],
      cuil: json['cuil'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      email: json['email'],
      password: json['password'],
      userPhone: json['userPhone'],
      userAddress: json['userAddress'],
      dateOfBirth: DateTime.parse(json['dateOfBirth']),
      ocupation: json['ocupation'],
      relationship: json['relationship'],
      studiesAchieved: json['studiesAchieved'],
    );
  }*/

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'email': email,
      'password': password,
      'dni': dni,
      'cuil': cuil,
      'firstName': firstName,
      'lastName': lastName,
      'userPhone': userPhone,
      'userAddress': userAddress,
      'birthdate': birthdate,
      'ocupation': ocupation,
      'relationship': relationship,
      //'studiesAchieved': studiesAchieved,
    };

    // Solo enviamos el Enum a Java si realmente tiene un valor
    if (studiesAchieved != null) {
      data['studiesAchieved'] = studiesAchieved;
    }

    return data;
  }
}