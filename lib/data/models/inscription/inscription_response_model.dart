import 'package:flutter/foundation.dart';
import 'package:inscripcion_eet31k00/data/models/course/course_response_model.dart';
import 'package:inscripcion_eet31k00/data/models/student/student_response_model.dart';

class InscriptionResponseModel {
  final int registrationId;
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

  factory InscriptionResponseModel.fromJson(Map<String, dynamic> json){
    return InscriptionResponseModel(
        registrationId: json['registrationId'] ?? 0,
        registrationDate: json['registrationDate'] != null
            ? DateTime.tryParse(json['registrationDate'].toString()) ?? DateTime.now()
            : DateTime.now(),
        student: StudentResponseModel.fromJson(json['student'] ?? {}),
        course: CourseResponseModel.fromJson(json['course'] ?? {}),
        institutionOfOrigin: json['institutionOfOrigin'],
        pendingSubjects: json['pendingSubjects'],
        pendingDocumentation: json['pendingDocumentation'],
        photoAuthorization: json['photoAuthorization'] ?? false,
        tutorEmail: json['tutorEmail'] ?? '',
        dni: json['dni'] ?? 0,
        cuil: json['cuil'] ?? '',
        firstName: json['firstName'] ?? '',
        lastName: json['lastName'] ?? '',
        tutorPhone: json['tutorPhone'],
        tutorAddress: json['tutorAddress'],
        ocupation: json['ocupation'],
        relationship: json['relationship'],
        studiesAchieved: json['studiesAchieved'],
        tutor2Birthdate: json['tutor2Birthdate'] != null
            ? DateTime.tryParse(json['tutor2Birthdate'].toString())
            : null,
        healthProblem: json['healthProblem'] ?? false,
        healthDetails: json['healthDetails'],
        inclusionStudent: json['inclusionStudent'] ?? false,
        inclusionDetails: json['inclusionDetails'],
        inclusionCertificate: json['inclusionCertificate'],
        contactImpediment: json['contactImpediment'] ?? false,
        contactImpedimentDetails: json['contactImpedimentDetails'],
        legalProceedings: json['legalProceedings'] ?? false,
        legalDetails: json['legalDetails'],
        legalCertificate: json['legalCertificate'],
        status: json['status'] ?? 'PENDING'
    );
  }
}