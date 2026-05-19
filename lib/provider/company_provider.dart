import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:project/config/app_config.dart';
import 'package:project/core/api_services/company_remote_datasource.dart';
import 'package:project/jobs_hiring/data/models/job_model.dart';
import 'package:project/model/follower.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:logger/logger.dart';

// Define a CompanyUpdate class to represent the updates
class CompanyUpdate {
  final String id;
  final String companyId;
  final String title;
  final String content;
  final DateTime createdAt;
  final String? mediaUrl;

  CompanyUpdate({
    required this.id,
    required this.companyId,
    required this.title,
    required this.content,
    required this.createdAt,
    this.mediaUrl,
  });

  factory CompanyUpdate.fromJson(Map<String, dynamic> json) {
    return CompanyUpdate(
      id: json['id'] ?? '',
      companyId: json['company_id'] ?? '',
      title: json['title'] ?? '',
      content: json['content'] ?? '',
      createdAt:
          json['created_at'] != null
              ? DateTime.parse(json['created_at'])
              : DateTime.now(),
      mediaUrl: json['media_url'],
    );
  }
}

class CompanyViewState {
  final String companyId;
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
  final List<CompanyUpdate> companyUpdates;
  final bool isLoading;
  final bool hasProfile;
  final String? error;

  CompanyViewState({
    required this.companyId,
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
    this.companyUpdates = const [],
    this.isLoading = false,
    this.hasProfile = false,
    this.error,
  });

  CompanyViewState copyWith({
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
    List<CompanyUpdate>? companyUpdates,
    bool? isLoading,
    bool? hasProfile,
    String? error,
  }) {
    return CompanyViewState(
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
      companyUpdates: companyUpdates ?? this.companyUpdates,
      isLoading: isLoading ?? this.isLoading,
      hasProfile: hasProfile ?? this.hasProfile,
      error: error ?? this.error,
    );
  }
}

class CompanyViewNotifier extends StateNotifier<CompanyViewState> {
  final CompanyRemoteDataSource _remoteDataSource;
  final String baseUrl = AppConfig.apiUrl;
  final Logger _logger = Logger();

  CompanyViewNotifier({CompanyRemoteDataSource? remoteDataSource})
    : _remoteDataSource = remoteDataSource ?? CompanyRemoteDataSource(),
      super(CompanyViewState(companyId: ''));

