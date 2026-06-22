class NotificationRequestModel {
  final String content;
  final int? userNotified;

  NotificationRequestModel({
    required this.content,
    this.userNotified,
  });

  Map<String, dynamic> toJson() {
    return{
      'content': content,
      'userNotified': userNotified,
    };
  }
}