class ResendCodeRequestModel {
  final String email;
  final String type;

  ResendCodeRequestModel({
    required this.email,
    this.type = 'REGISTER',
  });

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'type': type,
    };
  }
}
