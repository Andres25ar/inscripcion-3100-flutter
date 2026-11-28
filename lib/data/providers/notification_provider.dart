import 'package:flutter/cupertino.dart';
import 'package:inscripcion_eet31k00/data/services/notification_service.dart';

import '../models/notification/notification_request_model.dart';
import '../models/notification/notification_response_model.dart';

class NotificationProvider extends ChangeNotifier {
  final NotificationService _service = NotificationService();

  bool isLoading = false;
  String? errorMessage;
  List<NotificationResponseModel> notifications = [];

  int get unreadCount =>
      notifications.where((notification) => !notification.isRead).length;

  Future<bool> sendNotification(
      NotificationRequestModel request, String token) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      await _service.sendNotification(request, token);
      return true;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchInbox(String token) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      notifications = await _service.getInbox(token);
    } catch (e) {
      errorMessage = e.toString();
      notifications = [];
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
