class VerifyEmailRequestModel {
  final String userId;
  final String code;

  VerifyEmailRequestModel({
    required this.userId,
    required this.code,
  });

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'code': code,
    };
  }
}
