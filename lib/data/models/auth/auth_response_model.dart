class AuthResponseModel {
  final String token;
  final String email;
  final String firstName;
  final String lastName;
  final List<String> roles;

  AuthResponseModel({
    required this.token,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.roles,
  });

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    return AuthResponseModel(
      token: json['token'] ?? '',
      email: json['email'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      roles: List<String>.from(json['roles'] ?? []),
    );
  }
}