  Future<Map<String, dynamic>> viewCompanyPage(
    String companyId,
    String token,
  ) async {
    if (companyId.isEmpty) {
      throw Exception('Company ID is required to view the company page.');
    }
    if (token.isEmpty) {
      throw Exception('Token is required to view the company page.');
    }

    _logger.i(
      'CompanyViewNotifier: Calling viewCompanyPage for companyId: $companyId',
    );
    final url = Uri.parse('$baseUrl/api/company/$companyId/view');
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({}),
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      _logger.i(
        'CompanyViewNotifier: Successfully logged view for companyId: $companyId',
      );
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      final errorJson = jsonDecode(response.body);
      _logger.e(
        'CompanyViewNotifier: Failed to view company page: ${errorJson['message'] ?? response.statusCode}',
      );
      throw Exception(
        'Failed to view company page: ${errorJson['message'] ?? response.statusCode}',
      );
    }
  }

  Future<void> fetchCompanyProfile(String companyId, String token) async {
    if (companyId.isEmpty) {
      state = state.copyWith(
        isLoading: false,
        error: 'Company ID is required to fetch the profile.',
      );
      _logger.e('CompanyViewNotifier: Company ID is empty');
      return;
    }
    if (token.isEmpty) {
      state = state.copyWith(
        isLoading: false,
        error: 'Token is required to fetch the profile.',
      );
      _logger.e('CompanyViewNotifier: Token is empty');
      return;
    }

    state = state.copyWith(isLoading: true, companyId: companyId, error: null);
    try {
      // Log the view using the viewCompanyPage endpoint
      await viewCompanyPage(companyId, token);

      // Fetch the company profile data
      _logger.i(
        'CompanyViewNotifier: Fetching company profile for companyId: $companyId',
      );
      final response = await _remoteDataSource.getCompanyProfile(
        companyId,
        token,
      );
      _logger.i(
        'CompanyViewNotifier: Raw response from getCompanyProfile: $response',
      );

      // Check if the response contains company data directly (flat structure)
      final companyData =
          response['company'] != null
              ? response['company'] as Map<String, dynamic>
              : response;
      if (companyData.isEmpty || companyData['id'] == null) {
        state = state.copyWith(
          hasProfile: false,
          isLoading: false,
          error: 'Company profile not found.',
        );
        _logger.w(
          'CompanyViewNotifier: Company profile not found for companyId: $companyId',
        );
        return;
      }

      _logger.i(
        'CompanyViewNotifier: Successfully parsed companyData: $companyData',
      );
      final fetchedCompanyId = companyData['id']?.toString() ?? companyId;

      // Fetch job postings (continue even if this fails)
      List<JobModel> jobModels = [];
      try {
        final jobs = await _remoteDataSource.getAllJobs(companyId, token);
        jobModels = jobs.map((job) => JobModel.fromJson(job)).toList();
      } catch (e) {
        _logger.w('CompanyViewNotifier: Failed to fetch job postings: $e');
      }

      // Fetch company updates (continue even if this fails)
      List<CompanyUpdate> updates = [];
      try {
        final updatesResponse = await http.get(
          Uri.parse('$baseUrl/api/company/$companyId/updates'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        );
        final updatesData =
            jsonDecode(updatesResponse.body) as Map<String, dynamic>;
        updates =
            (updatesData['updates'] as List<dynamic>? ?? [])
                .map((update) => CompanyUpdate.fromJson(update))
                .toList();
      } catch (e) {
        _logger.w('CompanyViewNotifier: Failed to fetch company updates: $e');
      }

      state = state.copyWith(
        companyId: fetchedCompanyId,
        companyName: companyData['name'] ?? '',
        description: companyData['description'] ?? '',
        about: companyData['about'] ?? '',
        industry: companyData['industry'] ?? '',
        website: companyData['website'] ?? '',
        organizationType: companyData['organization_type'] ?? 'Privately held',
        size: companyData['size'] ?? '2-10 employees',
        location: companyData['location'] ?? '',
        logoUrl: companyData['logo_url'] ?? '',
        createdAt:
            companyData['created_at'] != null
                ? DateTime.parse(companyData['created_at'])
                : null,
        followerCount: companyData['follower_count'] ?? 0,
        followersList:
            companyData['followers'] != null
                ? (companyData['followers'] as List<dynamic>)
                    .map((follower) => Follower.fromJson(follower))
                    .toList()
                : [],
        jobPostings: jobModels,
        companyUpdates: updates,
        hasProfile: true,
        isLoading: false,
      );
      _logger.i(
        'CompanyViewNotifier: Successfully fetched company profile for companyId: $fetchedCompanyId',
      );
      _logger.i(
        'CompanyViewNotifier: State updated, hasProfile: ${state.hasProfile}',
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      _logger.e('CompanyViewNotifier: Error fetching company profile: $e');
      rethrow;
    }
  }

  // Method to set or update the companyId manually if needed
  void setCompanyId(String companyId) {
    if (companyId.isNotEmpty) {
      state = state.copyWith(companyId: companyId);
      _logger.i('CompanyViewNotifier: Company ID set to: $companyId');
    } else {
      _logger.w('CompanyViewNotifier: Attempted to set empty companyId');
    }
  }
}

final companyViewProvider =
    StateNotifierProvider<CompanyViewNotifier, CompanyViewState>((ref) {
      return CompanyViewNotifier();
    });
