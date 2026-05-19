import 'dart:convert';
import 'dart:developer' as dev;
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:project/core/services/auth_service.dart';
import 'package:project/core/services/profilepage_api.dart';
import 'package:project/features/auth/domain/auth_provider.dart';
import 'package:project/features/auth/domain/auth_provider.dart' as auth;
import 'package:project/features/auth/domain/auth_repository_interface.dart';
import 'package:project/features/profilepage/models/certification_model.dart';
import 'package:project/features/profilepage/models/profile_model.dart';
import 'package:project/features/profilepage/profilepage_repo.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileState {
  final String userId;
  final String firstName;
  final String lastName;
  final String userName;
  final String? email;
  final String bio;
  final String location;
  final List<Map<String, dynamic>>? workExperience;
  final List<Map<String, dynamic>>? education;
  final List<Map<String, dynamic>> skills;
  final List<CertificationModel> certifications;
  final String industry;
  final String profileVisibility;
  final String? profileImagePath;
  final String? profileImageUrl;
  final Uint8List? profileImageBytes; // For web
  final String? coverImagePath;
  final Uint8List? coverImageBytes; // For web
  final String? resumePath;
  final Uint8List? resumeBytes; // For web
  final String? resumeName;
  final String? certificatePath;
  final Uint8List? certificateBytes; // For web
  final String? certificateName; // Added to store resume file name
  final int? profileVisits;
  final bool allowConnectionRequests;
  final ProfileModel? profile;
  final String? error; // Added for connection request settings

  ProfileState({
    required this.userId,
    required this.firstName,
    required this.lastName,
    required this.userName,
    this.email,
    this.bio = '',
    this.location = '',
    this.workExperience,
    this.education,
    this.skills = const [],
    this.certifications = const [],
    this.industry = '',
    this.profileVisibility = 'Public',
    this.profileImagePath,
    this.profileImageBytes,
    this.coverImagePath,
    this.coverImageBytes,
    this.resumePath,
    this.resumeBytes,
    this.resumeName,
    this.certificatePath,
    this.certificateBytes,
    this.certificateName,
    this.profileVisits,
    this.profileImageUrl,
    this.allowConnectionRequests = true,
    this.profile,
    this.error,
  });

  ProfileState copyWith({
    String? userId,
    String? firstName,
    String? lastName,
    String? userName,
    String? email,
    String? bio,
    String? location,
    List<Map<String, dynamic>>? workExperience,
    List<Map<String, dynamic>>? education,
    List<Map<String, dynamic>>? skills,
    String? industry,
    String? profileVisibility,
    String? profileImagePath,
    Uint8List? profileImageBytes,
    String? coverImagePath,
    Uint8List? coverImageBytes,
    String? resumePath,
    Uint8List? resumeBytes,
    String? resumeName,
    String? cPath,
    List<CertificationModel>? certifications,
    Uint8List? certificateBytes,
    String? certificateName,
    int? profileVisits,
    String? profileImageUrl,
    String? certificatePath,
    bool? allowConnectionRequests,
    ProfileModel? profile,
    String? error,
  }) {
    return ProfileState(
      userId: userId ?? this.userId,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      userName: userName ?? this.userName,
      email: email ?? this.email,
      bio: bio ?? this.bio,
      location: location ?? this.location,
      workExperience: workExperience ?? this.workExperience,
      education: education ?? this.education,
      skills: skills ?? this.skills,
      certifications: certifications ?? this.certifications,
      industry: industry ?? this.industry,
      profileVisibility: profileVisibility ?? this.profileVisibility,
      profileImagePath: profileImagePath ?? this.profileImagePath,
      profileImageBytes: profileImageBytes ?? this.profileImageBytes,
      coverImagePath: coverImagePath ?? this.coverImagePath,
      coverImageBytes: coverImageBytes ?? this.coverImageBytes,
      resumePath: resumePath ?? this.resumePath,
      resumeBytes: resumeBytes ?? this.resumeBytes,
      resumeName: resumeName ?? this.resumeName,
      certificatePath: certificatePath ?? this.certificatePath,
      certificateBytes: certificateBytes ?? this.certificateBytes,
      certificateName: certificateName ?? this.certificateName,
      profileVisits: profileVisits ?? this.profileVisits,
      allowConnectionRequests:
          allowConnectionRequests ?? this.allowConnectionRequests,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      profile: profile ?? this.profile,
      error: error ?? this.error,
    );
  }

  String get displayName => '$firstName $lastName'.trim();
}

