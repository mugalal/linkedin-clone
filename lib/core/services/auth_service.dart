import 'dart:convert';
import 'dart:developer' as dev show log;
import 'dart:typed_data';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:project/features/profilepage/models/certification_model.dart';
import 'package:project/features/profilepage/models/education_model.dart';
import 'package:project/features/profilepage/models/experience_model.dart';
import 'package:project/features/profilepage/profilepage_repo.dart'
    as profilerepo;
import 'package:http/http.dart' as http;
import 'package:project/config/app_config.dart';

class UserSessionService {
  final _storage = const FlutterSecureStorage();
  final profilerepo.ProfileRepository _profileRepo =
      profilerepo.ProfileRepository();
  final String _baseUrl = AppConfig.apiUrl;

  Future<void> saveSession(Map<String, dynamic> session) async {
    await _storage.write(key: 'userId', value: session['userId'] as String?);
    await _storage.write(key: 'token', value: session['token'] as String?);
    await _storage.write(key: 'userEmail', value: session['email'] as String?);
    if (session['user_data'] != null) {
      await _storage.write(
        key: 'user_data',
        value: json.encode(session['user_data']),
      );
    }
  }

  Future<Map<String, dynamic>?> getSession() async {
    final userId = await _storage.read(key: 'userId');
    final token = await _storage.read(key: 'token');
    final email = await _storage.read(key: 'userEmail');
    final userData = await _storage.read(key: 'user_data');

    if (token != null) {
      return {
        'userId': userId,
        'token': token,
        'email': email,
        'user_data': userData != null ? json.decode(userData) : null,
      };
    }
    return null;
  }

