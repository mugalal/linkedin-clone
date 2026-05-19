import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'dart:typed_data';
import 'dart:developer' as dev;
import 'package:project/config/app_config.dart';

class ProfileRepository {
  final String _baseUrl = AppConfig.apiUrl;

  Future<Map<String, dynamic>> getUserProfile(String token) async {
    final url = Uri.parse('$_baseUrl/api/profiles/me');
    final response = await http.get(
      url,
      headers: {'Authorization': 'Bearer $token'},
    );
    dev.log(
      'Response status: ${response.statusCode}',
      name: 'ProfileRepository',
    );
    dev.log('Response body: ${response.body}', name: 'ProfileRepository');
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['profile'] ?? data; // Extract 'profile' object if present
    }
    throw Exception(
      'Failed to fetch user profile: ${response.statusCode}, ${response.body}',
    );
  }

  Future<Map<String, dynamic>> updateConnectionRequestSettings(
    bool allowConnectionRequests,
    String token,
  ) async {
    try {
      final url = Uri.parse(
        '$_baseUrl/api/profiles/me/allow-connection-requests',
      );
      final response = await http.put(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'allowConnectionRequests': allowConnectionRequests}),
      );

      dev.log(
        'Response status: ${response.statusCode}',
        name: 'ProfileRepository',
      );
      dev.log('Response body: ${response.body}', name: 'ProfileRepository');

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'Failed to update connection request settings: ${response.statusCode}, ${response.body}',
        );
      }
    } catch (e) {
      dev.log(
        'Error updating connection request settings: $e',
        name: 'ProfileRepository',
      );
      throw Exception('Failed to update connection request settings: $e');
    }
  }

  Future<Map<String, dynamic>> getUserProfileById(
    String userId,
    String token,
  ) async {
    final url = Uri.parse('$_baseUrl/api/profiles/$userId');
    final response = await http.get(
      url,
      headers: {'Authorization': 'Bearer $token'},
    );
    dev.log(
      'Response status: ${response.statusCode}',
      name: 'ProfileRepository',
    );
    dev.log('Response body: ${response.body}', name: 'ProfileRepository');
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['profile'] ?? data; // Extract 'profile' object if present
    }
    throw Exception(
      'Failed to fetch user profile by id: ${response.statusCode}, ${response.body}',
    );
  }

  Future<Map<String, dynamic>> updateProfile(
    Map<String, dynamic> data,
    String token,
  ) async {
    final url = Uri.parse('$_baseUrl/api/profiles/me');
    final response = await http.put(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(data),
    );

    dev.log(
      'Response status: ${response.statusCode}',
      name: 'ProfileRepository',
    );
    dev.log('Response body: ${response.body}', name: 'ProfileRepository');

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(
        'Failed to update profile: ${response.statusCode}, ${response.body}',
      );
    }
  }

  Future<Map<String, dynamic>> createDefaultProfile(
    String email, {
    String? firstName,
    String? lastName,
    String? userName,
  }) async {
    if (userName != null && userName.length < 3)
      throw Exception('Username must be at least 3 characters long');
    final url = Uri.parse('$_baseUrl/api/profiles/me');
    final effectiveUserName =
        userName ??
        '${firstName?.toLowerCase() ?? 'user'}.${lastName?.toLowerCase() ?? 'default'}.${DateTime.now().millisecondsSinceEpoch % 10000}';
    final response = await http.put(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'firstName': firstName ?? 'New',
        'lastName': lastName ?? 'User',
        'userName': effectiveUserName,
      }),
    );
    dev.log(
      'Response status: ${response.statusCode}',
      name: 'ProfileRepository',
    );
    dev.log('Response body: ${response.body}', name: 'ProfileRepository');
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['profile'] ?? data; // Extract 'profile' object if present
    }
    throw Exception(
      'Failed to create/update default profile: ${response.statusCode}, ${response.body}',
    );
  }

  Future<String> updateProfilePicture(
    Uint8List bytes,
    String fileName,
    String token,
  ) async {
    final url = Uri.parse('$_baseUrl/api/profiles/me/profile-picture');
    final request =
        http.MultipartRequest('POST', url)
          ..headers['Authorization'] = 'Bearer $token'
          ..files.add(
            http.MultipartFile.fromBytes(
              'file',
              bytes,
              filename: fileName,
              contentType: MediaType('image', 'jpeg'),
            ),
          );

    dev.log(
      'Uploading to $url with filename: $fileName, bytes length: ${bytes.length}',
      name: 'ProfileRepository',
    );
    dev.log('Headers: ${request.headers}', name: 'ProfileRepository');

    final response = await request.send();
    final responseBody = await response.stream.bytesToString();

    dev.log(
      'Response status: ${response.statusCode}',
      name: 'ProfileRepository',
    );
    dev.log('Response body: $responseBody', name: 'ProfileRepository');

    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(responseBody);
      return jsonResponse['profilePictureUrl'] as String;
    } else {
      throw Exception(
        'Failed to upload profile picture: ${response.statusCode}, $responseBody',
      );
    }
  }

  Future<void> deleteProfilePicture(String token) async {
    final url = Uri.parse('$_baseUrl/api/profiles/me/profile-picture');
    final response = await http.delete(
      url,
      headers: {'Authorization': 'Bearer $token'},
    );

    dev.log(
      'Response status: ${response.statusCode}',
      name: 'ProfileRepository',
    );
    dev.log('Response body: ${response.body}', name: 'ProfileRepository');

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to delete profile picture: ${response.statusCode}, ${response.body}',
      );
    }
  }

  Future<String> updateCoverPhoto(
    Uint8List bytes,
    String fileName,
    String token,
  ) async {
    final url = Uri.parse('$_baseUrl/api/profiles/me/cover-photo');
    final request =
        http.MultipartRequest('POST', url)
          ..headers['Authorization'] = 'Bearer $token'
          ..files.add(
            http.MultipartFile.fromBytes(
              'file',
              bytes,
              filename: fileName,
              contentType: MediaType('image', 'jpeg'),
            ),
          );

    dev.log(
      'Uploading to $url with filename: $fileName, bytes length: ${bytes.length}',
      name: 'ProfileRepository',
    );
    dev.log('Headers: ${request.headers}', name: 'ProfileRepository');

    final response = await request.send();
    final responseBody = await response.stream.bytesToString();

    dev.log(
      'Response status: ${response.statusCode}',
      name: 'ProfileRepository',
    );
    dev.log('Response body: $responseBody', name: 'ProfileRepository');

    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(responseBody);
      return jsonResponse['coverPhotoUrl'] as String;
    } else {
      throw Exception(
        'Failed to upload cover photo: ${response.statusCode}, $responseBody',
      );
    }
  }

  Future<void> deleteCoverPhoto(String token) async {
    final url = Uri.parse('$_baseUrl/api/profiles/me/cover-photo');
    final response = await http.delete(
      url,
      headers: {'Authorization': 'Bearer $token'},
    );

    dev.log(
      'Response status: ${response.statusCode}',
      name: 'ProfileRepository',
    );
    dev.log('Response body: ${response.body}', name: 'ProfileRepository');

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to delete cover photo: ${response.statusCode}, ${response.body}',
      );
    }
  }

  // In ProfileRepository
  Future<Map<String, dynamic>> updateResume(
    Uint8List bytes,
    String fileName,
    String token,
  ) async {
    final url = Uri.parse('$_baseUrl/api/profiles/me/resume');
    final request =
        http.MultipartRequest('POST', url)
          ..headers['Authorization'] = 'Bearer $token'
          ..files.add(
            http.MultipartFile.fromBytes(
              'file',
              bytes,
              filename: fileName,
              contentType: MediaType('application', 'pdf'),
            ),
          );

    final response = await request.send();
    final responseBody = await response.stream.bytesToString();

    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(responseBody);
      return {
        'resumeUrl': jsonResponse['resumeUrl'] as String,
        'message': jsonResponse['message'] as String,
      };
    } else {
      throw Exception(
        'Failed to upload resume: ${response.statusCode}, $responseBody',
      );
    }
  }

  Future<void> deleteResume(String token) async {
    final url = Uri.parse('$_baseUrl/api/profiles/me/resume');
    final response = await http.delete(
      url,
      headers: {'Authorization': 'Bearer $token'},
    );

    dev.log(
      'Response status: ${response.statusCode}',
      name: 'ProfileRepository',
    );
    dev.log('Response body: ${response.body}', name: 'ProfileRepository');

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to delete resume: ${response.statusCode}, ${response.body}',
      );
    }
  }

  Future<Map<String, dynamic>> addExperience(
    String token,
    Map<String, dynamic> data,
  ) async {
    try {
      final url = Uri.parse('$_baseUrl/api/profiles/me/experience');
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(data),
      );

      dev.log(
        'Response status: ${response.statusCode}',
        name: 'ProfileRepository',
      );
      dev.log('Response body: ${response.body}', name: 'ProfileRepository');

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception(
          'Failed to add experience: ${response.statusCode}, ${response.body}',
        );
      }

      return jsonDecode(response.body);
    } catch (e) {
      dev.log('Error adding experience: $e', name: 'ProfileRepository');
      throw Exception('Failed to add experience: $e');
    }
  }

  Future<Map<String, dynamic>> updateExperience(
    String experienceId,
    Map<String, dynamic> data,
    String token,
  ) async {
    try {
      final url = Uri.parse(
        '$_baseUrl/api/profiles/me/experience/$experienceId',
      );
      final response = await http.put(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(data),
      );

      dev.log(
        'Response status: ${response.statusCode}',
        name: 'ProfileRepository',
      );
      dev.log('Response body: ${response.body}', name: 'ProfileRepository');

      if (response.statusCode != 200) {
        throw Exception(
          'Failed to update experience: ${response.statusCode}, ${response.body}',
        );
      }

      return jsonDecode(response.body);
    } catch (e) {
      dev.log('Error updating experience: $e', name: 'ProfileRepository');
      throw Exception('Failed to update experience: $e');
    }
  }

  Future<void> deleteExperience(String experienceId, String token) async {
    try {
      final url = Uri.parse(
        '$_baseUrl/api/profiles/me/experience/$experienceId',
      );
      final response = await http.delete(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      dev.log(
        'Response status: ${response.statusCode}',
        name: 'ProfileRepository',
      );
      dev.log('Response body: ${response.body}', name: 'ProfileRepository');

      if (response.statusCode != 200) {
        throw Exception(
          'Failed to delete experience: ${response.statusCode}, ${response.body}',
        );
      }
    } catch (e) {
      dev.log('Error deleting experience: $e', name: 'ProfileRepository');
      throw Exception('Failed to delete experience: $e');
    }
  }

  Future<Map<String, dynamic>> addEducation(
    String token,
    Map<String, dynamic> data,
  ) async {
    try {
      final url = Uri.parse(
        '$_baseUrl/api/profiles/me/education',
      ); // Fixed endpoint (singular)
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(data),
      );

      dev.log(
        'Response status: ${response.statusCode}',
        name: 'ProfileRepository',
      );
      dev.log('Response body: ${response.body}', name: 'ProfileRepository');

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception(
          'Failed to add education: ${response.statusCode}, ${response.body}',
        );
      }

      return jsonDecode(response.body);
    } catch (e) {
      dev.log('Error adding education: $e', name: 'ProfileRepository');
      throw Exception('Failed to add education: $e');
    }
  }

  Future<Map<String, dynamic>> updateEducation(
    String id,
    Map<String, dynamic> data,
    String token,
  ) async {
    try {
      final url = Uri.parse(
        '$_baseUrl/api/profiles/me/education/$id',
      ); // Fixed endpoint (singular)
      final response = await http.put(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(data),
      );

      dev.log(
        'Response status: ${response.statusCode}',
        name: 'ProfileRepository',
      );
      dev.log('Response body: ${response.body}', name: 'ProfileRepository');

      if (response.statusCode != 200) {
        throw Exception(
          'Failed to update education: ${response.statusCode}, ${response.body}',
        );
      }

      return jsonDecode(response.body);
    } catch (e) {
      dev.log('Error updating education: $e', name: 'ProfileRepository');
      throw Exception('Failed to update education: $e');
    }
  }

  Future<Map<String, dynamic>> deleteEducation(String id, String token) async {
    try {
      final url = Uri.parse(
        '$_baseUrl/api/profiles/me/education/$id',
      ); // Fixed endpoint (singular)
      final response = await http.delete(
        url,
        headers: {'Authorization': 'Bearer $token'},
      );

      dev.log(
        'Response status: ${response.statusCode}',
        name: 'ProfileRepository',
      );
      dev.log('Response body: ${response.body}', name: 'ProfileRepository');

      if (response.statusCode != 200) {
        throw Exception(
          'Failed to delete education: ${response.statusCode}, ${response.body}',
        );
      }

      return jsonDecode(response.body);
    } catch (e) {
      dev.log('Error deleting education: $e', name: 'ProfileRepository');
      throw Exception('Failed to delete education: $e');
    }
  }

  Future<Map<String, dynamic>> addCertification(
    Map<String, dynamic> data,
    String token,
  ) async {
    final url = Uri.parse('$_baseUrl/api/profiles/me/certifications');

    try {
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(data), // No need to wrap in 'certification' object
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['message'] ?? 'Failed to add certification');
      }
    } catch (e) {
      dev.log('Error adding certification: $e', name: 'ProfileRepository');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> updateCertification(
    String id,
    Map<String, dynamic> data,
    String token,
  ) async {
    final url = Uri.parse('$_baseUrl/api/profiles/me/certifications/$id');
    final response = await http.put(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(data),
    );

    dev.log(
      'Response status: ${response.statusCode}',
      name: 'ProfileRepository',
    );
    dev.log('Response body: ${response.body}', name: 'ProfileRepository');

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(
        'Failed to update certification: ${response.statusCode}, ${response.body}',
      );
    }
  }

  Future<Map<String, dynamic>> deleteCertification(
    String id,
    String token,
  ) async {
    final url = Uri.parse('$_baseUrl/api/profiles/me/certifications/$id');
    final response = await http.delete(
      url,
      headers: {'Authorization': 'Bearer $token'},
    );

    dev.log(
      'Response status: ${response.statusCode}',
      name: 'ProfileRepository',
    );
    dev.log('Response body: ${response.body}', name: 'ProfileRepository');

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(
        'Failed to delete certification: ${response.statusCode}, ${response.body}',
      );
    }
  }

  Future<Map<String, dynamic>> addSkill(String skill, String token) async {
    final url = Uri.parse('$_baseUrl/api/profiles/me/skills');
    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'skill': skill}),
    );

    dev.log(
      'Response status: ${response.statusCode}',
      name: 'ProfileRepository',
    );
    dev.log('Response body: ${response.body}', name: 'ProfileRepository');

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(
        'Failed to add skill: ${response.statusCode}, ${response.body}',
      );
    }
  }

  Future<Map<String, dynamic>> deleteSkill(String skillId, String token) async {
    final url = Uri.parse('$_baseUrl/api/profiles/me/skills/$skillId');
    final response = await http.delete(
      url,
      headers: {'Authorization': 'Bearer $token'},
    );

    dev.log(
      'Response status: ${response.statusCode}',
      name: 'ProfileRepository',
    );
    dev.log('Response body: ${response.body}', name: 'ProfileRepository');

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(
        'Failed to delete skill: ${response.statusCode}, ${response.body}',
      );
    }
  }

  Future<Map<String, dynamic>> updateVisibility(
    String visibility,
    String token,
  ) async {
    final url = Uri.parse('$_baseUrl/api/profiles/me/visibility');
    final response = await http.put(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'visibility': visibility}),
    );

    dev.log(
      'Response status: ${response.statusCode}',
      name: 'ProfileRepository',
    );
    dev.log('Response body: ${response.body}', name: 'ProfileRepository');

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(
        'Failed to update visibility: ${response.statusCode}, ${response.body}',
      );
    }
  }
}
