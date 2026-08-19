import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart'
    show SharedPreferences;

class AuthService {
  static const String baseUrl = "http://10.0.2.2:8000/api";

  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/register"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "name": name,
          "email": email,
          "password": password,
          "password_confirmation": passwordConfirmation,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201) {
        return {
          "success": true,
          "message": data["message"],
          "user": data["user"],
          "token": data["token"],
        };
      } else {
        return {
          "success": false,
          "message": data["message"] ?? "Registration failed.",
          "errors": data["errors"],
        };
      }
    } catch (e) {
      return {"success": false, "message": "An unexpected error occurred."};
    }
  }

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl/login"),
      headers: {
        "Content-Type": "application/json",
        "Accept": "application/json",
      },
      body: jsonEncode({"email": email, "password": password}),
    );

    final data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      String token = data["token"];
      String role = data['role'];

      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString("token", token);
      await prefs.setString("role", role);
      await prefs.setString("email", email);

      return {
        "success": true,
        "message": data["message"],
        "role": role,
        "email": email,
      };
    }

    return {
      "success": false,
      "message": data["message"] ?? "Login failed.",
      "errors": data["errors"],
    };
  }

  static Future<String?> getToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString("token");
  }

  static Future<Map?> index() async {
    String? token = await getToken();

    final response = await http.get(
      Uri.parse("$baseUrl/index"),
      headers: {"Authorization": "Bearer $token", "Accept": "application/json"},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    return null;
  }

  static Future<void> logout() async {
    String? token = await getToken();

    await http.post(
      Uri.parse("$baseUrl/logout"),
      headers: {"Authorization": "Bearer $token", "Accept": "application/json"},
    );

    final prefs = await SharedPreferences.getInstance();

    await prefs.remove("token");
    await prefs.remove("role");
    await prefs.remove("email");
  }

  static Future<Map<String, dynamic>> sentOtp({required String email}) async {
    final response = await http.post(
      Uri.parse("$baseUrl/forgot-password"),
      headers: {
        "Content-Type": "application/json",
        "Accept": "application/json",
      },
      body: jsonEncode({"email": email}),
    );
    final data = jsonDecode(response.body);

    return {"success": data["success"], "message": data["message"]};
  }

  static Future<Map<String, dynamic>> verifyOtp({
    required String email,
    required String otp,
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl/verify-otp"),
      headers: {
        "Content-Type": "application/json",
        "Accept": "application/json",
      },
      body: jsonEncode({"email": email, "otp": otp}),
    );

    final data = jsonDecode(response.body);

    return {"success": data["success"], "message": data["message"]};
  }

  static Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String otp,
    required String password,
    required String passwordConfirmation,
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl/reset-password"),

      headers: {
        "Content-Type": "application/json",
        "Accept": "application/json",
      },

      body: jsonEncode({
        "email": email,
        "otp": otp,
        "password": password,
        "password_confirmation": passwordConfirmation,
      }),
    );

    final data = jsonDecode(response.body);

    return {"success": data["success"], "message": data["message"]};
  }

  static Future<Map<String, dynamic>> resendOtp({required String email}) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/forgot-password/resend-otp"),

        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },

        body: jsonEncode({"email": email}),
      );

      final data = jsonDecode(response.body);

      return {
        "success": data["success"] ?? false,
        "message": data["message"] ?? "Something went wrong.",
      };
    } catch (e) {
      return {"success": false, "message": "Server error."};
    }
  }
}
