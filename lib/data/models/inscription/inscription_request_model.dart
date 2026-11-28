class InscriptionRequestModel {
  final String studentId;
  final String idCourse;
  final String relationship;
  final String? institutionOfOrigin;
  final String? userPhone;
  final bool photoAuthorization;
  final bool healthProblem;
  final bool inclusionStudent;
  final bool contactImpediment;
  final bool legalProceedings;

  InscriptionRequestModel({
    required this.studentId,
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

  /// Cuerpo JSON para el envío sin archivos adjuntos.
  Map<String, dynamic> toJson() {
    return {
      'studentId': studentId,
      'idCourse': idCourse,
      'relationship': relationship,
      if (institutionOfOrigin != null && institutionOfOrigin!.trim().isNotEmpty)
        'institutionOfOrigin': institutionOfOrigin!.trim(),
      if (userPhone != null && userPhone!.trim().isNotEmpty)
        'user_phone': userPhone!.trim(),
      'photoAuthorization': photoAuthorization,
      'healthProblem': healthProblem,
      'inclusionStudent': inclusionStudent,
      'contactImpediment': contactImpediment,
      'legalProceedings': legalProceedings,
    };
  }

  /// Campos de formulario (todos como texto) para el envío multipart.
  Map<String, String> toMultipartFields() {
    return {
      'studentId': studentId,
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
