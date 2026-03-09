import 'package:flutter/foundation.dart';
import 'auth_service.dart';

class QRScannerService {

  static String extractQrId(String rawQR) {
    String qrId = AuthService.extractQrId(rawQR);
    debugPrint("Extracted QRID: $qrId");
    return qrId;
  }

  static Future<String> validateQr(String qrId) async {
    try {
      String result = await AuthService.validateQR(qrId);
      return result;
    } catch (e) {
      debugPrint("Validation Error: $e");
      return "Connection Error";
    }
  }

}