class ProfileNotifier extends StateNotifier<ProfileState> {
  final ProfilepageApi _apiService;
  final Ref ref;
  final Future<String?> Function() _getToken;
  final ProfileRepository profilerepo;
  final IAuthRepository authRepository;
  final FlutterSecureStorage secureStorage;

  static const List<String> suggestedSkills = [
    'Flutter',
    'Dart',
    'JavaScript',
    'Python',
    'Java',
    'Project Management',
    'UI/UX Design',
    'Data Analysis',
  ];

  ProfileNotifier({
    required ProfilepageApi profileApi,
    required this.ref,
    required Future<String?> Function() getToken,
    required this.profilerepo,
    required this.authRepository,
    required this.secureStorage,
  }) : _apiService = profileApi,
       _getToken = getToken,
       super(
         ProfileState(
           userId: '',
           firstName: '',
           lastName: '',
           userName: '',
           bio: 'Update your profile',
         ),
       );

  Future<void> createDefaultProfile({
    required String email,
    required String firstName,
    required String lastName,
    required String userName,
  }) async {
    try {
      final token = await ref.read(authTokenProvider);
      if (token == null) {
        throw Exception('Authentication token is missing');
      }

      // Assuming _apiService.createProfile expects the token as part of the request headers
      // and not as a direct parameter. Adjust according to your actual API service implementation.
      await _apiService.createDefaultProfile(
        firstName: firstName.isNotEmpty ? firstName : 'Adam',
        lastName: lastName.isNotEmpty ? lastName : 'El Masry',
        userName: userName,
        email: email,
        // If your API service needs the token, it should be handled internally
        // by the service when making the HTTP request
      );

      state = state.copyWith(
        firstName: firstName.isNotEmpty ? firstName : 'Adam',
        lastName: lastName.isNotEmpty ? lastName : 'El Masry',
        userName: userName,
        email: email,
      );
      dev.log(
        'Created default profile: ${state.displayName} (@${state.userName})',
        name: 'ProfileNotifier',
      );
    } catch (e) {
      dev.log('Error creating default profile: $e', name: 'ProfileNotifier');
      throw Exception('Failed to create default profile: ${e.toString()}');
    }
  }

  Future<Map<String, dynamic>> fetchProfile() async {
    try {
      // Fetch the token using authTokenProvider
      final token = await ref.read(authTokenProvider);
      if (token == null) {
        throw Exception('Authentication token is missing');
      }

      // Make the API call with the token
      final response =
          await _apiService
              .getUserProfile(); // Token should be handled internally
      final profile = response['profile'] as Map<String, dynamic>;
      dev.log('Fetched profile data: $profile', name: 'ProfileNotifier');

      final apiFirstName = profile['firstName']?.toString().trim() ?? '';
      final apiLastName = profile['lastName']?.toString().trim() ?? '';
      final apiUserName =
          profile['userName']?.toString().trim().toLowerCase() ?? '';

      state = state.copyWith(
        userId: profile['userId'] ?? state.userId,
        firstName:
            apiFirstName.isNotEmpty
                ? apiFirstName
                : (state.firstName.isNotEmpty ? state.firstName : 'Adam'),
        lastName:
            apiLastName.isNotEmpty
                ? apiLastName
                : (state.lastName.isNotEmpty ? state.lastName : 'El Masry'),
        userName:
            apiUserName.isNotEmpty
                ? apiUserName
                : (state.userName.isNotEmpty
                    ? state.userName
                    : ref.read(userProvider)?.userName?.trim().toLowerCase() ??
                        ''),
        email: profile['email'] ?? state.email ?? ref.read(userProvider)?.email,
        bio: profile['bio'] ?? state.bio,
        location: profile['location'] ?? state.location,
        industry: profile['industry'] ?? state.industry,
        skills:
            (profile['skills'] as List<dynamic>?)
                ?.cast<Map<String, dynamic>>() ??
            state.skills,
        workExperience:
            (profile['workExperience'] as List<dynamic>?)
                ?.cast<Map<String, dynamic>>() ??
            state.workExperience,
        profileImageUrl: profile['profilePictureUrl'] ?? state.profileImageUrl,

        allowConnectionRequests:
            profile['allowConnectionRequests'] ?? state.allowConnectionRequests,
      );

      dev.log(
        'Updated ProfileState: ${state.displayName} (@${state.userName})',
        name: 'ProfileNotifier',
      );
      return profile;
    } catch (e) {
      dev.log('Error fetching profile: $e', name: 'ProfileNotifier', error: e);
      final authUser = ref.read(userProvider);

      // Fallback logic with stricter defaults
      state = state.copyWith(
        firstName:
            state.firstName.isNotEmpty
                ? state.firstName
                : (authUser?.firstName?.trim().isNotEmpty == true
                    ? authUser!.firstName.trim()
                    : 'Adam'),
        lastName:
            state.lastName.isNotEmpty
                ? state.lastName
                : (authUser?.lastName?.trim().isNotEmpty == true
                    ? authUser!.lastName.trim()
                    : 'El Masry'),
        userName:
            state.userName.isNotEmpty
                ? state.userName
                : (authUser?.userName?.trim().toLowerCase().isNotEmpty == true
                    ? authUser!.userName.trim().toLowerCase()
                    : ''),
        email: state.email ?? authUser?.email,
      );

      dev.log(
        'Fallback to auth user after fetch failure: ${state.displayName} (@${state.userName})',
        name: 'ProfileNotifier',
      );

      if (e.toString().contains('401')) {
        dev.log(
          'Unauthorized access - please ensure a valid token is provided',
          name: 'ProfileNotifier',
        );
        // Optionally trigger logout if token is invalid
        await ref.read(authProvider.notifier).logout();
      }

      throw Exception('Failed to fetch profile: ${e.toString()}');
    }
  }

