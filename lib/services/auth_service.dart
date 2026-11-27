import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String baseUrl = "https://us-central1-pdf-merge-a77ae.cloudfunctions.net/api";

  /// LOGIN
  static Future login(String email, String password) async {
    var res = await http.post(Uri.parse("$baseUrl/login"), headers: {"Content-Type": "application/json"}, body: jsonEncode({"email": email, "password": password}));

    var data = jsonDecode(res.body);

    print("LOGIN RESPONSE: $data"); // 🔥 DEBUG

    return data;
  }

  /// REGISTER
  static Future register(String name, String email, String password) async {
    var res = await http.post(
      Uri.parse("$baseUrl/register"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"name": name, "email": email, "password": password}),
    );

    return jsonDecode(res.body);
  }

  /// 🔥 SEND OTP
  static Future forgotPassword(String email) async {
    var res = await http.post(Uri.parse("$baseUrl/forgot-password"), headers: {"Content-Type": "application/json"}, body: jsonEncode({"email": email}));

    return jsonDecode(res.body);
  }

  /// 🔥 VERIFY OTP + RESET PASSWORD
  static Future verifyOtpReset(String email, String otp, String newPassword) async {
    var res = await http.post(
      Uri.parse("$baseUrl/verify-otp-reset"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"email": email, "otp": otp, "newPassword": newPassword}),
    );

    return jsonDecode(res.body);
  }

  /// DELETE ACCOUNT
  static Future deleteAccount(String email, String password) async {
    var res = await http.post(Uri.parse("$baseUrl/delete-user"), headers: {"Content-Type": "application/json"}, body: jsonEncode({"email": email, "password": password}));

    try {
      return jsonDecode(res.body);
    } catch (e) {
      return {"success": false, "message": "Server Error"};
    }
  }

  /// 🔥 CHANGE PASSWORD (FINAL FIXED)
  static Future changePassword(String email, String oldPassword, String newPassword) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      String token = prefs.getString("token") ?? "";

      print("TOKEN USED: $token"); // 🔥 DEBUG

      /// ❗ TOKEN EMPTY CHECK
      if (token.isEmpty) {
        return {"success": false, "message": "Token missing, please login again"};
      }

      var response = await http.post(
        Uri.parse("$baseUrl/change-password"),
        headers: {"Content-Type": "application/json", "Authorization": "Bearer $token"},
        body: jsonEncode({"email": email, "oldPassword": oldPassword, "newPassword": newPassword}),
      );

      var data = jsonDecode(response.body);

      print("CHANGE PASSWORD RESPONSE: $data"); // 🔥 DEBUG

      return data;
    } catch (e) {
      return {"success": false, "message": e.toString()};
    }
  }
}
