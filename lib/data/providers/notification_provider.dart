import 'package:flutter/cupertino.dart';
import 'package:inscripcion_eet31k00/data/services/notification_service.dart';

import '../models/notification/notification_request_model.dart';

class NotificationProvider extends ChangeNotifier {
  final NotificationService _service = NotificationService();

  bool isLoading = false;
  String? errorMessage;

  Future<bool> sendNotification(NotificationRequestModel request, String token) async {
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

  Future<bool> markAsRead(int notificationId, String token) async {
    try {
      await _service.readNotification(notificationId, token);
      return true;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    }
  }

  Future<void> fetchNotification (String token) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try{
      await _service.getAllNotification(token);
    } catch(e){
      errorMessage = e.toString();
    } finally{
      isLoading = false;
      notifyListeners();
    }
  }
}