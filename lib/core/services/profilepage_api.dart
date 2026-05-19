import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:project/config/app_config.dart';
import 'package:project/features/auth/domain/auth_provider.dart';
import 'package:project/features/auth/domain/auth_provider.dart' as auth;
import 'package:project/features/profilepage/profilepage_repo.dart';

import 'dart:developer' as dev;

class ProfilepageApi {
  final ProfileRepository _profileRepository;
  late String token = ''; // Make token non-nullable after initialization
  final Ref ref;
  final String baseUrl = AppConfig.apiUrl;

  ProfilepageApi(this.ref, String? initialToken)
    : _profileRepository = ProfileRepository() {
    token = initialToken ?? '';
    // Remove _initializeToken() call here since it's async
    // and we can't do async work in a constructor
  }
  Future<void> _initializeToken() async {
    try {
      final authState = ref.read(authProvider);
      if (authState.isAuthenticated && authState.user != null) {
        final newToken = await ref.read(authRepositoryProvider).getToken();
        if (newToken != null) {
          token = newToken;
          dev.log(
            'Initialized ProfilepageApi with token: $token',
            name: 'ProfilepageApi',
          );
        } else {
          dev.log('Warning: Token is empty or null', name: 'ProfilepageApi');
          token = '';
        }
      } else {
        dev.log('User not authenticated', name: 'ProfilepageApi');
        token = '';
      }
    } catch (e) {
      dev.log('Error initializing token: $e', name: 'ProfilepageApi');
      token = '';
    }
  }

  Future<String> _getValidToken() async {
    if (token != null && await _validateToken(token!)) {
      return token!;
    }

    // Get fresh token from auth repository
    final newToken = await ref.read(auth.authRepositoryProvider).getToken();
    if (newToken == null) {
      throw Exception('Authentication required');
    }
    token = newToken;
    return newToken;
  }

