class LoginRequestModel {
  final String emailOrCuil;
  final String password;

  LoginRequestModel({
    required this.emailOrCuil,
    required this.password,
  });



  // Para convertir desde JSON (cuando recibalos  datos)
  factory LoginRequestModel.fromJson(Map<String, dynamic> json) {
    return LoginRequestModel(
      emailOrCuil: json['emailOrCuil'],
      password: json['password'],
    );
  }

  // Para convertir a JSON (cuando enviás datos al backend)
  Map<String, dynamic> toJson() {
    return {
      'emailOrCuil': emailOrCuil,
      'password': password,
    };
  }
}
