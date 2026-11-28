import 'package:inscripcion_eet31k00/data/models/course/course_response_model.dart';
import 'package:inscripcion_eet31k00/data/models/student/student_response_model.dart';

class InscriptionResponseModel {
  final String registrationId;
  final DateTime registrationDate;
  final StudentResponseModel student;
  final CourseResponseModel course;
  //quizas solo basta el id del estudiante y el del curso
  final String? institutionOfOrigin;
  final String? pendingSubjects;
  final String? pendingDocumentation;
  final bool photoAuthorization;

  /*
   * DATOS DEL SEGUNDO TUTOR
   */
  final String tutorEmail;
  final int dni;
  final String cuil;
  final String firstName;
  final String lastName;
  final String? tutorPhone;
  final String? tutorAddress;
  final DateTime? tutor2Birthdate;
  final String? ocupation;
  final String? relationship;
  final String? studiesAchieved;

  /*
   * DATOS DE SALUD
   */
  final bool healthProblem;
  final String? healthDetails;
  final bool inclusionStudent;
  final String? inclusionDetails;
  final String? inclusionCertificate;
  final bool contactImpediment;
  final String? contactImpedimentDetails;

  /*
   * DATOS JUDICIALES
   */
  final bool legalProceedings;
  final String? legalDetails;
  final String? legalCertificate;

  /*
   *  APROBACION DE LA ADMINISTRACION
   */
  final String status;

  InscriptionResponseModel({
    required this.registrationId,
    required this.registrationDate,
    required this.student,
    required this.course,
    this.institutionOfOrigin,
    this.pendingSubjects,
    this.pendingDocumentation,
    required this.photoAuthorization,
    required this.tutorEmail,
    required this.dni,
    required this.cuil,
    required this.firstName,
    required this.lastName,
    this.tutorPhone,
    this.tutorAddress,
    required this.tutor2Birthdate,
    this.ocupation,
    this.relationship,
    this.studiesAchieved,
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
    required this.status
  });

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static DateTime _parseDate(dynamic value) {
    if (value == null) return DateTime.now();
    return DateTime.tryParse(value.toString()) ?? DateTime.now();
  }

  factory InscriptionResponseModel.fromJson(Map<String, dynamic> json) {
    final studentJson = json['student'];
    final courseJson = json['course'];

    return InscriptionResponseModel(
      registrationId:
          (json['id'] ?? json['registrationId'])?.toString() ?? '',
      registrationDate: _parseDate(
        json['created_at'] ??
            json['createdAt'] ??
            json['registrationDate'] ??
            json['updated_at'],
      ),
      student: StudentResponseModel.fromJson(
        studentJson is Map<String, dynamic>
            ? studentJson
            : studentJson is Map
                ? Map<String, dynamic>.from(studentJson)
                : const {},
      ),
      course: CourseResponseModel.fromJson(
        courseJson is Map<String, dynamic>
            ? courseJson
            : courseJson is Map
                ? Map<String, dynamic>.from(courseJson)
                : const {},
      ),
      institutionOfOrigin: json['institutionOfOrigin']?.toString(),
      pendingSubjects: json['pendingSubjects']?.toString(),
      pendingDocumentation:
          (json['pendingDocumentation'] ?? json['missingDocumentation'])
              ?.toString(),
      photoAuthorization: json['photoAuthorization'] == true,
      tutorEmail: json['tutorEmail']?.toString() ?? '',
      dni: _parseInt(json['dni']),
      cuil: json['cuil']?.toString() ?? '',
      firstName: json['firstName']?.toString() ?? '',
      lastName: json['lastName']?.toString() ?? '',
      tutorPhone: json['tutorPhone']?.toString(),
      tutorAddress: json['tutorAddress']?.toString(),
      ocupation: json['ocupation']?.toString(),
      relationship: json['relationship']?.toString(),
      studiesAchieved: json['studiesAchieved']?.toString(),
      tutor2Birthdate: json['tutor2Birthdate'] != null
          ? DateTime.tryParse(json['tutor2Birthdate'].toString())
          : null,
      healthProblem: json['healthProblem'] == true,
      healthDetails: json['healthDetails']?.toString(),
      inclusionStudent: json['inclusionStudent'] == true,
      inclusionDetails: json['inclusionDetails']?.toString(),
      inclusionCertificate: json['inclusionCertificate']?.toString(),
      contactImpediment: json['contactImpediment'] == true,
      contactImpedimentDetails: json['contactImpedimentDetails']?.toString(),
      legalProceedings: json['legalProceedings'] == true,
      legalDetails: json['legalDetails']?.toString(),
      legalCertificate: json['legalCertificate']?.toString(),
      status: json['status']?.toString() ?? 'PENDING',
    );
  }
}