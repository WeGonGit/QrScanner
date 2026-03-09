import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class AuthService {
  static String? token;

  static const String _baseUrl =
      "https://hybrid-auth-be-bff.onrender.com/api/v1/auth";

  static Future<void> initAuth() async {
    final response = await http.post(
      Uri.parse("$_baseUrl/init"),
      headers: {
        "Content-Type": "application/json",
        "X-journey-name": "LAS",
      },
    );

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      token = body["data"]["accessToken"];

      debugPrint("Auth Token: $token");
    } else {
      throw Exception("Auth initialization failed");
    }
  }

  /// EXTRACT ULID FROM QR URL
  static String extractQrId(String url) {
    try {
      Uri uri = Uri.parse(url);
      return uri.queryParameters['ulid'] ?? "";
    } catch (e) {
      return "";
    }
  }

  /// VALIDATE QR API
  static Future<String> validateQR(String qrId) async {
    try {
      await initAuth();

      if (token == null) {
        return "Auth initialization failed";
      }

      final response = await http.post(
        Uri.parse("$_baseUrl/qr/validate/$qrId"),
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
          "User-Agent": "Flutter-Mobile-App",
          "Authorization": "Bearer $token",
        },
      );

      if (response.body.isEmpty) {
        return "Server returned ${response.statusCode}";
      }

      final data = jsonDecode(response.body);
      String status = data["status"] ?? "UNKNOWN";

      switch (status) {
        case "VALID":
          return "QR VALID\nLogin Approved";
        case "EXPIRED":
          return "QR EXPIRED\nPlease refresh QR.";
        case "APPROVED":
          return "Login approved.";
        default:
          return "Status: $status";
      }
    } catch (e) {
      return "Connection Error\n$e";
    }
  }
}