import 'package:inscripcion_eet31k00/data/models/admin/staff_response_model.dart';

class NotificationResponseModel {
  final int notificationId;
  final DateTime date;
  final String content;
  final StaffResponseModel sender;

  NotificationResponseModel({
    required this.notificationId,
    required this.date,
    required this.content,
    required this.sender
  });

  factory NotificationResponseModel.fromJson(Map<String, dynamic> json){
    return NotificationResponseModel(
        notificationId: json['notificationId'] ?? 0,
        date: json['date'] != null
          ? DateTime.tryParse(json['date'].toString()) ?? DateTime.now()
        : DateTime.now(),
        content: json['content'] ?? '',
        sender: StaffResponseModel.fromJson(json['sender'] ?? {})
    );
  }
}