import 'package:flutter/material.dart';

import '../../core/api/api_exception.dart';
import '../models/inscription/inscription_detail_response_model.dart';
import '../models/inscription/inscription_request_model.dart';
import '../models/inscription/inscription_response_model.dart';
import '../models/inscription/update_inscription_request_model.dart';
import '../services/registration_service.dart';
///8/12
import 'dart:typed_data';

class RegistrationProvider extends ChangeNotifier {
  final RegistrationService _service = RegistrationService();

  bool isLoading = false;
  String? errorMessage;
  Map<String, List<String>> fieldErrors = const {};
  List<InscriptionResponseModel> myInscriptions = [];

  InscriptionDetailResponseModel? currentDetail;
  bool isLoadingDetail = false;
  String? detailErrorMessage;

  bool isSubmittingReply = false;
  String? replyErrorMessage;

  bool isUpdating = false;
  String? updateErrorMessage;
  Map<String, List<String>> updateFieldErrors = const {};

  Future<void> fetchMyRegistrations(String token) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      myInscriptions = await _service.getMyRegistrations(token);
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<InscriptionDetailResponseModel?> fetchRegistrationDetail(
    String token,
    String id,
  ) async {
    isLoadingDetail = true;
    detailErrorMessage = null;
    notifyListeners();

    try {
      final detail = await _service.getRegistrationDetail(token, id);
      currentDetail = detail;
      return detail;
    } on ApiException catch (e) {
      detailErrorMessage = e.message;
      return null;
    } catch (e) {
      detailErrorMessage = e.toString();
      return null;
    } finally {
      isLoadingDetail = false;
      notifyListeners();
    }
  }

  Future<bool> replyReassignment({
    required String token,
    required String registrationId,
    required bool accept,
  }) async {
    isSubmittingReply = true;
    replyErrorMessage = null;
    notifyListeners();

    try {
      await _service.replyReassignment(token, registrationId, accept);
      return true;
    } on ApiException catch (e) {
      replyErrorMessage = e.message;
      return false;
    } catch (e) {
      replyErrorMessage = e.toString();
      return false;
    } finally {
      isSubmittingReply = false;
      notifyListeners();
    }
  }

  Future<bool> submitRegistration({
    required String token,
    required InscriptionRequestModel request,
    Map<String, String> certificates = const {},
  }) async {
    isLoading = true;
    errorMessage = null;
    fieldErrors = const {};
    notifyListeners();

    try {
      await _service.createRegistration(
        token: token,
        request: request,
        certificates: certificates,
      );
      return true;
    } on ApiException catch (e) {
      errorMessage = e.message;
      fieldErrors = e.errors;
      return false;
    } catch (e) {
      errorMessage = e.toString();
      fieldErrors = const {};
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateRegistration({
    required String token,
    required String registrationId,
    required UpdateInscriptionRequestModel request,
    Map<String, String> certificates = const {},
  }) async {
    isUpdating = true;
    updateErrorMessage = null;
    updateFieldErrors = const {};
    notifyListeners();

    try {
      await _service.updateRegistration(
        token: token,
        registrationId: registrationId,
        request: request,
        certificates: certificates,
      );
      return true;
    } on ApiException catch (e) {
      updateErrorMessage = e.message;
      updateFieldErrors = e.errors;
      return false;
    } catch (e) {
      updateErrorMessage = e.toString();
      updateFieldErrors = const {};
      return false;
    } finally {
      isUpdating = false;
      notifyListeners();
    }
  }
  ///8/12
  bool isDownloadingReceipt = false;
  bool isSendingReceipt = false;
  String? receiptErrorMessage;
  int? receiptErrorStatusCode;

  Future<Uint8List?> downloadReceipt({
    required String token,
    required String registrationId,
  }) async {
    isDownloadingReceipt = true;
    receiptErrorMessage = null;
    receiptErrorStatusCode = null;
    notifyListeners();

    try {
      return await _service.downloadReceiptPdf(token, registrationId);
    } on ApiException catch (e) {
      receiptErrorMessage = e.message;
      receiptErrorStatusCode = e.statusCode;
      return null;
    } catch (e) {
      receiptErrorMessage = 'Error de conexión al descargar el comprobante.';
      return null;
    } finally {
      isDownloadingReceipt = false;
      notifyListeners();
    }
  }

  Future<String?> sendReceiptEmail({
    required String token,
    required String registrationId,
  }) async {
    isSendingReceipt = true;
    receiptErrorMessage = null;
    receiptErrorStatusCode = null;
    notifyListeners();

    try {
      return await _service.sendReceiptByEmail(token, registrationId);
    } on ApiException catch (e) {
      receiptErrorMessage = e.message;
      receiptErrorStatusCode = e.statusCode;
      return null;
    } catch (e) {
      receiptErrorMessage = 'No se pudo enviar el comprobante por correo.';
      return null;
    } finally {
      isSendingReceipt = false;
      notifyListeners();
    }
  }
}