  Future<void> updateProfile({
    String? firstName,
    String? lastName,
    String? userName,
    String? email,
    String? bio,
    String? location,
    String? industry,
    Uint8List? profileImageBytes,
    String? profileImagePath,
    String? profileImageUrl,
    List<Map<String, dynamic>>? skills,
    List<Map<String, dynamic>>? workExperience,
    Uint8List? coverImageBytes,
    String? coverImagePath,
    Uint8List? resumeBytes,
    String? resumePath,
    Uint8List? certificateBytes,
    String? certificatePath,
  }) async {
    try {
      // Trim inputs
      final updatedFirstName = (firstName ?? state.firstName).trim();
      final updatedLastName = (lastName ?? state.lastName).trim();
      final updatedUserName = (userName ?? state.userName).trim().toLowerCase();

      // Validate inputs
      if (updatedFirstName.isEmpty || updatedLastName.isEmpty) {
        throw Exception('First name and last name are required');
      }
      if (updatedUserName.isEmpty || updatedUserName.length < 3) {
        throw Exception('Username must be at least 3 characters long');
      }

      // Prepare API payload
      final payload = {
        'firstName': updatedFirstName,
        'lastName': updatedLastName,
        'userName': updatedUserName,
        'email': email ?? state.email,
        'bio': bio ?? state.bio,
        'location': location ?? state.location,
        'industry': industry ?? state.industry,
      };

      dev.log(
        'Updating profile with payload: $payload',
        name: 'ProfileNotifier',
      );

      // Call API to update profile
      final response = await _apiService.updateProfile(payload);

      // Update state
      state = state.copyWith(
        firstName: updatedFirstName,
        lastName: updatedLastName,
        userName: updatedUserName,
        email: email ?? state.email,
        bio: response['profile']['bio'] ?? state.bio,
        location: response['profile']['location'] ?? state.location,
        industry: response['profile']['industry'] ?? state.industry,
        skills: skills ?? state.skills,
        workExperience: workExperience ?? state.workExperience,
        profileImagePath: profileImagePath ?? state.profileImagePath,
        coverImagePath: coverImagePath ?? state.coverImagePath,
        resumePath: resumePath ?? state.resumePath,
        profileImageUrl: profileImageUrl ?? state.profileImageUrl,
      );

      dev.log(
        'Profile updated successfully: ${state.firstName} ${state.lastName} (@${state.userName})',
        name: 'ProfileNotifier',
      );
    } catch (e) {
      dev.log('Error updating profile: $e', name: 'ProfileNotifier', error: e);
      throw Exception('Failed to update profile: $e');
    }
  }

