import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:developer' as dev;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:project/config/app_config.dart';

class ProfilepageApi {
  static const Duration requestTimeout = Duration(seconds: 30);
  final String baseUrl = '${AppConfig.apiUrl}/api';
  final String? token;
  final http.Client client;

  ProfilepageApi(this.token, {http.Client? client})
    : client = client ?? http.Client();

  Future<Map<String, String>> getHeaders() async {
    if (token == null || token!.isEmpty) {
      throw Exception("No authentication token available. Please log in.");
    }

    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
      'ngrok-skip-browser-warning': 'true',
    };
  }

  Future<Map<String, dynamic>> createDefaultProfile(String email) async {
    try {
      dev.log(
        'Creating default profile for email: $email',
        name: 'ProfilepageApi',
      );

      final response = await client
          .put(
            Uri.parse('$baseUrl/profiles/me'),
            headers: await getHeaders(),
            body: jsonEncode({
              'headline': 'Software Developer',
              'bio': 'New user',
              'location': 'Unknown',
              'industry': 'Tech',
              'firstName': '',
              'lastName': '',
            }),
          )
          .timeout(requestTimeout);

      dev.log(
        'Create default profile response status: ${response.statusCode}',
        name: 'ProfilepageApi',
      );
      dev.log(
        'Create default profile response body: ${response.body}',
        name: 'ProfilepageApi',
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = jsonDecode(response.body);
        dev.log(
          'Default profile created successfully for $email',
          name: 'ProfilepageApi',
        );
        return responseData;
      } else {
        String errorMessage = 'Failed to create default profile';
        try {
          final errorData = jsonDecode(response.body);
          errorMessage =
              errorData['message']?.toString() ??
              'Failed to create default profile';
        } catch (e) {
          dev.log(
            'Failed to parse error response body: ${response.body}',
            name: 'ProfilepageApi',
          );
          errorMessage =
              'Failed to create default profile: ${response.statusCode} - ${response.body}';
        }
        throw Exception(errorMessage);
      }
    } catch (e) {
      dev.log('Error creating default profile: $e', name: 'ProfilepageApi');
      rethrow;
    }
  }

  Future<http.Response> _handleResponse(http.Response response) async {
    if (response.statusCode == 401) {
      throw Exception('Unauthorized - Please log in again');
    }
    if (response.statusCode >= 400) {
      try {
        final errorData = jsonDecode(response.body);
        final error =
            errorData['error']?.toString() ??
            errorData['message']?.toString() ??
            'Request failed';
        throw Exception(error);
      } catch (_) {
        throw Exception('Request failed with status ${response.statusCode}');
      }
    }
    return response;
  }

  // 1. Update Profile Picture
  Future<Map<String, dynamic>> updateProfilePicture(
    Uint8List bytes,
    String fileName,
  ) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/profiles/me/profile-picture'),
      );
      request.headers.addAll(await getHeaders());
      request.files.add(
        http.MultipartFile.fromBytes('file', bytes, filename: fileName),
      );

      final streamedResponse = await request.send().timeout(requestTimeout);
      final response = await http.Response.fromStream(streamedResponse);
      await _handleResponse(response);

      final data = jsonDecode(response.body);
      return data;
    } on SocketException {
      throw Exception('No internet connection');
    } on TimeoutException {
      throw Exception('Request timed out');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  // 2. Delete Profile Picture
  Future<Map<String, dynamic>> deleteProfilePicture() async {
    try {
      final response = await _handleResponse(
        await client
            .delete(
              Uri.parse('$baseUrl/profiles/me/profile-picture'),
              headers: await getHeaders(),
            )
            .timeout(requestTimeout),
      );

      return {
        'message': 'Profile picture deleted successfully',
        'profilePictureUrl': null,
      };
    } on SocketException {
      throw Exception('No internet connection');
    } on TimeoutException {
      throw Exception('Request timed out');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  // 3. Update Cover Photo
  Future<Map<String, dynamic>> updateCoverPhoto(
    Uint8List bytes,
    String fileName,
  ) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/profiles/me/cover-photo'),
      );
      request.headers.addAll(await getHeaders());
      request.files.add(
        http.MultipartFile.fromBytes('file', bytes, filename: fileName),
      );

      final streamedResponse = await request.send().timeout(requestTimeout);
      final response = await http.Response.fromStream(streamedResponse);
      await _handleResponse(response);

      final data = jsonDecode(response.body);
      return data;
    } on SocketException {
      throw Exception('No internet connection');
    } on TimeoutException {
      throw Exception('Request timed out');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  // 4. Delete Cover Photo
  Future<Map<String, dynamic>> deleteCoverPhoto() async {
    try {
      final response = await _handleResponse(
        await client
            .delete(
              Uri.parse('$baseUrl/profiles/me/cover-photo'),
              headers: await getHeaders(),
            )
            .timeout(requestTimeout),
      );

      return {
        'message': 'Cover photo deleted successfully',
        'coverPhotoUrl': null,
      };
    } on SocketException {
      throw Exception('No internet connection');
    } on TimeoutException {
      throw Exception('Request timed out');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  // 5. Update Resume
  Future<Map<String, dynamic>> updateResume(
    Uint8List bytes,
    String fileName,
  ) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/profiles/me/resume'),
      );
      request.headers.addAll(await getHeaders());
      request.files.add(
        http.MultipartFile.fromBytes('file', bytes, filename: fileName),
      );

      final streamedResponse = await request.send().timeout(requestTimeout);
      final response = await http.Response.fromStream(streamedResponse);
      await _handleResponse(response);

      final data = jsonDecode(response.body);
      return data;
    } on SocketException {
      throw Exception('No internet connection');
    } on TimeoutException {
      throw Exception('Request timed out');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  // 6. Delete Resume
  Future<Map<String, dynamic>> deleteResume() async {
    try {
      final response = await _handleResponse(
        await client
            .delete(
              Uri.parse('$baseUrl/profiles/me/resume'),
              headers: await getHeaders(),
            )
            .timeout(requestTimeout),
      );

      final data = jsonDecode(response.body);
      return data;
    } on SocketException {
      throw Exception('No internet connection');
    } on TimeoutException {
      throw Exception('Request timed out');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  // 7. Get Current User Profile
  Future<Map<String, dynamic>> getUserProfile() async {
    try {
      final response = await _handleResponse(
        await client
            .get(Uri.parse('$baseUrl/profiles/me'), headers: await getHeaders())
            .timeout(requestTimeout),
      );
      return jsonDecode(response.body);
    } on SocketException {
      throw Exception('No internet connection');
    } on TimeoutException {
      throw Exception('Request timed out');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  // 8. Update Profile
  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> data) async {
    try {
      final response = await _handleResponse(
        await client
            .put(
              Uri.parse('$baseUrl/profiles/me'),
              headers: await getHeaders(),
              body: jsonEncode(data),
            )
            .timeout(requestTimeout),
      );
      return jsonDecode(response.body);
    } on SocketException {
      throw Exception('No internet connection');
    } on TimeoutException {
      throw Exception('Request timed out');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  // 9. Add Experience
  Future<Map<String, dynamic>> addExperience(Map<String, dynamic> data) async {
    try {
      final response = await _handleResponse(
        await client
            .post(
              Uri.parse('$baseUrl/profiles/me/experience'),
              headers: await getHeaders(),
              body: jsonEncode(data),
            )
            .timeout(requestTimeout),
      );

      final responseData = jsonDecode(response.body);
      return responseData;
    } on SocketException {
      throw Exception('No internet connection');
    } on TimeoutException {
      throw Exception('Request timed out');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  // 10. Update Experience
  Future<Map<String, dynamic>> updateExperience(
    String experienceId,
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await _handleResponse(
        await client
            .put(
              Uri.parse('$baseUrl/profiles/me/experience/$experienceId'),
              headers: await getHeaders(),
              body: jsonEncode(data),
            )
            .timeout(requestTimeout),
      );

      final responseData = jsonDecode(response.body);
      return responseData;
    } on SocketException {
      throw Exception('No internet connection');
    } on TimeoutException {
      throw Exception('Request timed out');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  // 11. Delete Experience
  Future<Map<String, dynamic>> deleteExperience(String experienceId) async {
    try {
      final response = await _handleResponse(
        await client
            .delete(
              Uri.parse('$baseUrl/profiles/me/experience/$experienceId'),
              headers: await getHeaders(),
            )
            .timeout(requestTimeout),
      );

      final responseData = jsonDecode(response.body);
      return responseData;
    } on SocketException {
      throw Exception('No internet connection');
    } on TimeoutException {
      throw Exception('Request timed out');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  // 12. Add Education
  Future<Map<String, dynamic>> addEducation(Map<String, dynamic> data) async {
    try {
      final response = await _handleResponse(
        await client
            .post(
              Uri.parse('$baseUrl/profiles/me/education'),
              headers: await getHeaders(),
              body: jsonEncode(data),
            )
            .timeout(requestTimeout),
      );

      final responseData = jsonDecode(response.body);
      return responseData;
    } on SocketException {
      throw Exception('No internet connection');
    } on TimeoutException {
      throw Exception('Request timed out');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  // 13. Update Education
  Future<Map<String, dynamic>> updateEducation(
    String educationId,
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await _handleResponse(
        await client
            .put(
              Uri.parse('$baseUrl/profiles/me/education/$educationId'),
              headers: await getHeaders(),
              body: jsonEncode(data),
            )
            .timeout(requestTimeout),
      );

      final responseData = jsonDecode(response.body);
      return responseData;
    } on SocketException {
      throw Exception('No internet connection');
    } on TimeoutException {
      throw Exception('Request timed out');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  // 14. Delete Education
  Future<Map<String, dynamic>> deleteEducation(String educationId) async {
    try {
      final response = await _handleResponse(
        await client
            .delete(
              Uri.parse('$baseUrl/profiles/me/education/$educationId'),
              headers: await getHeaders(),
            )
            .timeout(requestTimeout),
      );

      final responseData = jsonDecode(response.body);
      return responseData;
    } on SocketException {
      throw Exception('No internet connection');
    } on TimeoutException {
      throw Exception('Request timed out');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  // 15. Add Certification
  Future<Map<String, dynamic>> addCertification(
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await _handleResponse(
        await client
            .post(
              Uri.parse('$baseUrl/profiles/me/certifications'),
              headers: await getHeaders(),
              body: jsonEncode(data),
            )
            .timeout(requestTimeout),
      );
      final responseData = jsonDecode(response.body);
      return responseData;
    } on SocketException {
      throw Exception('No internet connection');
    } on TimeoutException {
      throw Exception('Request timed out');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  // 16. Update Certification
  Future<Map<String, dynamic>> updateCertification(
    String certificationId,
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await _handleResponse(
        await client
            .put(
              Uri.parse('$baseUrl/profiles/me/certifications/$certificationId'),
              headers: await getHeaders(),
              body: jsonEncode(data),
            )
            .timeout(requestTimeout),
      );
      final responseData = jsonDecode(response.body);
      return responseData;
    } on SocketException {
      throw Exception('No internet connection');
    } on TimeoutException {
      throw Exception('Request timed out');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  // 17. Delete Certification
  Future<Map<String, dynamic>> deleteCertification(
    String certificationId,
  ) async {
    try {
      final response = await _handleResponse(
        await client
            .delete(
              Uri.parse('$baseUrl/profiles/me/certifications/$certificationId'),
              headers: await getHeaders(),
            )
            .timeout(requestTimeout),
      );
      final responseData = jsonDecode(response.body);
      return responseData;
    } on SocketException {
      throw Exception('No internet connection');
    } on TimeoutException {
      throw Exception('Request timed out');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  // 18. Get User Profile by ID (for other users)
  Future<Map<String, dynamic>> getUserProfileById(String userId) async {
    try {
      final response = await _handleResponse(
        await client
            .get(
              Uri.parse('$baseUrl/profiles/$userId'),
              headers: await getHeaders(),
            )
            .timeout(requestTimeout),
      );
      return jsonDecode(response.body);
    } on SocketException {
      throw Exception('No internet connection');
    } on TimeoutException {
      throw Exception('Request timed out');
    } catch (e) {
      throw Exception('Failed to fetch profile for user $userId: $e');
    }
  }

  // 19. Get Suggested Users
  Future<Map<String, dynamic>> getSuggestedUsers(String userId) async {
    try {
      final response = await _handleResponse(
        await client
            .get(
              Uri.parse('$baseUrl/users/suggestions?userId=$userId'),
              headers: await getHeaders(),
            )
            .timeout(requestTimeout),
      );
      return jsonDecode(response.body);
    } on SocketException {
      throw Exception('No internet connection');
    } on TimeoutException {
      throw Exception('Request timed out');
    } catch (e) {
      throw Exception('Failed to fetch suggested users: $e');
    }
  }

  // 20. Add Skill
  Future<Map<String, dynamic>> addSkill(String skill) async {
    try {
      final response = await _handleResponse(
        await client
            .post(
              Uri.parse('$baseUrl/profiles/me/skills'),
              headers: await getHeaders(),
              body: jsonEncode({'name': skill}),
            )
            .timeout(requestTimeout),
      );
      final responseData = jsonDecode(response.body);
      return responseData;
    } on SocketException {
      throw Exception('No internet connection');
    } on TimeoutException {
      throw Exception('Request timed out');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  // 21. Delete Skill
  Future<Map<String, dynamic>> deleteSkill(String skillId) async {
    try {
      final response = await _handleResponse(
        await client
            .delete(
              Uri.parse('$baseUrl/profiles/me/skills/$skillId'),
              headers: await getHeaders(),
            )
            .timeout(requestTimeout),
      );
      final responseData = jsonDecode(response.body);
      return responseData;
    } on SocketException {
      throw Exception('No internet connection');
    } on TimeoutException {
      throw Exception('Request timed out');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  // 22. Update Visibility
  Future<Map<String, dynamic>> updateVisibility(String visibility) async {
    try {
      final response = await _handleResponse(
        await client
            .put(
              Uri.parse('$baseUrl/profiles/me/visibility'),
              headers: await getHeaders(),
              body: jsonEncode({'visibility': visibility}),
            )
            .timeout(requestTimeout),
      );
      final responseData = jsonDecode(response.body);
      return responseData;
    } on SocketException {
      throw Exception('No internet connection');
    } on TimeoutException {
      throw Exception('Request timed out');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  // Clean up client resources
  void dispose() {
    client.close();
  }
}

// Provider for ProfilepageApi
final profilepageApiProvider = FutureProvider.autoDispose<ProfilepageApi>((
  ref,
) async {
  const secureStorage = FlutterSecureStorage();
  final token = await secureStorage.read(key: 'auth_token') ?? '';
  // Keep the provider alive to ensure the client isn't disposed prematurely
  ref.keepAlive();
  return ProfilepageApi(token);
});
