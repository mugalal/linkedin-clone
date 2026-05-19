import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:project/core/api_services/company_remote_datasource.dart';
import 'package:project/core/models/updatecompany_model.dart';

import 'package:project/jobs_hiring/data/datasoucres/remote/job_remote_datasource.dart';
import 'package:project/jobs_hiring/data/models/job_model.dart';
import 'package:project/model/follower.dart';

class ComProfileState {
  final String userId;
  final String? companyId;
  final String companyName;
  final String industry;
  final String description;
  final String about;
  final String website;
  final String organizationType;
  final String size;
  final String location;
  final List<Follower> followersList;
  final int followerCount;
  final DateTime? createdAt;
  final String? logoUrl;
  final List<JobModel> jobPostings;
  final List<CompanyUpdateModel> updates;
  final bool isLoading;
  final bool hasProfile;
  final String? adminUserId;
  final String? error;

  ComProfileState({
    this.userId = '',
    this.companyId,
    this.companyName = '',
    this.industry = '',
    this.description = '',
    this.about = '',
    this.website = '',
    this.organizationType = 'Privately held',
    this.size = '2-10 employees',
    this.location = '',
    this.followersList = const [],
    this.followerCount = 0,
    this.createdAt,
    this.logoUrl,
    this.jobPostings = const [],
    this.updates = const [],
    this.isLoading = false,
    this.hasProfile = false,
    this.adminUserId,
    this.error,
  });

  ComProfileState copyWith({
    String? userId,
    String? companyId,
    String? companyName,
    String? industry,
    String? description,
    String? about,
    String? website,
    String? organizationType,
    String? size,
    String? location,
    List<Follower>? followersList,
    int? followerCount,
    DateTime? createdAt,
    String? logoUrl,
    List<JobModel>? jobPostings,
    List<CompanyUpdateModel>? updates,
    bool? isLoading,
    bool? hasProfile,
    String? adminUserId,
    String? error,
  }) {
    return ComProfileState(
      userId: userId ?? this.userId,
      companyId: companyId ?? this.companyId,
      companyName: companyName ?? this.companyName,
      industry: industry ?? this.industry,
      description: description ?? this.description,
      about: about ?? this.about,
      website: website ?? this.website,
      organizationType: organizationType ?? this.organizationType,
      size: size ?? this.size,
      location: location ?? this.location,
      followersList: followersList ?? this.followersList,
      followerCount: followerCount ?? this.followerCount,
      createdAt: createdAt ?? this.createdAt,
      logoUrl: logoUrl ?? this.logoUrl,
      jobPostings: jobPostings ?? this.jobPostings,
      updates: updates ?? this.updates,
      isLoading: isLoading ?? this.isLoading,
      hasProfile: hasProfile ?? this.hasProfile,
      adminUserId: adminUserId ?? this.adminUserId,
      error: error ?? this.error,
    );
  }
}

class CompanyProfileNotifier extends StateNotifier<ComProfileState> {
  final CompanyRemoteDataSource _remoteDataSource;

  CompanyProfileNotifier({CompanyRemoteDataSource? remoteDataSource})
    : _remoteDataSource = remoteDataSource ?? CompanyRemoteDataSource(),
      super(ComProfileState());

  Future<void> loadProfile(String userId, String token) async {
    state = state.copyWith(
      isLoading: true,
      userId: userId,
      adminUserId: userId,
      error: null,
    );
    print('Loading profile for userId: $userId with token: $token');
    try {
      if (state.companyId == null) {
        state = state.copyWith(
          hasProfile: false,
          isLoading: false,
          error: 'No company ID available. Please create a profile first.',
        );
        print('No companyId available for userId: $userId');
        return;
      }

      final response = await _remoteDataSource.getCompanyProfile(
        state.companyId!,
        token,
      );
      print('loadProfile response: $response');

      if (response.isEmpty ||
          (response['company'] == null &&
              response['message']?.contains('not found') == true)) {
        state = state.copyWith(
          hasProfile: false,
          isLoading: false,
          error: 'Company profile not found. Please create a profile.',
        );
        print('Profile not found for companyId: ${state.companyId}');
        return;
      }

      final companyId = response['id']?.toString() ?? state.companyId;
      if (companyId == null) {
        throw Exception('Failed to retrieve company ID from load response');
      }

      final jobs = await _remoteDataSource.getAllJobs(companyId, token);
      final jobModels = jobs.map((job) => JobModel.fromJson(job)).toList();

      state = state.copyWith(
        companyId: companyId,
        companyName: response['name'] ?? '',
        description: response['description'] ?? '',
        about: response['about'] ?? '',
        industry: response['industry'] ?? '',
        website: response['website'] ?? '',
        organizationType: response['organization_type'] ?? 'Privately held',
        size: response['size'] ?? '2-10 employees',
        location: response['location'] ?? '',
        logoUrl: response['logo_url'] ?? '',
        createdAt:
            response['created_at'] != null
                ? DateTime.parse(response['created_at'])
                : null,
        followerCount: response['follower_count'] ?? 0,
        hasProfile: true,
        isLoading: false,
        jobPostings: jobModels,
      );
      print('Profile loaded successfully for companyId: $companyId');
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      print('Error in loadProfile: $e');
      rethrow;
    }
  }

