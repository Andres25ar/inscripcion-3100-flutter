import '../course/course_response_model.dart';
import '../student/student_response_model.dart';

class InscriptionDetailResponseModel {
  final String id;
  final String status;
  final StudentResponseModel student;
  final CourseResponseModel course;
  final CourseResponseModel? proposedCourse;
  final String? reassignmentReason;
  final String? observations;
  final String? pendingSubjects;
  final String? missingDocumentation;
  final String? institutionOfOrigin;
  final String? relationship;
  final bool photoAuthorization;
  final bool healthProblem;
  final bool inclusionStudent;
  final bool contactImpediment;
  final bool legalProceedings;
  final bool hasHealthProblemCertificate;
  final bool hasInclusionStudentCertificate;
  final bool hasContactImpedimentCertificate;
  final bool hasLegalProceedingsCertificate;
  final String? healthProblemCertificateMessage;
  final String? inclusionStudentCertificateMessage;
  final String? contactImpedimentCertificateMessage;
  final String? legalProceedingsCertificateMessage;
  final String? fileNumber;
  final String? book;
  final String? folio;

  InscriptionDetailResponseModel({
    required this.id,
    required this.status,
    required this.student,
    required this.course,
    this.proposedCourse,
    this.reassignmentReason,
    this.observations,
    this.pendingSubjects,
    this.missingDocumentation,
    this.institutionOfOrigin,
    this.relationship,
    this.photoAuthorization = false,
    this.healthProblem = false,
    this.inclusionStudent = false,
    this.contactImpediment = false,
    this.legalProceedings = false,
    this.hasHealthProblemCertificate = false,
    this.hasInclusionStudentCertificate = false,
    this.hasContactImpedimentCertificate = false,
    this.hasLegalProceedingsCertificate = false,
    this.healthProblemCertificateMessage,
    this.inclusionStudentCertificateMessage,
    this.contactImpedimentCertificateMessage,
    this.legalProceedingsCertificateMessage,
    this.fileNumber,
    this.book,
    this.folio,
  });

  factory InscriptionDetailResponseModel.fromJson(Map<String, dynamic> json) {
    final studentJson = json['student'];
    final courseJson = json['course'];
    final proposedCourseJson = json['proposedCourse'];

    return InscriptionDetailResponseModel(
      id: (json['id'] ?? json['registrationId'])?.toString() ?? '',
      status: json['status']?.toString() ?? 'PENDING',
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
      proposedCourse: proposedCourseJson is Map
          ? CourseResponseModel.fromJson(
              proposedCourseJson is Map<String, dynamic>
                  ? proposedCourseJson
                  : Map<String, dynamic>.from(proposedCourseJson),
            )
          : null,
      reassignmentReason: json['reassignmentReason']?.toString(),
      observations: json['observations']?.toString(),
      pendingSubjects: json['pendingSubjects']?.toString(),
      missingDocumentation:
          (json['missingDocumentation'] ?? json['pendingDocumentation'])
              ?.toString(),
      institutionOfOrigin: json['institutionOfOrigin']?.toString(),
      relationship: json['relationship']?.toString(),
      photoAuthorization: json['photoAuthorization'] == true,
      healthProblem: json['healthProblem'] == true,
      inclusionStudent: json['inclusionStudent'] == true,
      contactImpediment: json['contactImpediment'] == true,
      legalProceedings: json['legalProceedings'] == true,
      hasHealthProblemCertificate:
          json['hasHealthProblemCertificate'] == true,
      hasInclusionStudentCertificate:
          json['hasInclusionStudentCertificate'] == true,
      hasContactImpedimentCertificate:
          json['hasContactImpedimentCertificate'] == true,
      hasLegalProceedingsCertificate:
          json['hasLegalProceedingsCertificate'] == true,
      healthProblemCertificateMessage:
          json['healthProblemCertificateMessage']?.toString(),
      inclusionStudentCertificateMessage:
          json['inclusionStudentCertificateMessage']?.toString(),
      contactImpedimentCertificateMessage:
          json['contactImpedimentCertificateMessage']?.toString(),
      legalProceedingsCertificateMessage:
          json['legalProceedingsCertificateMessage']?.toString(),
      fileNumber: json['fileNumber']?.toString(),
      book: json['book']?.toString(),
      folio: json['folio']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'status': status,
      'student': {
        'id': student.studentId,
        'studentCuil': student.studentCuil,
        'firstName': student.firstName,
        'lastName': student.lastName,
      },
      'course': {
        'id': course.id,
        'year': course.year,
        'studyYear': course.studyYear,
        'division': course.division,
        'cycle': course.cycle,
        'shift': course.shift,
        'speciality': course.speciality,
      },
      if (proposedCourse != null)
        'proposedCourse': {
          'id': proposedCourse!.id,
          'year': proposedCourse!.year,
          'studyYear': proposedCourse!.studyYear,
          'division': proposedCourse!.division,
          'cycle': proposedCourse!.cycle,
          'shift': proposedCourse!.shift,
          'speciality': proposedCourse!.speciality,
        },
      'reassignmentReason': reassignmentReason,
      'observations': observations,
      'pendingSubjects': pendingSubjects,
      'missingDocumentation': missingDocumentation,
      'institutionOfOrigin': institutionOfOrigin,
      'relationship': relationship,
      'photoAuthorization': photoAuthorization,
      'healthProblem': healthProblem,
      'inclusionStudent': inclusionStudent,
      'contactImpediment': contactImpediment,
      'legalProceedings': legalProceedings,
      'hasHealthProblemCertificate': hasHealthProblemCertificate,
      'hasInclusionStudentCertificate': hasInclusionStudentCertificate,
      'hasContactImpedimentCertificate': hasContactImpedimentCertificate,
      'hasLegalProceedingsCertificate': hasLegalProceedingsCertificate,
      'healthProblemCertificateMessage': healthProblemCertificateMessage,
      'inclusionStudentCertificateMessage': inclusionStudentCertificateMessage,
      'contactImpedimentCertificateMessage': contactImpedimentCertificateMessage,
      'legalProceedingsCertificateMessage': legalProceedingsCertificateMessage,
      'fileNumber': fileNumber,
      'book': book,
      'folio': folio,
    };
  }
}