  Future<void> uploadProfilePicture(Uint8List bytes, String fileName) async {
    final prefs = await SharedPreferences.getInstance();
    try {
      // Upload the image to the backend
      final response = await userSessionService.updateProfilePicture(
        bytes,
        fileName,
      );
      final profilePictureUrl = response['profilePictureUrl'];

      if (kIsWeb) {
        state = state.copyWith(
          profileImageBytes: bytes,
          profileImagePath: null,
          profileImageUrl: profilePictureUrl, // Store the URL from the backend
        );
        await prefs.setString('profileImageBytes', base64Encode(bytes));
        print(
          'Profile picture updated (web): bytes length: ${state.profileImageBytes?.length}, URL: $profilePictureUrl',
        );
      } else {
        final tempDir = await getTemporaryDirectory();
        final file = File('${tempDir.path}/$fileName');
        await file.writeAsBytes(bytes);
        state = state.copyWith(
          profileImagePath: file.path,
          profileImageBytes: null,
          profileImageUrl: profilePictureUrl, // Store the URL from the backend
        );
        await prefs.setString('profileImagePath', file.path);
        print(
          'Profile picture updated (mobile): path: ${state.profileImagePath}, URL: $profilePictureUrl',
        );
        print('File exists: ${File(state.profileImagePath!).existsSync()}');
      }
    } catch (e) {
      print('Error uploading profile picture: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> deleteProfilePicture() async {
    try {
      final token = await _getToken();
      if (token == null) {
        throw Exception('Authentication error: Please log in again.');
      }
      dev.log('Deleting profile picture', name: 'ProfilepageApi');
      await profilerepo.deleteProfilePicture(token);
      state = state.copyWith(
        profileImagePath: null,
        profileImageBytes: null,
        profileImageUrl: null,
      );
      return {
        'message': 'Profile picture deleted successfully',
        'profilePictureUrl': null,
      };
    } catch (e) {
      dev.log('Error deleting profile picture: $e', name: 'ProfilepageApi');
      throw Exception('Failed to delete profile picture: $e');
    }
  }

  Future<void> uploadCoverPhoto(Uint8List imageBytes, String fileName) async {
    try {
      final token = await _getToken();
      if (token == null) {
        throw Exception('Authentication error: Please log in again.');
      }
      dev.log('Retrieved token: $token', name: 'ProfileNotifier');
      final response = await _apiService.updateCoverPhoto(
        imageBytes,
        fileName,
      ); // No token parameter
      state = state.copyWith(coverImagePath: response['coverPhotoUrl']);
    } catch (e) {
      dev.log(
        'Error uploading cover photo: $e',
        name: 'ProfileNotifier',
        error: e,
      );
      if (e.toString().contains('Unauthorized') ||
          e.toString().contains('Session expired') ||
          e.toString().contains('invalid token')) {
        throw Exception('Authentication error: Please log in again.');
      }
      throw Exception('Failed to upload cover photo: $e');
    }

    Future<Map<String, dynamic>> deleteProfilePicture() async {
      try {
        final token = await _getToken();
        if (token == null) {
          throw Exception('Authentication error: Please log in again.');
        }
        dev.log('Deleting profile picture', name: 'ProfilepageApi');
        await profilerepo.deleteProfilePicture(token); // Positional parameter
        state = state.copyWith(profileImagePath: null, profileImageBytes: null);
        return {
          'message': 'Profile picture deleted successfully',
          'profilePictureUrl': null,
        };
      } catch (e) {
        dev.log('Error deleting profile picture: $e', name: 'ProfilepageApi');
        throw Exception('Failed to delete profile picture: $e');
      }
    }

    Future<void> uploadCoverPhoto(Uint8List imageBytes, String fileName) async {
      try {
        final token = await _getToken();
        if (token == null) {
          throw Exception('Authentication error: Please log in again.');
        }
        dev.log('Retrieved token: $token', name: 'ProfileNotifier');
        final response = await _apiService.updateCoverPhoto(
          imageBytes,
          fileName,
        ); // No token parameter
        state = state.copyWith(coverImagePath: response['coverPhotoUrl']);
      } catch (e) {
        dev.log(
          'Error uploading cover photo: $e',
          name: 'ProfileNotifier',
          error: e,
        );
        if (e.toString().contains('Unauthorized') ||
            e.toString().contains('Session expired') ||
            e.toString().contains('invalid token')) {
          throw Exception('Authentication error: Please log in again.');
        }
        throw Exception('Failed to upload cover photo: $e');
      }
    }
  }

  Future<Map<String, dynamic>> deleteCoverPhoto() async {
    try {
      final token = await _getToken();
      if (token == null) {
        throw Exception('Authentication error: Please log in again.');
      }
      dev.log('Deleting cover photo', name: 'ProfilepageApi');
      await profilerepo.deleteCoverPhoto(token);
      state = state.copyWith(coverImagePath: null, coverImageBytes: null);
      return {
        'message': 'Cover photo deleted successfully',
        'coverPhotoUrl': null,
      };
    } catch (e) {
      dev.log('Error deleting cover photo: $e', name: 'ProfilepageApi');
      throw Exception('Failed to delete cover photo: $e');
    }
  }

  Future<void> uploadResume(Uint8List fileBytes, String fileName) async {
    try {
      final token = await _getToken();
      if (token == null) {
        throw Exception('Authentication error: Please log in again.');
      }
      final response = await _apiService.updateResume(fileBytes, fileName);
      state = state.copyWith(
        resumePath: response['resumeUrl'],
        resumeName: fileName,
      );
    } catch (e) {
      dev.log('Error uploading resume: $e', name: 'ProfileNotifier', error: e);
      throw Exception('Failed to upload resume: $e');
    }
  }

  Future<Map<String, dynamic>> deleteResume() async {
    try {
      final token = await _getToken();
      if (token == null) {
        throw Exception('Authentication error: Please log in again.');
      }
      dev.log('Deleting resume', name: 'ProfilepageApi');
      final response = await _apiService.deleteResume();
      state = state.copyWith(
        resumePath: null,
        resumeBytes: null,
        resumeName: null,
      );
      return {'message': 'Resume deleted successfully', 'resumeUrl': null};
    } catch (e) {
      dev.log('Error deleting resume: $e', name: 'ProfilepageApi');
      throw Exception('Failed to delete resume: $e');
    }
  }

  Future<void> addCertification(CertificationModel certification) async {
    try {
      dev.log(
        'Adding certification: ${certification.name}',
        name: 'ProfileNotifier',
      );
      final newCertification = await userSessionService.addCertification(
        certification,
      );
      state = state.copyWith(
        certifications: [...state.certifications, newCertification],
      );
    } catch (e) {
      dev.log(
        'Error adding certification: $e',
        name: 'ProfileNotifier',
        error: e,
      );
      throw Exception('Failed to add certification: $e');
    }
  }

  Future<void> updateCertification(
    String certificationId,
    CertificationModel certification,
  ) async {
    try {
      dev.log(
        'Updating certification: $certificationId',
        name: 'ProfileNotifier',
      );
      final updatedCertification = await userSessionService.updateCertification(
        certificationId,
        certification,
      );
      state = state.copyWith(
        certifications:
            state.certifications
                .map((c) => c.id == certificationId ? updatedCertification : c)
                .toList(),
      );
    } catch (e) {
      dev.log(
        'Error updating certification: $e',
        name: 'ProfileNotifier',
        error: e,
      );
      throw Exception('Failed to update certification: $e');
    }
  }

  Future<void> deleteCertification(String certificationId) async {
    try {
      dev.log(
        'Deleting certification: $certificationId',
        name: 'ProfileNotifier',
      );
      await userSessionService.deleteCertification(certificationId);
      state = state.copyWith(
        certifications:
            state.certifications.where((c) => c.id != certificationId).toList(),
      );
    } catch (e) {
      dev.log(
        'Error deleting certification: $e',
        name: 'ProfileNotifier',
        error: e,
      );
      throw Exception('Failed to delete certification: $e');
    }
  }

  Future<void> addExperience(Map<String, dynamic> data) async {
    try {
      final response = await userSessionService.addExperience(data);
      final newExperience = {
        'id': response['experience']['id'],
        'companyName': data['companyName'],
        'position': data['position'],
        'startDate': data['startDate'],
        'endDate': data['endDate'],
        'currentJob': data['currentJob'],
        'description': data['description'],
        'location': data['location'],
        'skills': data['skills']?.cast<String>(),
      };
      state = state.copyWith(
        workExperience: [...state.workExperience ?? [], newExperience],
      );
    } catch (e) {
      print('Error adding experience: $e');
      rethrow;
    }
  }

  Future<void> updateExperience(
    String experienceId,
    Map<String, dynamic> data,
  ) async {
    try {
      await userSessionService.updateExperience(experienceId, data);
      final updatedExperience = {
        'id': experienceId,
        'companyName': data['companyName'],
        'position': data['position'],
        'startDate': data['startDate'],
        'endDate': data['endDate'],
        'currentJob': data['currentJob'],
        'description': data['description'],
        'location': data['location'],
        'skills': data['skills']?.cast<String>(),
      };

      state = state.copyWith(
        workExperience:
            state.workExperience
                ?.map(
                  (exp) => exp['id'] == experienceId ? updatedExperience : exp,
                )
                .toList(),
      );
    } catch (e) {
      print('Error updating experience: $e');
      rethrow;
    }
  }

  Future<void> deleteExperience(String experienceId) async {
    try {
      await userSessionService.deleteExperience(experienceId);
      state = state.copyWith(
        workExperience:
            state.workExperience
                ?.where((exp) => exp['id'] != experienceId)
                .toList(),
      );
    } catch (e) {
      print('Error deleting experience: $e');
      rethrow;
    }
  }

  Future<void> addEducation(Map<String, dynamic> data) async {
    String tempId =
        DateTime.now().millisecondsSinceEpoch
            .toString(); // ✅ move out for catch block

    try {
      if (data['school'] == null || data['school'].toString().isEmpty) {
        throw Exception('School name is required');
      }

      final tempEducation = {...data, 'id': tempId, 'isSyncing': true};

      state = state.copyWith(education: [...?state.education, tempEducation]);

      final response = await _apiService.addEducation(data);
      final newEducation = response['education'] as Map<String, dynamic>;

      state = state.copyWith(
        education:
            state.education?.map((edu) {
              return edu['id'] == tempId ? newEducation : edu;
            }).toList(),
      );
    } catch (e) {
      state = state.copyWith(
        education:
            state.education?.where((edu) => edu['id'] != tempId).toList(),
      );
      dev.log('Error adding education: $e', name: 'ProfileNotifier');
      rethrow;
    }
  }

  Future<void> updateEducation(String id, Map<String, dynamic> data) async {
    Map<String, dynamic>? previousEducation;

    try {
      previousEducation = state.education?.firstWhere((edu) => edu['id'] == id);

      state = state.copyWith(
        education:
            state.education?.map((edu) {
              return edu['id'] == id
                  ? {...edu, ...data, 'isSyncing': true}
                  : edu;
            }).toList(),
      );

      final response = await _apiService.updateEducation(id, data);
      final updatedEducation = response['education'] as Map<String, dynamic>;

      state = state.copyWith(
        education:
            state.education?.map((edu) {
              return edu['id'] == id ? updatedEducation : edu;
            }).toList(),
      );
    } catch (e) {
      if (previousEducation != null) {
        state = state.copyWith(
          education:
              state.education?.map((edu) {
                return edu['id'] == id ? previousEducation! : edu;
              }).toList(),
        );
      }
      dev.log('Error updating education: $e', name: 'ProfileNotifier');
      rethrow;
    }
  }

  Future<void> deleteEducation(String id) async {
    Map<String, dynamic>? educationToDelete;

    try {
      educationToDelete = state.education?.firstWhere((edu) => edu['id'] == id);

      state = state.copyWith(
        education: state.education?.where((edu) => edu['id'] != id).toList(),
      );

      await _apiService.deleteEducation(id);
    } catch (e) {
      if (educationToDelete != null) {
        state = state.copyWith(
          education: [...?state.education, educationToDelete],
        );
      }
      dev.log('Error deleting education: $e', name: 'ProfileNotifier');
      rethrow;
    }
  }

  Future<void> addSkill(String skill) async {
    try {
      // Check if skill already exists (case insensitive comparison)
      final skillExists = state.skills.any(
        (existingSkill) =>
            existingSkill['skill'].toString().toLowerCase() ==
            skill.toLowerCase(),
      );

      if (skillExists) {
        throw Exception('Skill already exists');
      }

      dev.log('Adding skill: $skill', name: 'ProfileNotifier');
      final response = await _apiService.addSkill(skill);

      // Update local state with the new skill
      state = state.copyWith(
        skills: [
          ...state.skills,
          {
            'id': response['newSkill']['id'],
            'skill': response['newSkill']['name'],
          },
        ],
      );
    } catch (e) {
      dev.log('Error adding skill: $e', name: 'ProfileNotifier', error: e);
      rethrow;
    }
  }

  Future<void> deleteSkill(String skillId) async {
    try {
      dev.log(
        'Deleting skill in ProfileNotifier: $skillId',
        name: 'ProfileNotifier',
      );
      final response = await _apiService.deleteSkill(skillId);
      dev.log('Delete skill response: $response', name: 'ProfileNotifier');
      // Use the updated profile from the response
      final updatedProfile = response['profile'];
      state = state.copyWith(
        skills:
            (updatedProfile['skills'] as List<dynamic>?)?.map((skill) {
              return {
                'id': skill['id']?.toString() ?? '',
                'skill':
                    skill['skillName']?.toString() ??
                    skill['name']?.toString() ??
                    skill['skill']?.toString() ??
                    '',
              };
            }).toList() ??
            state.skills,
      );
    } catch (e) {
      dev.log('Error deleting skill: $e', name: 'ProfileNotifier', error: e);
      rethrow;
    }
  }

  Future<void> updateVisibility(String visibility) async {
    try {
      await _apiService.updateVisibility(visibility);
      state = state.copyWith(profileVisibility: visibility);
    } catch (e) {
      dev.log(
        'Error updating visibility: $e',
        name: 'ProfileNotifier',
        error: e,
      );
      throw Exception('Failed to update visibility: $e');
    }
  }

  Future<void> updateConnectionRequestSettings(
    bool allowConnectionRequests,
  ) async {
    try {
      dev.log(
        'Updating connection request settings: allowConnectionRequests=$allowConnectionRequests',
        name: 'ProfileNotifier',
      );

      // Call the API to update the setting
      await _apiService.updateConnectionRequestSettings(
        allowConnectionRequests,
      );

      // Update local state
      state = state.copyWith(allowConnectionRequests: allowConnectionRequests);

      dev.log(
        'Connection request settings updated successfully',
        name: 'ProfileNotifier',
      );
    } catch (e) {
      dev.log(
        'Error updating connection request settings: $e',
        name: 'ProfileNotifier',
        error: e,
      );
      throw Exception('Failed to update connection request settings: $e');
    }
  }

  void clearProfile() {
    state = ProfileState(
      userId: '',
      firstName: '',
      lastName: '',
      userName: '',
      bio: 'Update your profile',
    );
    dev.log('Profile state reset');
  }
}

final otherProfileProvider = FutureProvider.family<ProfileState?, String>((
  ref,
  userId,
) async {
  final apiService = await ref.watch(profilepageApiProvider.future);
  try {
    final response = await apiService.getUserProfileById(userId);
    final profile = response;
    return ProfileState(
      userId: profile['userId']?.toString() ?? userId,
      firstName: profile['firstName']?.toString() ?? '',
      lastName: profile['lastName']?.toString() ?? '',
      userName: profile['userName']?.toString() ?? '',

      email: profile['email']?.toString(),
      bio: profile['bio']?.toString() ?? '',
      location: profile['location']?.toString() ?? '',
      workExperience: List<Map<String, dynamic>>.from(
        profile['experiences'] ?? [],
      ),
      education: List<Map<String, dynamic>>.from(profile['educations'] ?? []),
      certifications:
          (profile['certifications'] as List<dynamic>?)
              ?.map(
                (cert) =>
                    CertificationModel.fromJson(cert as Map<String, dynamic>),
              )
              .toList() ??
          [],
      skills:
          (profile['skills'] as List<dynamic>?)
              ?.map(
                (skill) => {
                  'id': skill['id']?.toString() ?? '',
                  'skill':
                      skill['skillName']?.toString() ??
                      skill['name']?.toString() ??
                      skill['skill']?.toString() ??
                      '',
                },
              )
              .toList() ??
          [],
      industry: profile['industry']?.toString() ?? '',
      profileVisibility: profile['visibility']?.toString() ?? 'Public',
      profileImagePath: profile['profilePictureUrl']?.toString(),
      coverImagePath: profile['coverPhotoUrl']?.toString(),
      resumePath: profile['resumeUrl']?.toString(),
      resumeName: profile['resumeUrl']?.toString()?.split('/').last,
    );
  } catch (e) {
    dev.log(
      'Failed to fetch profile for user $userId: $e',
      name: 'OtherProfileProvider',
      error: e,
    );
    return null;
  }
});

final profilepageApiProvider = FutureProvider<ProfilepageApi>((ref) async {
  final authRepository = ref.watch(authRepositoryProvider);
  final token = await authRepository.getToken() ?? '';
  return ProfilepageApi(ref, token);
});

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository(); // Initialize your ProfileRepository as needed
});

final secureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage();
});

final profileProvider = StateNotifierProvider<ProfileNotifier, ProfileState>((
  ref,
) {
  final apiService = ProfilepageApi(ref, null);
  final profileRepo = ref.read(profileRepositoryProvider);
  final authRepo = ref.read(authRepositoryProvider);
  final secureStorage = ref.read(secureStorageProvider);

  return ProfileNotifier(
    profileApi: apiService,
    ref: ref,
    getToken: () => ref.read(authTokenProvider),
    profilerepo: profileRepo,
    authRepository: authRepo,
    secureStorage: secureStorage,
  );
});

class ProfileNotifier2 extends ChangeNotifier {
  final ProfileRepository _repository;
  ProfileState _state;
  final UserSessionService _userSessionService =
      userSessionService; // Instance of UserSessionService
  ProfileNotifier2(this._repository)
    : _state = ProfileState(
        userId: '',
        firstName: '',
        lastName: '',
        userName: '',
        bio: '',
      );

  ProfileState get state => _state;

  Future<void> updateProfile({
    required String userId,
    required String firstName,
    required String lastName,
    required String userName,
    String? about,
    String? location,
    String? industry,
    List<Map<String, dynamic>>? workExperience,
    List<Map<String, dynamic>>? education,
    List<Map<String, dynamic>>? skills,
  }) async {
    try {
      final data = {
        'userId': userId,
        'firstName': firstName,
        'lastName': lastName,
        'userName': userName,
        'bio': about,
        'location': location,
        'industry': industry,
      };

      // Update the basic profile information
      final token = await _userSessionService.token;
      if (token == null) throw Exception('Authentication required');

      await _repository.updateProfile(data, token);

      // Update work experience
      if (workExperience != null) {
        for (var exp in _state.workExperience ?? []) {
          if (exp['id'] != null) {
            await _repository.deleteExperience(exp['id'].toString(), token);
          }
        }
        for (var exp in workExperience) {
          await _repository.addExperience(token, exp);
        }
      }

      // Update education
      if (education != null) {
        for (var edu in _state.education ?? []) {
          if (edu['id'] != null) {
            await _repository.deleteEducation(edu['id'].toString(), token);
          }
        }
        for (var edu in education) {
          await _repository.addEducation(token, edu);
        }
      }

      // Update skills
      if (skills != null) {
        for (var skill in _state.skills) {
          if (skill['id'] != null) {
            await _repository.deleteSkill(skill['id'].toString(), token);
          }
        }
        for (var skill in skills) {
          await _repository.addSkill(skill['name'] as String, token);
        }
      }

      // Fetch the updated profile
      final updatedProfile = await _repository.getUserProfile(token);

      // Update state
      _state = ProfileState(
        userId: userId,
        firstName: updatedProfile['firstName'] ?? firstName,
        lastName: updatedProfile['lastName'] ?? lastName,
        userName: updatedProfile['userName'] ?? userName,
        bio: updatedProfile['bio'] ?? about ?? _state.bio,
        location: updatedProfile['location'] ?? location ?? _state.location,
        industry: updatedProfile['industry'] ?? industry ?? _state.industry,
        email: updatedProfile['email'] ?? _state.email,
        workExperience:
            (updatedProfile['workExperience'] as List<dynamic>?)
                ?.cast<Map<String, dynamic>>() ??
            workExperience ??
            _state.workExperience,
        education:
            (updatedProfile['education'] as List<dynamic>?)
                ?.cast<Map<String, dynamic>>() ??
            education ??
            _state.education,
        skills:
            (updatedProfile['skills'] as List<dynamic>?)
                ?.cast<Map<String, dynamic>>() ??
            skills ??
            _state.skills,
      );

      notifyListeners();
    } catch (e) {
      dev.log('Error updating profile: $e', name: 'ProfileNotifier2');
      _state = _state.copyWith(error: e.toString());
      notifyListeners();
      rethrow;
    }
  }

  Future<void> createDefaultProfile({
    required String email,
    required String firstName,
    required String lastName,
    required String userName,
  }) async {
    try {
      final response = await _repository.createDefaultProfile(
        email,
        firstName: firstName,
        lastName: lastName,
        userName: userName,
      );

      _state = ProfileState(
        userId: response['profile']['userId'] ?? '',
        firstName: response['profile']['firstName'] ?? firstName,
        lastName: response['profile']['lastName'] ?? lastName,
        userName: response['profile']['userName'] ?? userName,
        email: email,
      );

      notifyListeners();
    } catch (e) {
      dev.log('Error creating default profile: $e', name: 'ProfileNotifier2');
      _state = _state.copyWith(error: e.toString());
      notifyListeners();
      rethrow;
    }
  }

  void initializeProfile({
    required String userId,
    required String firstName,
    required String lastName,
    required String userName,
    String? email,
  }) {
    _state = ProfileState(
      userId: userId,
      firstName: firstName,
      lastName: lastName,
      userName: userName,
      email: email,
    );
    notifyListeners();
  }

  void clearError() {
    _state = _state.copyWith(error: null);
    notifyListeners();
  }
}
