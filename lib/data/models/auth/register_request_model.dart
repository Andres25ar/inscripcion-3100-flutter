class RegisterRequestModel {
  final String email;
  final String password;
  final int dni;
  final String cuil;
  final String firstName;
  final String lastName;
  final String userPhone;
  final String userAddress;
  final String dateOfBirth; // Formato "YYYY-MM-DD"
  final String ocupation;
  final String relationship;

  RegisterRequestModel({
    required this.email,
    required this.password,
    required this.dni,
    required this.cuil,
    required this.firstName,
    required this.lastName,
    required this.userPhone,
    required this.userAddress,
    required this.dateOfBirth,
    required this.ocupation,
    required this.relationship,
  });

  // Este método convierte tu objeto Dart al formato JSON exacto que te pasó tu compañero
  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'password': password,
      'dni': dni,
      'cuil': cuil,
      'firstName': firstName,
      'lastName': lastName,
      'userPhone': userPhone,
      'userAddress': userAddress,
      'birthdate': dateOfBirth,
      'ocupation': ocupation,
      'relationship': relationship,
    };
  }
}