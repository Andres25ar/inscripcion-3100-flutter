class NotificationResponseModel {
  final String id;
  final String title;
  final String content;
  final bool isRead;
  final DateTime? readAt;
  final bool hasAttachment;
  final String? attachmentUrl;
  final DateTime sentAt;

  NotificationResponseModel({
    required this.id,
    required this.title,
    required this.content,
    required this.isRead,
    this.readAt,
    required this.hasAttachment,
    this.attachmentUrl,
    required this.sentAt,
  });

  factory NotificationResponseModel.fromJson(Map<String, dynamic> json) {
    return NotificationResponseModel(
      id: (json['id'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      content: (json['content'] as String?) ?? '',
      isRead: (json['isRead'] as bool?) ?? false,
      readAt: json['readAt'] != null
          ? DateTime.tryParse(json['readAt'].toString())
          : null,
      hasAttachment: (json['hasAttachment'] as bool?) ?? false,
      attachmentUrl: json['attachmentUrl'] as String?,
      sentAt: json['sentAt'] != null
          ? DateTime.tryParse(json['sentAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}
