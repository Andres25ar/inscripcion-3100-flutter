class RegisterRequestModel {
  final String dni;
  final String cuil;
  final String name;
  final String lastname;
  final String email;
  final String password;
  final String? userPhone; // opcional
  final String birthdate;

  RegisterRequestModel({
    required this.dni,
    required this.cuil,
    required this.name,
    required this.lastname,
    required this.email,
    required this.password,
    this.userPhone,
    required this.birthdate,
  });

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{
      'dni': dni,
      'cuil': cuil,
      'name': name,
      'lastname': lastname,
      'email': email,
      'password': password,
      'birthdate': birthdate,
    };

    // user_phone es opcional; solo se envía si se completó.
    if (userPhone != null && userPhone!.trim().isNotEmpty) {
      data['user_phone'] = userPhone!.trim();
    }

    return data;
  }
}
