// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Report _$ReportFromJson(Map<String, dynamic> json) => Report(
  reportId: json['reportId'] as String,
  contentId: json['contentId'] as String,
  reportedBy: json['reportedBy'] as String,
  contentType: json['contentType'] as String,
  status: json['status'] as String,
);

Map<String, dynamic> _$ReportToJson(Report instance) => <String, dynamic>{
  'reportId': instance.reportId,
  'contentId': instance.contentId,
  'reportedBy': instance.reportedBy,
  'contentType': instance.contentType,
  'status': instance.status,
};

JobListing _$JobListingFromJson(Map<String, dynamic> json) => JobListing(
  id: json['id'] as String,
  userId: json['user_id'] as String,
  companyId: json['company_id'] as String?,
  companyName: json['company_name'] as String?,
  title: json['title'] as String,
  description: json['description'] as String,
  salary: json['salary'] as String?,
  industry: json['industry'] as String?,
  location: json['location'] as String,
  employmentType: json['employment_type'] as String,
  workplaceType: json['workplace_type'] as String,
  experienceLevel: json['experience_level'] as String,
  postedAt: json['posted_at'] as String,
  expiresAt: json['expires_at'] as String,
  status: json['status'] as String?,
);

Map<String, dynamic> _$JobListingToJson(JobListing instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'company_id': instance.companyId,
      'company_name': instance.companyName,
      'title': instance.title,
      'description': instance.description,
      'salary': instance.salary,
      'industry': instance.industry,
      'location': instance.location,
      'employment_type': instance.employmentType,
      'workplace_type': instance.workplaceType,
      'experience_level': instance.experienceLevel,
      'posted_at': instance.postedAt,
      'expires_at': instance.expiresAt,
      'status': instance.status,
    };

JobStatistics _$JobStatisticsFromJson(Map<String, dynamic> json) =>
    JobStatistics(
      totalJobs: (json['totalJobs'] as num).toInt(),
      approvedJobs: (json['approvedJobs'] as num).toInt(),
      pendingJobs: (json['pendingJobs'] as num).toInt(),
      rejectedJobs: (json['rejectedJobs'] as num).toInt(),
      flaggedJobs: (json['flaggedJobs'] as num).toInt(),
    );

Map<String, dynamic> _$JobStatisticsToJson(JobStatistics instance) =>
    <String, dynamic>{
      'totalJobs': instance.totalJobs,
      'approvedJobs': instance.approvedJobs,
      'pendingJobs': instance.pendingJobs,
      'rejectedJobs': instance.rejectedJobs,
      'flaggedJobs': instance.flaggedJobs,
    };

UserStatistics _$UserStatisticsFromJson(Map<String, dynamic> json) =>
    UserStatistics(
      totalUsers: (json['totalUsers'] as num).toInt(),
      activeUsers: (json['activeUsers'] as num).toInt(),
      suspendedUsers: (json['suspendedUsers'] as num).toInt(),
    );

Map<String, dynamic> _$UserStatisticsToJson(UserStatistics instance) =>
    <String, dynamic>{
      'totalUsers': instance.totalUsers,
      'activeUsers': instance.activeUsers,
      'suspendedUsers': instance.suspendedUsers,
    };

PlatformOverview _$PlatformOverviewFromJson(Map<String, dynamic> json) =>
    PlatformOverview(
      newUsers: (json['newUsers'] as num?)?.toInt(),
      newJobListings: (json['newJobListings'] as num).toInt(),
      newPosts: (json['newPosts'] as num).toInt(),
    );

Map<String, dynamic> _$PlatformOverviewToJson(PlatformOverview instance) =>
    <String, dynamic>{
      'newUsers': instance.newUsers,
      'newJobListings': instance.newJobListings,
      'newPosts': instance.newPosts,
    };

MostReportedContent _$MostReportedContentFromJson(Map<String, dynamic> json) =>
    MostReportedContent(
      contentId: json['contentId'] as String,
      type: json['type'] as String,
      reportCount: (json['reportCount'] as num).toInt(),
    );

Map<String, dynamic> _$MostReportedContentToJson(
  MostReportedContent instance,
) => <String, dynamic>{
  'contentId': instance.contentId,
  'type': instance.type,
  'reportCount': instance.reportCount,
};