  Future<void> retryLoadProfile(String token) async {
    if (state.userId.isNotEmpty) {
      await loadProfile(state.userId, token);
    }
  }

  Future<void> createComProfile({
    required String userId,
    required String name,
    String? industry,
    String? description,
    String? about,
    String? website,
    String? organizationType,
    String? size,
    String? location,
    String? logoFilePath,
    required String token,
  }) async {
    state = state.copyWith(
      isLoading: true,
      error: null,
      userId: userId,
      adminUserId: userId,
    );
    try {
      final companyData = {
        'name': name,
        'description': description ?? '',
        'about': about ?? '',
        'industry': industry ?? '',
        'website': website ?? '',
        'organization_type': organizationType ?? 'Privately held',
        'size': size ?? '2-10 employees',
        'location': location ?? '',
        'admin_user_id': userId,
        if (logoFilePath != null) 'logo_url': logoFilePath,
      };

      final response = await _remoteDataSource.createCompany(
        companyData,
        token,
      );
      print('createComProfile response: $response');

      final companyId =
          response['company'] != null
              ? response['company']['id']?.toString()
              : null;
      if (companyId == null) {
        throw Exception('Failed to retrieve company ID from creation response');
      }

      // Set state with creation data
      state = state.copyWith(
        companyId: companyId,
        companyName: response['company']['name'] ?? name,
        industry: response['company']['industry'] ?? industry ?? '',
        description: response['company']['description'] ?? description ?? '',
        about: response['company']['about'] ?? about ?? '',
        website: response['company']['website'] ?? website ?? '',
        organizationType:
            response['company']['organization_type'] ??
            organizationType ??
            'Privately held',
        size: response['company']['size'] ?? size ?? '2-10 employees',
        location: response['company']['location'] ?? location ?? '',
        logoUrl: response['company']['logo_url'] ?? logoFilePath,
        hasProfile: true,
        isLoading: false,
        error: null,
      );
      print(
        'State after creation: hasProfile=${state.hasProfile}, companyId=${state.companyId}',
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      print('Error in createComProfile: $e');
      if (e.toString().contains('23503') ||
          e.toString().contains('foreign key')) {
        state = state.copyWith(
          error:
              'Invalid user ID. Please ensure your account is properly registered.',
        );
      } else if (e.toString().contains('Internal server Error')) {
        throw Exception(
          'Server error: Unable to create company profile. Please try again later.',
        );
      }
      rethrow;
    }
  }

  Future<void> updateComProfile({
    required String name,
    String? description,
    String? about,
    String? website,
    String? industry,
    String? organizationType,
    String? size,
    String? location,
    required String token,
    String? logoFilePath,
  }) async {
    if (state.companyId == null) {
      state = state.copyWith(
        isLoading: false,
        error:
            'No company ID available. Please create a company profile first.',
      );
      throw Exception(
        'No company ID available. Please create a company profile first.',
      );
    }

    state = state.copyWith(isLoading: true, error: null);
    try {
      const List<String> validSizes = [
        '1-10 employees',
        '11-50 employees',
        '51-200 employees',
        '201-500 employees',
        '501-1000 employees',
        '1001+ employees',
      ];
      final String validatedSize =
          validSizes.contains(size)
              ? size!
              : validSizes.contains(state.size)
              ? state.size
              : '201-500 employees';

      final companyData = {
        'name': name,
        'description': description ?? state.description,
        'about': about ?? state.about,
        'industry': industry ?? state.industry,
        'website': website ?? state.website,
        'organization_type': organizationType ?? state.organizationType,
        'size': validatedSize,
        'location': location ?? state.location,
        if (logoFilePath != null) 'logo_url': logoFilePath,
      };
      print('updateComProfile sending companyData: $companyData');

      final response = await _remoteDataSource.updateCompany(
        companyData,
        token,
        state.companyId!,
      );
      print('updateComProfile response: $response');

      state = state.copyWith(
        companyName: response['name'] ?? name,
        description:
            response['description'] ?? description ?? state.description,
        about: response['about'] ?? about ?? state.about,
        industry: response['industry'] ?? industry ?? state.industry,
        website: response['website'] ?? website ?? state.website,
        organizationType:
            response['organization_type'] ??
            organizationType ??
            state.organizationType,
        size: validatedSize,
        location: response['location'] ?? location ?? state.location,
        logoUrl: response['logo_url'] ?? logoFilePath ?? state.logoUrl,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      print('Error in updateComProfile: $e');
      rethrow;
    }
  }

  Future<JobModel> postJob({
    required String title,
    required String description,
    required String location,
    required String employmentType,
    required String workplaceType,
    required String experienceLevel,
    required String industry,
    required double salary,
    required DateTime expiresAt,
    required String token,
  }) async {
    try {
      if (state.companyId == null || state.companyId!.isEmpty) {
        throw Exception(
          'Company ID is missing. Please create a company profile first.',
        );
      }
      print('Current state.companyId: ${state.companyId}');
      print('Posting job with companyId: ${state.companyId}');
      final jobData = {
        'title': title,
        'description': description,
        'location': location,
        'company_id': state.companyId,
        'employment_type': employmentType,
        'workplace_type': workplaceType,
        'experience_level': experienceLevel,
        'industry': industry,
        'salary': salary,
        'expires_at': DateFormat(
          "yyyy-MM-dd'T'HH:mm:ss'Z'",
        ).format(expiresAt.toUtc()),
      };
      final job = await JobRemoteDataSource.postJob(jobData, token);

      final newJob = JobModel.fromJson(job.toJson());
      final updatedJobPostings = [...state.jobPostings, newJob];

      final jobs = await _remoteDataSource.getAllJobs(state.companyId!, token);
      print('Fetched jobs after posting: $jobs');
      final jobModels =
          jobs.isNotEmpty
              ? jobs.map((job) => JobModel.fromJson(job)).toList()
              : updatedJobPostings;

      state = state.copyWith(
        jobPostings: jobModels,
        error:
            jobModels.isEmpty && updatedJobPostings.isNotEmpty
                ? 'Job posted successfully, but failed to fetch updated job list'
                : null,
      );
      print('Updated jobPostings: ${state.jobPostings}');
      return newJob;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      print('Error posting job: $e');
      if (e.toString().contains('500')) {
        throw Exception(
          'Server error. Please contact support or try again later.',
        );
      }
      rethrow;
    }
  }

  Future<void> postUpdate({
    required String title,
    required String content,
    String? mediaUrl,
    required String token,
  }) async {
    try {
      if (state.companyId == null || state.companyId!.isEmpty) {
        throw Exception(
          'Company ID is missing. Please create a company profile first.',
        );
      }
      state = state.copyWith(isLoading: true, error: null);
      final updateData = {
        'title': title,
        'content': content,
        if (mediaUrl != null) 'media_url': mediaUrl,
      };
      final response = await _remoteDataSource.postUpdates(
        state.companyId!,
        updateData,
        token,
      );
      final update = CompanyUpdateModel.fromJson(response);
      // Append the new update to the existing updates list
      final updatedUpdates = List<CompanyUpdateModel>.from(state.updates)
        ..add(update);
      state = state.copyWith(
        isLoading: false,
        error: null,
        updates: updatedUpdates, // Update the state with the new updates list
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }
}

final comProfileProvider =
    StateNotifierProvider<CompanyProfileNotifier, ComProfileState>((ref) {
      return CompanyProfileNotifier(
        remoteDataSource: CompanyRemoteDataSource(),
      );
    });
