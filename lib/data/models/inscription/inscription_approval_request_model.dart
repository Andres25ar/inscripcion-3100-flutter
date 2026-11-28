class InscriptionApprovalRequestModel {
  final String inscriptionId;
  final bool isApproved;
  final String? pendingSubject;
  final String? pendingDocumentation;
  final String? comment;

  InscriptionApprovalRequestModel({
    required this.inscriptionId,
    required this.isApproved,
    this.pendingSubject,
    this.pendingDocumentation,
    this.comment,
  });

  Map<String, dynamic> toJson() {
    return {
      'inscriptionId': inscriptionId,
      'isApproved': isApproved,
      'pendingSubject': pendingSubject,
      'pendingDocumentation': pendingDocumentation,
      'comment': comment,
    };
  }
}