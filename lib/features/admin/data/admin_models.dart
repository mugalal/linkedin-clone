import 'package:json_annotation/json_annotation.dart';

part 'admin_models.g.dart';

// Report Model
@JsonSerializable()
class Report {
  final String reportId;
  final String contentId;
  final String reportedBy;
  final String contentType;
  final String status;

  Report({
    required this.reportId,
    required this.contentId,
    required this.reportedBy,
    required this.contentType,
    required this.status,
  });

  factory Report.fromJson(Map<String, dynamic> json) => _$ReportFromJson(json);
  Map<String, dynamic> toJson() => _$ReportToJson(this);
}

// Job Listing Model
@JsonSerializable()
class JobListing {
  final String id;

  @JsonKey(name: 'user_id')
  final String userId;

  @JsonKey(name: 'company_id')
  final String? companyId;

  @JsonKey(name: 'company_name')
  final String? companyName;

  final String title;
  final String description;
  final String? salary;
  final String? industry;
  final String location;

  @JsonKey(name: 'employment_type')
  final String employmentType;

  @JsonKey(name: 'workplace_type')
  final String workplaceType;

  @JsonKey(name: 'experience_level')
  final String experienceLevel;

  @JsonKey(name: 'posted_at')
  final String postedAt;

  @JsonKey(name: 'expires_at')
  final String expiresAt;

  final String? status;

  JobListing({
    required this.id,
    required this.userId,
    this.companyId,
    this.companyName,
    required this.title,
    required this.description,
    this.salary,
    this.industry,
    required this.location,
    required this.employmentType,
    required this.workplaceType,
    required this.experienceLevel,
    required this.postedAt,
    required this.expiresAt,
    this.status,
  });

  factory JobListing.fromJson(Map<String, dynamic> json) {
    // Add null checks for required fields
    if (json['id'] == null) throw Exception('JobListing: id cannot be null');
    if (json['user_id'] == null)
      throw Exception('JobListing: user_id cannot be null');
    if (json['title'] == null)
      throw Exception('JobListing: title cannot be null');
    if (json['description'] == null)
      throw Exception('JobListing: description cannot be null');
    if (json['location'] == null)
      throw Exception('JobListing: location cannot be null');
    if (json['employment_type'] == null)
      throw Exception('JobListing: employment_type cannot be null');
    if (json['workplace_type'] == null)
      throw Exception('JobListing: workplace_type cannot be null');
    if (json['experience_level'] == null)
      throw Exception('JobListing: experience_level cannot be null');
    if (json['posted_at'] == null)
      throw Exception('JobListing: posted_at cannot be null');
    if (json['expires_at'] == null)
      throw Exception('JobListing: expires_at cannot be null');

    return _$JobListingFromJson(json);
  }

  Map<String, dynamic> toJson() => _$JobListingToJson(this);
}

// Job Statistics Model
@JsonSerializable()
class JobStatistics {
  final int totalJobs;
  final int approvedJobs;
  final int pendingJobs;
  final int rejectedJobs;
  final int flaggedJobs;

  JobStatistics({
    required this.totalJobs,
    required this.approvedJobs,
    required this.pendingJobs,
    required this.rejectedJobs,
    required this.flaggedJobs,
  });

  factory JobStatistics.fromJson(Map<String, dynamic> json) =>
      _$JobStatisticsFromJson(json);
  Map<String, dynamic> toJson() => _$JobStatisticsToJson(this);
}

// User Statistics Model
@JsonSerializable()
class UserStatistics {
  final int totalUsers;
  final int activeUsers;
  final int suspendedUsers;

  UserStatistics({
    required this.totalUsers,
    required this.activeUsers,
    required this.suspendedUsers,
  });

  factory UserStatistics.fromJson(Map<String, dynamic> json) =>
      _$UserStatisticsFromJson(json);
  Map<String, dynamic> toJson() => _$UserStatisticsToJson(this);
}

// Platform Overview Analytics Model
@JsonSerializable()
class PlatformOverview {
  final int? newUsers;
  final int newJobListings;
  final int newPosts;

  PlatformOverview({
    this.newUsers,
    required this.newJobListings,
    required this.newPosts,
  });

  factory PlatformOverview.fromJson(Map<String, dynamic> json) {
    return PlatformOverview(
      newUsers: json['newUsers'] as int? ?? 0,
      newJobListings: json['newJobListings'] as int? ?? 0,
      newPosts: json['newPosts'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() => _$PlatformOverviewToJson(this);
}

// Most Reported Content Model
@JsonSerializable()
class MostReportedContent {
  final String contentId;
  final String type;
  final int reportCount;

  MostReportedContent({
    required this.contentId,
    required this.type,
    required this.reportCount,
  });

  factory MostReportedContent.fromJson(Map<String, dynamic> json) =>
      _$MostReportedContentFromJson(json);
  Map<String, dynamic> toJson() => _$MostReportedContentToJson(this);
}
