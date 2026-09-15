class InscriptionRequestModel {
  final int idCourse;
  final int studentId;
  final String? institutionOfOrigin;
  final bool photoAuthorization;
  // Tutor 2 (Opcionales)
  final String? tutor2Email;
  final int? tutor2Dni;
  final String? tutor2Cuil;
  final String? tutor2FirstName;
  final String? tutor2LastName;
  final String? tutor2Phone;
  final String? tutor2Address;
  final String? tutor2Birthdate; // Formato YYYY-MM-DD
  final String? tutor2Ocupation;
  final String? relationship;
  final String? tutor2StudiesAchieved; // Enum en Java
  // Salud
  final bool healthProblem;
  final String? healthDetails;
  final bool inclusionStudent;
  final String? inclusionDetails;
  final String? inclusionCertificate;
  final bool contactImpediment;
  final String? contactImpedimentDetails;
  // Judiciales
  final bool legalProceedings;
  final String? legalDetails;
  final String? legalCertificate;

  InscriptionRequestModel({
    required this.idCourse,
    required this.studentId,
    this.institutionOfOrigin,
    required this.photoAuthorization,
    this.tutor2Email,
    this.tutor2Dni,
    this.tutor2Cuil,
    this.tutor2FirstName,
    this.tutor2LastName,
    this.tutor2Phone,
    this.tutor2Address,
    this.tutor2Birthdate,
    this.tutor2Ocupation,
    this.relationship,
    this.tutor2StudiesAchieved,
    required this.healthProblem,
    this.healthDetails,
    required this.inclusionStudent,
    this.inclusionDetails,
    this.inclusionCertificate,
    required this.contactImpediment,
    this.contactImpedimentDetails,
    required this.legalProceedings,
    this.legalDetails,
    this.legalCertificate,
  });

  Map<String, dynamic> toJson() {
    return {
      'idCourse': idCourse,
      'studentId': studentId,
      'institutionOfOrigin': institutionOfOrigin,
      'photoAuthorization': photoAuthorization,
      'tutor2Email': tutor2Email,
      'tutor2Dni': tutor2Dni,
      'tutor2Cuil': tutor2Cuil,
      'tutor2FirstName': tutor2FirstName,
      'tutor2LastName': tutor2LastName,
      'tutor2Phone': tutor2Phone,
      'tutor2Address': tutor2Address,
      'tutor2Birthdate': tutor2Birthdate,
      'tutor2Ocupation': tutor2Ocupation,
      'relationship': relationship,
      'tutor2StudiesAchieved': tutor2StudiesAchieved,
      'healthProblem': healthProblem,
      'healthDetails': healthDetails,
      'inclusionStudent': inclusionStudent,
      'inclusionDetails': inclusionDetails,
      'inclusionCertificate': inclusionCertificate,
      'contactImpediment': contactImpediment,
      'contactImpedimentDetails': contactImpedimentDetails,
      'legalProceedings': legalProceedings,
      'legalDetails': legalDetails,
      'legalCertificate': legalCertificate,
    };
  }
}