  Future<void> createDefaultProfile() async {
    try {
      final userEmail = await email;
      final authToken = await token;
      if (authToken == null)
        throw Exception('No authentication token available');
      if (userEmail == null) throw Exception('User email not found');

      dev.log(
        'Creating default profile for email: $userEmail',
        name: 'UserSessionService',
      );

      final response = await http.post(
        Uri.parse('$_baseUrl/api/profiles/me'),
        headers: {
          'Authorization': 'Bearer $authToken',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'email': userEmail,
          'firstName': 'New',
          'lastName': 'User',
          'bio': 'Update your profile',
          'visibility': 'public',
        }),
      );

      if (response.statusCode != 201) {
        throw Exception('Failed to create default profile: ${response.body}');
      }
    } catch (e) {
      dev.log('Error creating default profile: $e', name: 'UserSessionService');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> updateProfilePicture(
    Uint8List bytes,
    String fileName,
  ) async {
    try {
      dev.log('Uploading profile picture: $fileName', name: 'ProfilepageApi');
      final authToken = await token;
      if (authToken == null)
        throw Exception('No authentication token available');
      final url = await _profileRepo.updateProfilePicture(
        bytes,
        fileName,
        authToken,
      );
      return {'profilePictureUrl': url};
    } catch (e) {
      dev.log('Error uploading profile picture: $e', name: 'ProfilepageApi');
      throw Exception('Failed to upload profile picture: $e');
    }
  }

  Future<Map<String, dynamic>> deleteProfilePicture() async {
    try {
      dev.log('Deleting profile picture', name: 'ProfilepageApi');
      final authToken = await token;
      if (authToken == null)
        throw Exception('No authentication token available');
      await _profileRepo.deleteProfilePicture(authToken);
      return {
        'message': 'Profile picture deleted successfully',
        'profilePictureUrl': null,
      };
    } catch (e) {
      dev.log('Error deleting profile picture: $e', name: 'ProfilepageApi');
      throw Exception('Failed to delete profile picture: $e');
    }
  }

  List<String>? _parseSkills(dynamic skills) {
    if (skills == null) return null;
    if (skills is String) {
      return skills
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
    }
    if (skills is List) {
      return skills
          .map(
            (s) =>
                s is Map ? s['name']?.toString() ?? s.toString() : s.toString(),
          )
          .toList();
    }
    return null;
  }

  Map<String, dynamic> _formatEducationResponse(Map<String, dynamic> response) {
    final education = response['education'] as Map<String, dynamic>?;
    if (education == null) {
      throw Exception('Invalid response format: missing education field');
    }
    return education;
  }

  Map<String, dynamic> _formatExperienceResponse(
    Map<String, dynamic> response,
  ) {
    final experience = response['experience'] as Map<String, dynamic>?;
    if (experience == null) {
      throw Exception('Invalid response format: missing experience field');
    }
    return experience;
  }

  Exception _handleError(String operation, String type, dynamic error) {
    String message;
    switch (operation) {
      case 'add':
        message = 'Failed to add $type';
        break;
      case 'update':
        message = 'Failed to update $type';
        break;
      case 'delete':
        message = 'Failed to delete $type';
        break;
      default:
        message = 'An error occurred';
    }
    return Exception('$message: $error');
  }

  void _validateEducationData(Map<String, dynamic> data) {
    if (data['school'] == null || (data['school'] as String).trim().isEmpty) {
      throw Exception('School name is required');
    }
    if (data['degree'] == null || (data['degree'] as String).trim().isEmpty) {
      throw Exception('Degree is required');
    }
    if (data['startDate'] == null ||
        (data['startDate'] as String).trim().isEmpty) {
      throw Exception('Start date is required');
    }
  }

  void _validateExperienceData(Map<String, dynamic> data) {
    if (data['companyName'] == null ||
        (data['companyName'] as String).trim().isEmpty) {
      throw Exception('Company name is required');
    }
    if (data['position'] == null ||
        (data['position'] as String).trim().isEmpty) {
      throw Exception('Position is required');
    }
    if (data['startDate'] == null ||
        (data['startDate'] as String).trim().isEmpty) {
      throw Exception('Start date is required');
    }
    if (data['currentJob'] == null) {
      throw Exception('Current job status is required');
    }
  }

  Future<Map<String, dynamic>> addEducation(Map<String, dynamic> data) async {
    try {
      dev.log(
        'Adding education with data: ${data.toString()}',
        name: 'ApiService-Education',
      );

      _validateEducationData(data);
      final token = await this.token;
      if (token == null) throw Exception('No authentication token available');

      final education = EducationModel(
        school: data['school'] as String,
        degree: data['degree'] as String,
        startDate: data['startDate'] as String,
        endDate: data['endDate'] as String?,
        skills: _parseSkills(data['skills']),
        grade: data['grade']?.toString(),
        description: data['description']?.toString(),
      );

      final response = await _profileRepo.addEducation(
        token,
        education.toJson(),
      );

      return {
        'success': true,
        'education': _formatEducationResponse(response),
        'message': 'Education added successfully',
      };
    } catch (e) {
      dev.log(
        'Error adding education: ${e.toString()}',
        name: 'ApiService-Education',
        error: e,
      );
      if (e.toString().contains('404')) {
        await createDefaultProfile();
        final token = await this.token;
        if (token == null) throw Exception('No authentication token available');
        final education = EducationModel(
          school: data['school'] as String,
          degree: data['degree'] as String,
          startDate: data['startDate'] as String,
          endDate: data['endDate'] as String?,
          skills: _parseSkills(data['skills']),
          grade: data['grade']?.toString(),
          description: data['description']?.toString(),
        );
        final response = await _profileRepo.addEducation(
          token,
          education.toJson(),
        );
        return {
          'success': true,
          'education': _formatEducationResponse(response),
          'message': 'Education added successfully',
        };
      }
      throw _handleError('add', 'education', e);
    }
  }

  Future<Map<String, dynamic>> updateEducation(
    String educationId,
    Map<String, dynamic> data,
  ) async {
    try {
      dev.log('Updating education: $educationId', name: 'ApiService-Education');

      _validateEducationData(data);
      final token = await this.token;
      if (token == null) throw Exception('No authentication token available');

      final education = EducationModel(
        id: educationId,
        school: data['school'] as String,
        degree: data['degree'] as String,
        startDate: data['startDate'] as String,
        endDate: data['endDate'] as String?,
        skills: _parseSkills(data['skills']),
        grade: data['grade']?.toString(),
        description: data['description']?.toString(),
      );

      final response = await _profileRepo.updateEducation(
        educationId,
        education.toJson(),
        token,
      );

      return {
        'success': true,
        'education': _formatEducationResponse(response),
        'message': 'Education updated successfully',
      };
    } catch (e) {
      dev.log(
        'Error updating education: ${e.toString()}',
        name: 'ApiService-Education',
        error: e,
      );
      throw _handleError('update', 'education', e);
    }
  }

  Future<Map<String, dynamic>> deleteEducation(String id) async {
    try {
      dev.log('Deleting education $id', name: 'ApiService-Education');
      final token = await this.token;
      if (token == null) throw Exception('No authentication token available');

      await _profileRepo.deleteEducation(id, token);

      return {
        'success': true,
        'id': id,
        'message': 'Education deleted successfully',
      };
    } catch (e) {
      dev.log(
        'Error deleting education: ${e.toString()}',
        name: 'ApiService-Education',
        error: e,
      );
      throw _handleError('delete', 'education', e);
    }
  }

  Future<Map<String, dynamic>> addExperience(Map<String, dynamic> data) async {
    try {
      dev.log(
        'Adding experience with data: ${data.toString()}',
        name: 'ApiService-Experience',
      );

      _validateExperienceData(data);
      final token = await this.token;
      if (token == null) throw Exception('No authentication token available');

      final experience = ExperienceModel(
        companyName: data['companyName'] as String,
        position: data['position'] as String,
        startDate: data['startDate'] as String,
        endDate: data['endDate'] as String?,
        currentJob: data['currentJob'] as bool,
        description: data['description']?.toString(),
        location: data['location']?.toString(),
        skills: _parseSkills(data['skills']),
      );

      final response = await _profileRepo.addExperience(
        token,
        experience.toJson(),
      );

      return {
        'success': true,
        'experience': _formatExperienceResponse(response),
        'message': 'Experience added successfully',
      };
    } catch (e) {
      dev.log(
        'Error adding experience: ${e.toString()}',
        name: 'ApiService-Experience',
        error: e,
      );
      if (e.toString().contains('404')) {
        await createDefaultProfile();
        final token = await this.token;
        if (token == null) throw Exception('No authentication token available');
        final experience = ExperienceModel(
          companyName: data['companyName'] as String,
          position: data['position'] as String,
          startDate: data['startDate'] as String,
          endDate: data['endDate'] as String?,
          currentJob: data['currentJob'] as bool,
          description: data['description']?.toString(),
          location: data['location']?.toString(),
          skills: _parseSkills(data['skills']),
        );
        final response = await _profileRepo.addExperience(
          token,
          experience.toJson(),
        );
        return {
          'success': true,
          'experience': _formatExperienceResponse(response),
          'message': 'Experience added successfully',
        };
      }
      throw _handleError('add', 'experience', e);
    }
  }

  Future<Map<String, dynamic>> updateExperience(
    String experienceId,
    Map<String, dynamic> data,
  ) async {
    try {
      dev.log(
        'Updating experience: $experienceId',
        name: 'ApiService-Experience',
      );

      _validateExperienceData(data);
      final token = await this.token;
      if (token == null) throw Exception('No authentication token available');

      final experience = ExperienceModel(
        id: experienceId,
        companyName: data['companyName'] as String,
        position: data['position'] as String,
        startDate: data['startDate'] as String,
        endDate: data['endDate'] as String?,
        currentJob: data['currentJob'] as bool,
        description: data['description']?.toString(),
        location: data['location']?.toString(),
        skills: _parseSkills(data['skills']),
      );

      final response = await _profileRepo.updateExperience(
        experienceId,
        experience.toJson(),
        token,
      );

      return {
        'success': true,
        'experience': _formatExperienceResponse(response),
        'message': 'Experience updated successfully',
      };
    } catch (e) {
      dev.log(
        'Error updating experience: ${e.toString()}',
        name: 'ApiService-Experience',
        error: e,
      );
      throw _handleError('update', 'experience', e);
    }
  }

  Future<Map<String, dynamic>> deleteExperience(String id) async {
    try {
      dev.log('Deleting experience $id', name: 'ApiService-Experience');
      final token = await this.token;
      if (token == null) throw Exception('No authentication token available');

      await _profileRepo.deleteExperience(id, token);

      return {
        'success': true,
        'id': id,
        'message': 'Experience deleted successfully',
      };
    } catch (e) {
      dev.log(
        'Error deleting experience: ${e.toString()}',
        name: 'ApiService-Experience',
        error: e,
      );
      throw _handleError('delete', 'experience', e);
    }
  }

  Future<CertificationModel> addCertification(
    CertificationModel certification,
  ) async {
    try {
      final authToken = await token;
      if (authToken == null) throw Exception('Authentication required');

      if (certification.issuedBy.isEmpty) {
        throw Exception('Issuing organization is required');
      }

      final response = await _profileRepo.addCertification(
        certification.toJson(),
        authToken,
      );

      if (response['newCertification'] == null) {
        throw Exception('Server did not return the created certification');
      }

      return CertificationModel.fromJson(response['newCertification']);
    } catch (e) {
      dev.log('Error adding certification: $e', name: 'UserSessionService');
      throw Exception(
        'Failed to add certification: ${e.toString().replaceAll('Exception: ', '')}',
      );
    }
  }

  void _validateCertificationData(Map<String, dynamic> data) {
    if (data['name'] == null || data['name'].toString().isEmpty) {
      throw Exception('Certification name is required');
    }
    if (data['issuingOrganization'] == null ||
        data['issuingOrganization'].toString().isEmpty) {
      throw Exception('Issuing organization is required');
    }
    if (data['issueDate'] == null) {
      throw Exception('Issue date is required');
    }
  }

  Future<CertificationModel> updateCertification(
    String certificationId,
    CertificationModel certification,
  ) async {
    try {
      dev.log(
        'Updating certification: $certificationId',
        name: 'UserSessionService',
      );
      final authToken = await token;
      if (authToken == null)
        throw Exception('No authentication token available');
      final response = await _profileRepo.updateCertification(
        certificationId,
        certification.toJson(),
        authToken,
      );
      final updatedCertification = CertificationModel.fromJson(
        response['certification'],
      );
      dev.log(
        'Certification updated successfully: $certificationId',
        name: 'UserSessionService',
      );
      return updatedCertification;
    } catch (e) {
      dev.log(
        'Error updating certification: $e',
        name: 'UserSessionService',
        error: e,
      );
      throw Exception('Failed to update certification: $e');
    }
  }

  Future<void> deleteCertification(String certificationId) async {
    try {
      dev.log(
        'Deleting certification: $certificationId',
        name: 'UserSessionService',
      );
      final authToken = await token;
      if (authToken == null)
        throw Exception('No authentication token available');
      final response = await _profileRepo.deleteCertification(
        certificationId,
        authToken,
      );
      dev.log(
        'Certification deleted successfully: ${response['message']}',
        name: 'UserSessionService',
      );
    } catch (e) {
      dev.log(
        'Error deleting certification: $e',
        name: 'UserSessionService',
        error: e,
      );
      throw Exception('Failed to delete certification: $e');
    }
  }

  Future<String> uploadResume(Uint8List fileBytes, String fileName) async {
    try {
      dev.log(
        'Uploading resume in UserSessionService: $fileName',
        name: 'UserSessionService',
      );
      final authToken = await token;
      if (authToken == null)
        throw Exception('No authentication token available');

      // Get the full response
      final response = await _profileRepo.updateResume(
        fileBytes,
        fileName,
        authToken,
      );

      // Extract the URL from the response
      final resumeUrl = response['resumeUrl'] as String;
      if (resumeUrl == null) {
        throw Exception('Resume URL not returned from server');
      }

      dev.log(
        'Resume uploaded successfully: $resumeUrl',
        name: 'UserSessionService',
      );
      return resumeUrl;
    } catch (e) {
      dev.log(
        'Error uploading resume: $e',
        name: 'UserSessionService',
        error: e,
      );
      throw Exception('Failed to upload resume: ${e.toString()}');
    }
  }

  Future<void> deleteResume(String token) async {
    try {
      dev.log(
        'Deleting resume in UserSessionService',
        name: 'UserSessionService',
      );
      final response = await _profileRepo.deleteResume(token);
      print('Resume deleted successfully'); // ✅ Works
    } catch (e) {
      dev.log(
        'Error deleting resume: $e',
        name: 'UserSessionService',
        error: e,
      );
      throw Exception('Failed to delete resume: $e');
    }
  }

  Future<String?> getResumeUrl(String token) async {
    try {
      dev.log(
        'Fetching resume URL in UserSessionService',
        name: 'UserSessionService',
      );
      final profileData = await _profileRepo.getUserProfile(token);
      final profile = profileData['profile'] as Map<String, dynamic>?;
      final resumeUrl = profile?['resumeUrl'] as String?;
      if (resumeUrl == null) {
        dev.log('No resume URL found in profile', name: 'UserSessionService');
      } else {
        dev.log('Resume URL fetched: $resumeUrl', name: 'UserSessionService');
      }
      return resumeUrl;
    } catch (e) {
      dev.log(
        'Error fetching resume URL: $e',
        name: 'UserSessionService',
        error: e,
      );
      throw Exception('Failed to fetch resume URL: $e');
    }
  }

  Future<Uint8List?> downloadResume() async {
    try {
      dev.log(
        'Downloading resume in UserSessionService',
        name: 'UserSessionService',
      );
      final token = await this.token;
      if (token == null) throw Exception('No authentication token available');

      final resumeUrl = await getResumeUrl(token);
      if (resumeUrl == null) {
        dev.log('No resume available to download', name: 'UserSessionService');
        return null;
      }

      final response = await http.get(
        Uri.parse(resumeUrl),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to download resume: ${response.statusCode}');
      }

      dev.log('Resume downloaded successfully', name: 'UserSessionService');
      return response.bodyBytes;
    } catch (e) {
      dev.log(
        'Error downloading resume: $e',
        name: 'UserSessionService',
        error: e,
      );
      throw Exception('Failed to download resume: $e');
    }
  }

  // Connection Management Methods
  Future<Map<String, dynamic>> sendConnectionRequest(String receiverId) async {
    try {
      final token = await this.token;
      if (token == null) throw Exception('No authentication token available');

      final response = await http.post(
        Uri.parse('$_baseUrl/connections/users/$receiverId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        return {
          'success': true,
          'message': data['message'],
          'connectionRequest': data['connectionRequest'],
        };
      } else {
        throw Exception('Failed to send connection request: ${response.body}');
      }
    } catch (e) {
      dev.log(
        'Error sending connection request: $e',
        name: 'UserSessionService',
      );
      throw Exception('Failed to send connection request: $e');
    }
  }

  Future<Map<String, dynamic>> acceptConnectionRequest(String requestId) async {
    try {
      final token = await this.token;
      if (token == null) throw Exception('No authentication token available');

      final response = await http.post(
        Uri.parse('$_baseUrl/connections/$requestId/accept'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {
          'success': true,
          'message': data['message'],
          'connectionRequest': data['connectionRequest'],
        };
      } else {
        throw Exception(
          'Failed to accept connection request: ${response.body}',
        );
      }
    } catch (e) {
      dev.log(
        'Error accepting connection request: $e',
        name: 'UserSessionService',
      );
      throw Exception('Failed to accept connection request: $e');
    }
  }

  Future<Map<String, dynamic>> declineConnectionRequest(
    String requestId,
  ) async {
    try {
      final token = await this.token;
      if (token == null) throw Exception('No authentication token available');

      final response = await http.post(
        Uri.parse('$_baseUrl/connections/$requestId/decline'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {
          'success': true,
          'message': data['message'],
          'connectionRequest': data['connectionRequest'],
        };
      } else {
        throw Exception(
          'Failed to decline connection request: ${response.body}',
        );
      }
    } catch (e) {
      dev.log(
        'Error declining connection request: $e',
        name: 'UserSessionService',
      );
      throw Exception('Failed to decline connection request: $e');
    }
  }

  Future<Map<String, dynamic>> removeConnection(String connectionId) async {
    try {
      final token = await this.token;
      if (token == null) throw Exception('No authentication token available');

      final response = await http.delete(
        Uri.parse('$_baseUrl/connections/$connectionId'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {'success': true, 'message': data['message']};
      } else {
        throw Exception('Failed to remove connection: ${response.body}');
      }
    } catch (e) {
      dev.log('Error removing connection: $e', name: 'UserSessionService');
      throw Exception('Failed to remove connection: $e');
    }
  }

  Future<List<dynamic>> getConnections() async {
    try {
      final token = await this.token;
      if (token == null) throw Exception('No authentication token available');

      final response = await http.get(
        Uri.parse('$_baseUrl/connections/'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['connections'] as List<dynamic>;
      } else {
        throw Exception('Failed to get connections: ${response.body}');
      }
    } catch (e) {
      dev.log('Error getting connections: $e', name: 'UserSessionService');
      throw Exception('Failed to get connections: $e');
    }
  }

  Future<List<dynamic>> getPendingConnectionRequests() async {
    try {
      final token = await this.token;
      if (token == null) throw Exception('No authentication token available');

      final response = await http.get(
        Uri.parse('$_baseUrl/connections/pending'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['pendingRequests'] as List<dynamic>;
      } else {
        throw Exception('Failed to get pending requests: ${response.body}');
      }
    } catch (e) {
      dev.log('Error getting pending requests: $e', name: 'UserSessionService');
      throw Exception('Failed to get pending requests: $e');
    }
  }

  Future<List<dynamic>> getSentConnectionRequests() async {
    try {
      final token = await this.token;
      if (token == null) throw Exception('No authentication token available');

      final response = await http.get(
        Uri.parse('$_baseUrl/connections/sent'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['sentRequests'] as List<dynamic>;
      } else {
        throw Exception('Failed to get sent requests: ${response.body}');
      }
    } catch (e) {
      dev.log('Error getting sent requests: $e', name: 'UserSessionService');
      throw Exception('Failed to get sent requests: $e');
    }
  }

  Future<List<dynamic>> getBlockedUsers() async {
    try {
      final token = await this.token;
      if (token == null) throw Exception('No authentication token available');

      final response = await http.get(
        Uri.parse('$_baseUrl/users/me/blocked'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        // Ensure we return an empty list if 'blockedUsers' is null or not present
        return (data['blockedUsers'] as List<dynamic>?) ?? [];
      } else {
        throw Exception('Failed to get blocked users: ${response.body}');
      }
    } catch (e) {
      dev.log('Error getting blocked users: $e', name: 'UserSessionService');
      throw Exception('Failed to get blocked users: $e');
    }
  }

  Future<Map<String, dynamic>> blockUser(String userId) async {
    try {
      final token = await this.token;
      if (token == null) throw Exception('No authentication token available');

      final response = await http.post(
        Uri.parse('$_baseUrl/users/$userId/block'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {'success': true, 'message': data['message']};
      } else {
        throw Exception('Failed to block user: ${response.body}');
      }
    } catch (e) {
      dev.log('Error blocking user: $e', name: 'UserSessionService');
      throw Exception('Failed to block user: $e');
    }
  }

  Future<void> _refreshTokenIfNeeded() async {
    final token = await this.token;
    if (token == null) throw Exception('No authentication token available');

    final response = await http.post(
      Uri.parse('$_baseUrl/auth/refresh'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      await _storage.write(key: 'token', value: data['token']);
    } else {
      throw Exception('Failed to refresh token: ${response.body}');
    }
  }

  Future<List<Map<String, dynamic>>> searchUsers(
    String query, [
    String? userId,
  ]) async {
    try {
      await _refreshTokenIfNeeded();
      if (token == null) {
        throw Exception(
          'Authentication failed: No token available. Please log in again.',
        );
      }

      dev.log(
        'Searching users with query: $query, token: $token',
        name: 'ApiService',
      );

      final uri = Uri.parse(
        '$_baseUrl/api/users/me/search',
      ).replace(queryParameters: {'q': query});

      final headers = {'Authorization': 'Bearer $token'};
      dev.log(
        'Sending request to $uri with headers: $headers',
        name: 'ApiService',
      );

      final response = await http.get(uri, headers: headers);

      dev.log(
        'Response status: ${response.statusCode}, body: ${response.body}',
        name: 'ApiService',
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['users'] == null) {
          dev.log('API returned null users array: $data', name: 'ApiService');
          return [];
        }
        final List<dynamic> users = data['users'];
        return users.cast<Map<String, dynamic>>();
      } else if (response.statusCode == 401 || response.statusCode == 403) {
        throw Exception('Authentication failed: Please log in again.');
      } else {
        dev.log(
          'Search users failed: ${response.statusCode}, ${response.body}',
          name: 'ApiService',
        );
        throw Exception('Failed to search users: ${response.statusCode}');
      }
    } catch (e) {
      dev.log('Exception in searchUsers: $e', name: 'ApiService');
      if (e.toString().contains('Authentication failed')) {
        rethrow;
      }
      throw Exception('Error searching users: $e');
    }
  }

  Future<Map<String, dynamic>> unblockUser(String userId) async {
    try {
      final token = await this.token;
      if (token == null) throw Exception('No authentication token available');

      final response = await http.post(
        Uri.parse('$_baseUrl/users/$userId/unblock'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {'success': true, 'message': data['message']};
      } else {
        throw Exception('Failed to unblock user: ${response.body}');
      }
    } catch (e) {
      dev.log('Error unblocking user: $e', name: 'UserSessionService');
      throw Exception('Failed to unblock user: $e');
    }
  }

  // New method to control who can send connection requests
  Future<Map<String, dynamic>> updateConnectionRequestSettings(
    bool allowConnectionRequests,
  ) async {
    try {
      final token = await this.token;
      if (token == null) throw Exception('No authentication token available');

      dev.log(
        'Updating connection request settings: allowConnectionRequests=$allowConnectionRequests',
        name: 'UserSessionService',
      );

      final response = await http.put(
        Uri.parse('$_baseUrl/profiles/me/allow-connection-requests'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'allowConnectionRequests': allowConnectionRequests}),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {
          'success': true,
          'allowConnectionRequests': allowConnectionRequests,
          'message':
              data['message'] ??
              'Connection request settings updated successfully',
        };
      } else {
        throw Exception(
          'Failed to update connection request settings: ${response.body}',
        );
      }
    } catch (e) {
      dev.log(
        'Error updating connection request settings: $e',
        name: 'UserSessionService',
      );
      throw Exception('Failed to update connection request settings: $e');
    }
  }

  Future<String?> get userId async => await _storage.read(key: 'userId');
  Future<String?> get token async => await _storage.read(key: 'token');
  Future<String?> get email async => await _storage.read(key: 'userEmail');

  Future<void> clear() async => await _storage.deleteAll();
}

final userSessionService = UserSessionService();
