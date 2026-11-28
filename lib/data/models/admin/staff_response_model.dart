class StaffResponseModel {
  final int userId;
  final int dni;
  final String firstName;
  final String lastName;
  final String email;
  final String numberPhone;
  final String role;

  StaffResponseModel({
    required this.userId,
    required this.dni,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.numberPhone,
    required this.role
  });

  factory StaffResponseModel.fromJson(Map<String, dynamic> json){
    return StaffResponseModel(
      userId: json['userId'] ?? 0,
      dni: json['dni'] ?? 0,
      firstName: json['firstName'] ?? 'none',
      lastName: json['lastName'] ?? 'none',
      email: json['email'] ?? 'none@none.com',
      numberPhone: json['numberPhone'] ?? '',
      role: json['role'] ?? 'SECRETARIO'
    );
  }
}