  Future<bool> _validateToken(String token) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/validate'),
        headers: {'Authorization': 'Bearer $token'},
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> getAllUsers() async {
    try {
      await _refreshTokenIfNeeded();
      final response = await http.get(
        Uri.parse('$baseUrl/api/users'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final currentUserId = ref.read(auth.currentUserIdProvider);

        if (currentUserId == null) {
          throw Exception('Current user ID not found. Please log in again.');
        }

        dev.log('API response for getAllUsers: $data', name: 'ProfilepageApi');

        // Handle the API response
        List<Map<String, dynamic>> usersList;
        if (data is List) {
          usersList = data.whereType<Map<String, dynamic>>().toList();
          dev.log(
            'Users data is a List with ${usersList.length} items',
            name: 'ProfilepageApi',
          );
        } else if (data is Map && data['users'] != null) {
          var usersData = data['users'];
          if (usersData is List) {
            usersList = usersData.whereType<Map<String, dynamic>>().toList();
            dev.log(
              'Users data (from Map) is a List with ${usersList.length} items',
              name: 'ProfilepageApi',
            );
          } else if (usersData is Map) {
            usersList =
                usersData.values
                    .whereType<Map<String, dynamic>>()
                    .map((user) => Map<String, dynamic>.from(user))
                    .toList();
            dev.log(
              'Users data (from Map) is a Map converted to List with ${usersList.length} items',
              name: 'ProfilepageApi',
            );
          } else {
            dev.log(
              'Unexpected format for users data, falling back to empty list: $usersData',
              name: 'ProfilepageApi',
            );
            return [];
          }
        } else {
          dev.log(
            'Unexpected response format, falling back to empty list: $data',
            name: 'ProfilepageApi',
          );
          return [];
        }

        if (usersList.isEmpty) {
          dev.log('No valid user data after parsing', name: 'ProfilepageApi');
          return [];
        }

        final filteredUsers =
            usersList
                .where((user) {
                  final userId = user['id']?.toString();
                  if (userId == null) {
                    dev.log(
                      'Skipping user with null id: $user',
                      name: 'ProfilepageApi',
                    );
                    return false;
                  }
                  return userId != currentUserId;
                })
                .map(
                  (user) => {
                    'id': user['id']?.toString() ?? '',
                    'user_name': user['user_name']?.toString() ?? '',
                    'firstName': user['first_name']?.toString() ?? '',
                    'lastName': user['last_name']?.toString() ?? '',
                    'bio': user['bio']?.toString() ?? '',
                    'profileImagePath': user['profilePictureUrl']?.toString(),
                  },
                )
                .toList();

        dev.log('Filtered users: $filteredUsers', name: 'ProfilepageApi');
        return filteredUsers;
      }
      throw Exception('Failed to load users: ${response.statusCode}');
    } catch (e) {
      dev.log('Error getting users: $e', name: 'ProfilepageApi');
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> searchUsers(
    String query, [
    String? userId,
  ]) async {
    try {
      await _refreshTokenIfNeeded();
      if (token.isEmpty) {
        throw Exception(
          'Authentication failed: No token available. Please log in again.',
        );
      }

      dev.log(
        'Searching users with query: $query, token: $token',
        name: 'ApiService',
      );

      final uri = Uri.parse(
        '$baseUrl/api/users/me/search',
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

  Future<List<Map<String, dynamic>>> getAllUsersRaw() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/users/raw'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data is List) {
        return data.whereType<Map<String, dynamic>>().toList();
      }
      dev.log('Raw users data is not a List: $data', name: 'ProfilepageApi');
      return [];
    }
    throw Exception('Failed to load users');
  }

  Future<void> _refreshTokenIfNeeded() async {
    if (token.isEmpty) {
      // If we don't have a token, try to get one
      final newToken = await ref.read(authRepositoryProvider).getToken();
      if (newToken == null) {
        throw Exception(
          'Authentication failed: Session expired. Please log in again.',
        );
      }
      token = newToken;
    }

    // Then validate the token
    if (!(await _validateToken(token))) {
      final authNotifier = ref.read(authProvider.notifier);
      await authNotifier.rehydrateUser();
      final newToken = await ref.read(authRepositoryProvider).getToken();
      if (newToken == null) {
        throw Exception(
          'Authentication failed: Session expired. Please log in again.',
        );
      }
      token = newToken;
      dev.log('Token refreshed: $newToken', name: 'ProfilepageApi');
    }
  }

  Future<Map<String, dynamic>> getUserProfileById(String userId) async {
    try {
      await _refreshTokenIfNeeded();
      final response = await http.get(
        Uri.parse('$baseUrl/api/profiles/me/$userId'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        dev.log(
          'Profile response for user $userId: $data',
          name: 'ProfilepageApi',
        );
        return data;
      }
      throw Exception(
        'Failed to fetch profile for user $userId: ${response.statusCode}',
      );
    } catch (e) {
      dev.log(
        'Error fetching profile for user $userId: $e',
        name: 'ProfilepageApi',
      );
      throw Exception('Failed to fetch profile for user $userId: $e');
    }
  }

  Future<Map<String, dynamic>> createDefaultProfile({
    String? firstName,
    String? lastName,
    String? userName,
    String? email,
  }) async {
    try {
      await _refreshTokenIfNeeded();
      if (token.isEmpty) {
        throw Exception('Authentication failed: No token available');
      }

      dev.log('Creating profile for user: $userName', name: 'ProfilepageApi');

      final response = await http.post(
        Uri.parse('$baseUrl/api/profiles/me'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'firstName': firstName,
          'lastName': lastName,
          'userName': userName,
          'email': email,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return {
          'message': data['message'] ?? 'Profile created successfully',
          'profile':
              data['profile'] ??
              {
                'firstName': firstName,
                'lastName': lastName,
                'userName': userName,
                'email': email,
              },
        };
      } else if (response.statusCode == 400) {
        throw Exception('Bad request: ${response.body}');
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized: Please log in again');
      } else {
        throw Exception('Failed to create profile: ${response.statusCode}');
      }
    } catch (e) {
      dev.log('Error creating profile: $e', name: 'ProfilepageApi');
      rethrow;
    }
  }

  // Helper method to generate a default username
  // String _generateDefaultUsername(String? firstName, String? lastName) {
  //   String baseUserName = '';
  //   if (firstName != null && firstName.isNotEmpty) {
  //     baseUserName += firstName.toLowerCase().replaceAll(' ', '');
  //   }
  //   if (lastName != null && lastName.isNotEmpty) {
  //     baseUserName += baseUserName.isEmpty ? lastName.toLowerCase().replaceAll(' ', '') : '_${lastName.toLowerCase().replaceAll(' ', '')}';
  //   }
  //   return baseUserName.isEmpty ? 'user_${DateTime.now().millisecondsSinceEpoch}' : baseUserName;
  // }

  Future<Map<String, dynamic>> getUserProfile() async {
    try {
      await _refreshTokenIfNeeded();
      if (token.isEmpty) {
        throw Exception(
          'Authentication failed: No token available. Please log in again.',
        );
      }
      dev.log(
        'Fetching user profile with token: $token',
        name: 'ProfilepageApi',
      );
      final profile = await _profileRepository.getUserProfile(token);
      return {'profile': profile};
    } catch (e) {
      dev.log('Error fetching user profile: $e', name: 'ProfilepageApi');
      if (e.toString().contains('Authentication failed')) {
        throw Exception('Authentication failed: Please log in again.');
      }
      throw Exception('Failed to fetch profile: $e');
    }
  }

  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> data) async {
    try {
      await _refreshTokenIfNeeded();
      final response = await _profileRepository.updateProfile(data, token);

      // Return the full profile data
      return {
        'profile': {
          'userName': response['userName'] ?? data['userName'] ?? '',
          'firstName': response['firstName'] ?? data['firstName'] ?? '',
          'lastName': response['lastName'] ?? data['lastName'] ?? '',
          'bio': response['bio'] ?? data['bio'] ?? '',
          'location': response['location'] ?? data['location'] ?? '',
          'industry': response['industry'] ?? data['industry'] ?? '',
          'workExperience':
              response['workExperience'] ?? data['workExperience'] ?? [],
          'education': response['education'] ?? data['education'] ?? [],
          'skills': response['skills'] ?? data['skills'] ?? [],
        },
      };
    } catch (e) {
      dev.log('Error updating profile: $e', name: 'ProfilepageApi');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> updateProfilePicture(
    Uint8List bytes,
    String fileName,
  ) async {
    try {
      dev.log('Uploading profile picture: $fileName', name: 'ProfilepageApi');
      final url = await _profileRepository.updateProfilePicture(
        bytes,
        fileName,
        token,
      );
      return {'profilePictureUrl': url};
    } catch (e) {
      dev.log('Error uploading profile picture: $e', name: 'ProfilepageApi');
      throw Exception('Failed to upload profile picture: $e');
    }
  }

  Future<Map<String, dynamic>> updateCoverPhoto(
    Uint8List bytes,
    String fileName,
  ) async {
    try {
      dev.log('Uploading cover photo: $fileName', name: 'ProfilepageApi');
      final url = await _profileRepository.updateCoverPhoto(
        bytes,
        fileName,
        token,
      );
      return {'coverPhotoUrl': url};
    } catch (e) {
      dev.log('Error uploading cover photo: $e', name: 'ProfilepageApi');
      throw Exception('Failed to upload cover photo: $e');
    }
  }

  Future<Map<String, dynamic>> deleteProfilePicture({
    required String token,
  }) async {
    try {
      dev.log('Deleting profile picture', name: 'ProfilepageApi');
      await _profileRepository.deleteProfilePicture(token);
      return {
        'message': 'Profile picture deleted successfully',
        'profilePictureUrl': null,
      };
    } catch (e) {
      dev.log('Error deleting profile picture: $e', name: 'ProfilepageApi');
      throw Exception('Failed to delete profile picture: $e');
    }
  }

  Future<Map<String, dynamic>> deleteCoverPhoto() async {
    try {
      dev.log('Deleting cover photo', name: 'ProfilepageApi');
      await _profileRepository.deleteCoverPhoto(token);
      return {
        'message': 'Cover photo deleted successfully',
        'coverPhotoUrl': null,
      };
    } catch (e) {
      dev.log('Error deleting cover photo: $e', name: 'ProfilepageApi');
      throw Exception('Failed to delete cover photo: $e');
    }
  }

  // In ProfilepageApi
  Future<Map<String, dynamic>> updateResume(
    Uint8List bytes,
    String fileName,
  ) async {
    try {
      await _refreshTokenIfNeeded();
      if (token.isEmpty) {
        throw Exception('Authentication failed: No token available');
      }
      return await _profileRepository.updateResume(bytes, fileName, token);
    } catch (e) {
      dev.log('Error uploading resume: $e', name: 'ProfilepageApi');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> deleteResume() async {
    try {
      dev.log('Deleting resume', name: 'ProfilepageApi');
      await _profileRepository.deleteResume(token);
      return {'message': 'Resume deleted successfully', 'resumeUrl': null};
    } catch (e) {
      dev.log('Error deleting resume: $e', name: 'ProfilepageApi');
      throw Exception('Failed to delete resume: $e');
    }
  }

  Future<Map<String, dynamic>> addExperience(Map<String, dynamic> data) async {
    try {
      await _refreshTokenIfNeeded();
      if (token.isEmpty) {
        throw Exception(
          'Authentication failed: No token available. Please log in again.',
        );
      }
      dev.log('Adding experience: $data', name: 'ProfilepageApi');
      final response = await _profileRepository.addExperience(token, data);
      return {'experience': response};
    } catch (e) {
      dev.log('Error adding experience: $e', name: 'ProfilepageApi');
      throw Exception('Failed to add experience: $e');
    }
  }

  Future<Map<String, dynamic>> updateExperience(
    String experienceId,
    Map<String, dynamic> data,
  ) async {
    try {
      dev.log('Updating experience: $experienceId', name: 'ProfilepageApi');
      final response = await _profileRepository.updateExperience(
        experienceId,
        data,
        token,
      );
      return {'experience': response};
    } catch (e) {
      dev.log('Error updating experience: $e', name: 'ProfilepageApi');
      throw Exception('Failed to update experience: $e');
    }
  }

  Future<Map<String, dynamic>> deleteExperience(String experienceId) async {
    try {
      dev.log('Deleting experience: $experienceId', name: 'ProfilepageApi');
      final response = await _profileRepository.deleteExperience(
        experienceId,
        token,
      );
      return {'message': 'Experience deleted successfully'};
    } catch (e) {
      dev.log('Error deleting experience: $e', name: 'ProfilepageApi');
      throw Exception('Failed to delete experience: $e');
    }
  }

  Future<Map<String, dynamic>> addEducation(Map<String, dynamic> data) async {
    try {
      await _refreshTokenIfNeeded();
      if (token.isEmpty) {
        throw Exception(
          'Authentication failed: No token available. Please log in again.',
        );
      }
      dev.log('Adding education: $data', name: 'ProfilepageApi');
      final response = await _profileRepository.addEducation(
        token,
        data,
      ); // Fixed argument order
      return {
        'message': 'Education added successfully',
        'education': response['education'] ?? data,
      };
    } catch (e) {
      dev.log('Error adding education: $e', name: 'ProfilepageApi');
      throw Exception('Failed to add education: $e');
    }
  }

  Future<Map<String, dynamic>> updateEducation(
    String educationId,
    Map<String, dynamic> data,
  ) async {
    try {
      dev.log('Updating education: $educationId', name: 'ProfilepageApi');
      final response = await _profileRepository.updateEducation(
        educationId,
        data,
        token,
      );
      return {
        'message': 'Education updated successfully',
        'education': response['education'] ?? data,
      };
    } catch (e) {
      dev.log('Error updating education: $e', name: 'ProfilepageApi');
      throw Exception('Failed to update education: $e');
    }
  }

  Future<Map<String, dynamic>> deleteEducation(String educationId) async {
    try {
      dev.log('Deleting education: $educationId', name: 'ProfilepageApi');
      await _profileRepository.deleteEducation(educationId, token);
      return {'message': 'Education deleted successfully'};
    } catch (e) {
      dev.log('Error deleting education: $e', name: 'ProfilepageApi');
      throw Exception('Failed to delete education: $e');
    }
  }

  Future<Map<String, dynamic>> addCertification(
    Map<String, dynamic> data,
  ) async {
    try {
      await _refreshTokenIfNeeded();
      if (token.isEmpty) {
        throw Exception(
          'Authentication failed: No token available. Please log in again.',
        );
      }

      dev.log('Adding certification: $data', name: 'ProfilepageApi');

      if (data['name'] == null || (data['name'] as String).isEmpty) {
        throw Exception('Certification name is required');
      }
      if (data['issuedBy'] == null || (data['issuedBy'] as String).isEmpty) {
        throw Exception('Issuing organization is required');
      }
      if (data['issueDate'] == null || (data['issueDate'] as String).isEmpty) {
        throw Exception('Issue date is required');
      }

      final response = await _profileRepository.addCertification(data, token);

      if (response['newCertification'] == null) {
        throw Exception('Server response missing certification data');
      }

      return {
        'message': 'Certification added successfully',
        'newCertification': response['newCertification'],
      };
    } catch (e) {
      dev.log('Error adding certification: $e', name: 'ProfilepageApi');
      if (e.toString().contains('500')) {
        throw Exception(
          'Server error while adding certification. Please try again later.',
        );
      } else if (e.toString().contains('Unauthorized')) {
        throw Exception('Authentication failed. Please log in again.');
      }
      throw Exception(
        'Failed to add certification: ${e.toString().replaceAll('Exception: ', '')}',
      );
    }
  }

  Future<Map<String, dynamic>> updateCertification(
    String certificationId,
    Map<String, dynamic> data,
  ) async {
    try {
      dev.log(
        'Updating certification: $certificationId',
        name: 'ProfilepageApi',
      );
      final response = await _profileRepository.updateCertification(
        certificationId,
        data,
        token,
      );
      return {'certification': response};
    } catch (e) {
      dev.log('Error updating certification: $e', name: 'ProfilepageApi');
      throw Exception('Failed to update certification: $e');
    }
  }

  Future<Map<String, dynamic>> deleteCertification(
    String certificationId,
  ) async {
    try {
      dev.log(
        'Deleting certification: $certificationId',
        name: 'ProfilepageApi',
      );
      await _profileRepository.deleteCertification(certificationId, token);
      return {'message': 'Certification deleted successfully'};
    } catch (e) {
      dev.log('Error deleting certification: $e', name: 'ProfilepageApi');
      throw Exception('Failed to delete certification: $e');
    }
  }

  Future<Map<String, dynamic>> addSkill(String skill) async {
    try {
      await _refreshTokenIfNeeded();

      dev.log('Adding skill: $skill', name: 'ProfilepageApi');

      final response = await http.post(
        Uri.parse('$baseUrl/api/profiles/me/skills'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'name': skill}),
      );

      if (response.statusCode != 200) {
        if (response.statusCode == 404) {
          final authState = ref.read(authProvider);
          await createDefaultProfile(
            firstName: authState.user?.firstName,
            lastName: authState.user?.lastName,
            userName: authState.user!.userName,
          );
          return addSkill(skill);
        }
        throw Exception('Failed to add skill: ${response.body}');
      }

      final responseData = jsonDecode(response.body);
      return {
        'message': responseData['message'],
        'newSkill': responseData['newSkill'],
      };
    } catch (e) {
      dev.log('Error adding skill: $e', name: 'ProfilepageApi');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> deleteSkill(String skillId) async {
    try {
      dev.log('Deleting skill: $skillId', name: 'ProfilepageApi');
      await _profileRepository.deleteSkill(skillId, token);
      final updatedProfile = await getUserProfile();
      dev.log(
        'Updated profile after deleting skill: $updatedProfile',
        name: 'ProfilepageApi',
      );
      return {
        'message': 'Skill deleted successfully',
        'profile': updatedProfile['profile'],
      };
    } catch (e) {
      dev.log('Error deleting skill: $e', name: 'ProfilepageApi');
      if (e.toString().contains('Unauthorized')) {
        throw Exception('Authentication failed: Please log in again.');
      }
      throw Exception('Failed to delete skill: $e');
    }
  }

  Future<Map<String, dynamic>> updateVisibility(String visibility) async {
    try {
      dev.log('Updating visibility: $visibility', name: 'ProfilepageApi');
      final response = await _profileRepository.updateVisibility(
        visibility,
        token,
      );
      return {'visibility': visibility};
    } catch (e) {
      dev.log('Error updating visibility: $e', name: 'ProfilepageApi');
      throw Exception('Failed to update visibility: $e');
    }
  }

  Future<Map<String, dynamic>> updateConnectionRequestSettings(
    bool allowConnectionRequests,
  ) async {
    try {
      await _refreshTokenIfNeeded();
      if (token.isEmpty) {
        throw Exception(
          'Authentication failed: No token available. Please log in again.',
        );
      }
      dev.log(
        'Updating connection request settings: allowConnectionRequests=$allowConnectionRequests',
        name: 'ProfilepageApi',
      );
      final response = await _profileRepository.updateConnectionRequestSettings(
        allowConnectionRequests,
        token,
      );
      return {
        'success': true,
        'allowConnectionRequests': allowConnectionRequests,
        'message':
            response['message'] ??
            'Connection request settings updated successfully',
      };
    } catch (e) {
      dev.log(
        'Error updating connection request settings: $e',
        name: 'ProfilepageApi',
      );
      if (e.toString().contains('Authentication failed')) {
        throw Exception('Authentication failed: Please log in again.');
      }
      throw Exception('Failed to update connection request settings: $e');
    }
  }

  when({
    required List Function() loading,
    required Never Function(dynamic error, dynamic stack) error,
    required Future<List> Function(dynamic apiService) data,
  }) {}

  followUser(String userIdToFollow) {}

  sendConnectionRequest(String toUserId) {}
}

// Add this provider definition
final profilepageApiProvider = Provider<ProfilepageApi>((ref) {
  // Initialize with null token - we'll refresh when needed
  return ProfilepageApi(ref, null);
});
