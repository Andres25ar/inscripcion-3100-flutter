class UpdateInscriptionRequestModel {
  final String idCourse;
  final String relationship;
  final String? institutionOfOrigin;
  final String? userPhone;
  final bool photoAuthorization;
  final bool healthProblem;
  final bool inclusionStudent;
  final bool contactImpediment;
  final bool legalProceedings;

  UpdateInscriptionRequestModel({
    required this.idCourse,
    required this.relationship,
    this.institutionOfOrigin,
    this.userPhone,
    required this.photoAuthorization,
    required this.healthProblem,
    required this.inclusionStudent,
    required this.contactImpediment,
    required this.legalProceedings,
  });

  /// Formato JSON para peticiones PUT sin adjuntos nuevos.
  Map<String, dynamic> toJson() {
    return {
      'idCourse': idCourse,
      'relationship': relationship,
      'institutionOfOrigin': (institutionOfOrigin != null && institutionOfOrigin!.trim().isNotEmpty)
          ? institutionOfOrigin!.trim()
          : null,
      if (userPhone != null && userPhone!.trim().isNotEmpty)
        'user_phone': userPhone!.trim(),
      'photoAuthorization': photoAuthorization,
      'healthProblem': healthProblem,
      'inclusionStudent': inclusionStudent,
      'contactImpediment': contactImpediment,
      'legalProceedings': legalProceedings,
    };
  }

  /// Campos de texto para peticiones multipart/form-data cuando hay certificados nuevos.
  Map<String, String> toMultipartFields() {
    return {
      'idCourse': idCourse,
      'relationship': relationship,
      if (institutionOfOrigin != null && institutionOfOrigin!.trim().isNotEmpty)
        'institutionOfOrigin': institutionOfOrigin!.trim(),
      if (userPhone != null && userPhone!.trim().isNotEmpty)
        'user_phone': userPhone!.trim(),
      'photoAuthorization': photoAuthorization.toString(),
      'healthProblem': healthProblem.toString(),
      'inclusionStudent': inclusionStudent.toString(),
      'contactImpediment': contactImpediment.toString(),
      'legalProceedings': legalProceedings.toString(),
    };
  }
}
