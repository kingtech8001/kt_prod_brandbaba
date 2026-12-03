import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String baseUrl = "https://apiengine.kingtechnology.in/api";

  /// SAFE JSON DECODER
  static dynamic _parseResponse(http.Response res) {
    try {
      final body = res.body.trim();
      if (body.startsWith("{") || body.startsWith("[")) {
        return jsonDecode(body);
      }
      return {
        "success": false,
        "message":
            "Server error (${res.statusCode}): Unexpected response format",
      };
    } catch (e) {
      return {"success": false, "message": "Failed to parse server response"};
    }
  }

  /// LOGIN
  static Future login(String email, String password) async {
    try {
      var res = await http.post(
        Uri.parse("$baseUrl/login"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": email, "password": password}),
      );

      var data = _parseResponse(res);
      print("LOGIN RESPONSE: $data"); // 🔥 DEBUG
      return data;
    } catch (e) {
      return {"success": false, "message": "Network error: $e"};
    }
  }

  /// REGISTER
  static Future register(String name, String email, String password) async {
    try {
      var res = await http.post(
        Uri.parse("$baseUrl/register"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"name": name, "email": email, "password": password}),
      );

      return _parseResponse(res);
    } catch (e) {
      return {"success": false, "message": "Network error: $e"};
    }
  }

  /// 🔥 SEND OTP
  static Future forgotPassword(String email) async {
    try {
      var res = await http.post(
        Uri.parse("$baseUrl/forgot-password"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": email}),
      );

      return _parseResponse(res);
    } catch (e) {
      return {"success": false, "message": "Network error: $e"};
    }
  }

  /// 🔥 VERIFY OTP + RESET PASSWORD
  static Future verifyOtpReset(
    String email,
    String otp,
    String newPassword,
  ) async {
    try {
      var res = await http.post(
        Uri.parse("$baseUrl/verify-otp-reset"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": email,
          "otp": otp,
          "newPassword": newPassword,
        }),
      );

      return _parseResponse(res);
    } catch (e) {
      return {"success": false, "message": "Network error: $e"};
    }
  }

  /// DELETE ACCOUNT
  static Future deleteAccount(String email, String password) async {
    try {
      var res = await http.post(
        Uri.parse("$baseUrl/delete-user"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": email, "password": password}),
      );

      return _parseResponse(res);
    } catch (e) {
      return {"success": false, "message": "Server Error"};
    }
  }

  /// 🔥 CHANGE PASSWORD
  static Future changePassword(
    String email,
    String oldPassword,
    String newPassword,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      String token = prefs.getString("token") ?? "";

      print("TOKEN USED: $token"); // 🔥 DEBUG

      if (token.isEmpty) {
        return {
          "success": false,
          "message": "Token missing, please login again",
        };
      }

      var response = await http.post(
        Uri.parse("$baseUrl/change-password"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode({
          "email": email,
          "oldPassword": oldPassword,
          "newPassword": newPassword,
        }),
      );

      var data = _parseResponse(response);
      print("CHANGE PASSWORD RESPONSE: $data"); // 🔥 DEBUG
      return data;
    } catch (e) {
      return {"success": false, "message": e.toString()};
    }
  }
}
