import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/services/auth_service.dart';
import '../domain/auth_repository_interface.dart';
import 'package:project/features/auth/data/models/user_model.dart';

class AuthRepository implements IAuthRepository {
  final UserSessionService userSessionService; // Add dependency
  final _baseUrl = dotenv.env['API_URL'];
  String? _token;
  String? _userId;

  AuthRepository({required this.userSessionService});

  // Helper to format headers with token
  Map<String, String> _headers({String? token}) {
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // Set token and extract user ID from JWT
  void setToken(String token) {
    _token = token;
    try {
      final parts = token.split('.');
      if (parts.length == 3) {
        final payload = json.decode(
          utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
        );
        _userId = payload['id'] ?? payload['sub'];
      }
    } catch (e) {
      print('Error extracting user ID from token: $e');
      _userId = null;
    }
  }

  @override
  Future<String?> getToken() async {
    final session = await userSessionService.getSession();
    if (session != null && session['token'] != null) {
      final token = session['token'] as String;
      try {
        final parts = token.split('.');
        if (parts.length == 3) {
          final payload = json.decode(
            utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
          );
          final exp = payload['exp'] as int?;
          if (exp != null) {
            final expiryDate = DateTime.fromMillisecondsSinceEpoch(exp * 1000);
            if (DateTime.now().isAfter(expiryDate)) {
              await userSessionService.clear();
              return null;
            }
          }
        }
      } catch (e) {
        await userSessionService.clear();
        return null;
      }
      setToken(token);
      return token;
    }
    return null;
  }

  @override
  Future<String> login(String email, String password) async {
    final url = Uri.parse('$_baseUrl/api/auth/login');
    try {
      final response = await http.post(
        url,
        headers: _headers(),
        body: jsonEncode({'email': email, 'password': password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final token = data['token'];
        final decodedToken = jsonDecode(
          utf8.decode(
            base64Url.decode(base64Url.normalize(token.split('.')[1])),
          ),
        );
        final userId = decodedToken['id'] ?? decodedToken['sub'];
        final userEmail = decodedToken['email'];

        // Save token in memory
        setToken(token);

        // Save full session with user_data
        await userSessionService.saveSession({
          'userId': userId,
          'token': token,
          'email': userEmail,
          'user_data': {
            'id': userId,
            'email': userEmail,
            'userName': decodedToken['userName'] ?? '',
            'firstName': decodedToken['firstName'] ?? '',
            'lastName': decodedToken['lastName'] ?? '',
            'emailVerified': decodedToken['emailVerified'] ?? false,
          },
        });

        return token;
      } else {
        print('Login failed: ${response.statusCode}, ${response.body}');
        throw Exception('Login failed: ${response.body}');
      }
    } catch (e) {
      print('Error during login request: $e');
      throw Exception('Login request error: ${e.toString()}');
    }
  }

  @override
  Future<String> socialLoginGoogle(String idToken) async {
    final url = Uri.parse('$_baseUrl/api/auth/social/google');

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'idToken': idToken}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final token = data['accessToken'];
      final decodedToken = jsonDecode(
        utf8.decode(base64Url.decode(base64Url.normalize(token.split('.')[1]))),
      );
      final userId = decodedToken['id'] ?? decodedToken['sub'];
      final userEmail = decodedToken['email'];

      // Save token in memory
      setToken(token);

      // Save full session with user_data
      await userSessionService.saveSession({
        'userId': userId,
        'token': token,
        'email': userEmail,
        'user_data': {
          'id': userId,
          'email': userEmail,
          'userName': decodedToken['userName'] ?? '',
          'firstName':
              decodedToken['firstName'] ?? decodedToken['given_name'] ?? '',
          'lastName':
              decodedToken['lastName'] ?? decodedToken['family_name'] ?? '',
          'emailVerified':
              decodedToken['emailVerified'] ??
              decodedToken['email_verified'] ??
              true,
        },
      });

      return token;
    } else {
      throw Exception('Social login failed: ${response.body}');
    }
  }

  @override
  Future<UserModel> register({
    required String userName,
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    final url = Uri.parse('$_baseUrl/api/auth/registerwithoutcaptcha');

    print('Registering user at: $url');

    final requestBody = {
      'userName': userName,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'password': password,
      'confirmPassword': confirmPassword,
    };

    try {
      final response = await http.post(
        url,
        headers: _headers(),
        body: jsonEncode(requestBody),
      );

      print('Registration response: ${response.statusCode}, ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return UserModel.fromJson(data['user']);
      } else {
        throw Exception('Registration failed: ${response.body}');
      }
    } catch (e) {
      print('Error during registration request: $e');
      throw Exception('Registration request error: ${e.toString()}');
    }
  }

  @override
  Future<void> forgotPassword(String email) async {
    final url = Uri.parse('$_baseUrl/api/auth/forgot-password');

    try {
      final response = await http.post(
        url,
        headers: _headers(),
        body: jsonEncode({'email': email, 'platform': 'mobile'}),
      );

      if (response.statusCode != 200) {
        print(
          'Forgot password failed: ${response.statusCode}, ${response.body}',
        );
        throw Exception('Forgot password failed: ${response.body}');
      }
    } catch (e) {
      print('Error during forgot password request: $e');
      throw Exception('Forgot password request error: ${e.toString()}');
    }
  }

  @override
  Future<void> resetPassword({
    required String token,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final url = Uri.parse('$_baseUrl/api/auth/reset-password');

    try {
      final response = await http.post(
        url,
        headers: _headers(),
        body: jsonEncode({
          'token': token,
          'newPassword': newPassword,
          'confirmPassword': confirmPassword,
        }),
      );

      if (response.statusCode != 200) {
        print(
          'Reset password failed: ${response.statusCode}, ${response.body}',
        );
        throw Exception('Reset password failed: ${response.body}');
      }
    } catch (e) {
      print('Error during reset password request: $e');
      throw Exception('Reset password request error: ${e.toString()}');
    }
  }

  @override
  Future<void> saveToken(String token) async {
    // Implement token storage using SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
    setToken(token); // Also save in memory
  }

  @override
  Future<void> updatePassword({
    required String currentPassword,
    required String newPassword,
    required String token,
  }) async {
    final url = Uri.parse('$_baseUrl/api/auth/update-password');

    final response = await http.patch(
      url,
      headers: _headers(token: token),
      body: jsonEncode({
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      }),
    );

    if (response.statusCode == 200) {
      print('Password updated successfully.');
    } else {
      throw Exception('Failed to update password: ${response.body}');
    }
  }

  @override
  Future<void> verifyEmail(String verificationToken) async {
    final url = Uri.parse('$_baseUrl/api/auth/verify-email');

    try {
      final response = await http.post(
        url,
        headers: _headers(),
        body: jsonEncode({'token': verificationToken}),
      );

      if (response.statusCode != 200) {
        print(
          'Email verification failed: ${response.statusCode}, ${response.body}',
        );
        throw Exception('Email verification failed: ${response.body}');
      }
    } catch (e) {
      print('Error during email verification request: $e');
      throw Exception('Email verification request error: ${e.toString()}');
    }
  }

  bool isTokenExpired(String? token) {
    if (token == null || token.isEmpty) {
      return true;
    }

    try {
      // Split the token into its components
      final parts = token.split('.');
      if (parts.length != 3) {
        return true; // Not a valid JWT format
      }

      // Add padding to the base64 string if needed
      String payload = parts[1];
      while (payload.length % 4 != 0) {
        payload += '=';
      }

      // Replace URL-safe characters
      payload = payload.replaceAll('-', '+').replaceAll('_', '/');

      // Decode the payload
      final decoded = utf8.decode(base64.decode(payload));
      final Map<String, dynamic> data = json.decode(decoded);

      // Check expiration
      if (data.containsKey('exp')) {
        final int expiryTime = data['exp'];
        final DateTime expiry = DateTime.fromMillisecondsSinceEpoch(
          expiryTime * 1000,
        );
        return DateTime.now().isAfter(expiry);
      }

      return true; // No expiration claim found, assume expired
    } catch (e) {
      print('Error decoding token: $e');
      return true; // If there's any error in parsing, assume token is expired
    }
  }

  @override
  Future<void> resendVerificationEmail(String email) async {
    final url = Uri.parse('$_baseUrl/api/auth/resend-confirmation');

    try {
      final response = await http.post(
        url,
        headers: _headers(),
        body: jsonEncode({'email': email}),
      );

      if (response.statusCode != 200) {
        print(
          'Resend verification email failed: ${response.statusCode}, ${response.body}',
        );
        throw Exception('Resend verification email failed: ${response.body}');
      }
    } catch (e) {
      print('Error during resend verification email request: $e');
      throw Exception(
        'Resend verification email request error: ${e.toString()}',
      );
    }
  }

  @override
  Future<void> updateEmail({
    required String userId,
    required String token,
    required String newEmail,
  }) async {
    final url = Uri.parse('$_baseUrl/api/auth/$userId/email');

    try {
      final response = await http.put(
        url,
        headers: _headers(token: token),
        body: jsonEncode({'email': newEmail}),
      );

      if (response.statusCode != 200) {
        print('Update email failed: ${response.statusCode}, ${response.body}');
        throw Exception('Update email failed: ${response.body}');
      }
    } catch (e) {
      print('Error during update email request: $e');
      throw Exception('Update email request error: ${e.toString()}');
    }
  }

  @override
  Future<void> updateUsername({
    required String userId,
    required String token,
    required String newUsername,
  }) async {
    final url = Uri.parse('$_baseUrl/api/auth/$userId/username');

    try {
      final response = await http.put(
        url,
        headers: _headers(token: token),
        body: jsonEncode({'userName': newUsername}),
      );

      if (response.statusCode != 200) {
        print(
          'Update username failed: ${response.statusCode}, ${response.body}',
        );
        throw Exception('Update username failed: ${response.body}');
      }
    } catch (e) {
      print('Error during update username request: $e');
      throw Exception('Update username request error: ${e.toString()}');
    }
  }

  @override
  Future<void> deleteAccount({
    required String userId,
    required String token,
  }) async {
    final url = Uri.parse('$_baseUrl/api/auth/$userId');

    try {
      final response = await http.delete(url, headers: _headers(token: token));

      if (response.statusCode != 200) {
        print(
          'Delete account failed: ${response.statusCode}, ${response.body}',
        );
        throw Exception('Delete account failed: ${response.body}');
      }
    } catch (e) {
      print('Error during delete account request: $e');
      throw Exception('Delete account request error: ${e.toString()}');
    }
  }
}
