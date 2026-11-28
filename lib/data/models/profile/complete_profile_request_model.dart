/// Cuerpo de la petición `PUT /profile/tutor` para completar el perfil del tutor.
class CompleteProfileRequestModel {
  final String occupation;
  final String educationLevel;

  CompleteProfileRequestModel({
    required this.occupation,
    required this.educationLevel,
  });

  Map<String, dynamic> toJson() {
    return {
      'occupation': occupation,
      'education_level': educationLevel,
    };
  }
}
