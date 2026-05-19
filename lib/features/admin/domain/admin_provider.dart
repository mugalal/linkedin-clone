import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/admin_service.dart';
import '../data/admin_models.dart';

class AdminState {
  final List<Report> reports;
  final List<JobListing> jobs;
  final List<JobListing> flaggedJobs;
  final JobStatistics? jobStatistics;
  final UserStatistics? userStatistics;
  final PlatformOverview? platformOverview;
  final List<MostReportedContent> mostReportedContent;
  final bool isLoadingReports;
  final bool isLoadingJobs;
  final bool isLoadingFlaggedJobs;
  final bool isLoadingAnalytics;
  final bool isLoadingPlatformOverview;
  final String? error;

  AdminState({
    this.reports = const [],
    this.jobs = const [],
    this.flaggedJobs = const [],
    this.jobStatistics,
    this.userStatistics,
    this.platformOverview,
    this.mostReportedContent = const [],
    this.isLoadingReports = false,
    this.isLoadingJobs = false,
    this.isLoadingFlaggedJobs = false,
    this.isLoadingAnalytics = false,
    this.isLoadingPlatformOverview = false,
    this.error,
  });

  AdminState copyWith({
    List<Report>? reports,
    List<JobListing>? jobs,
    List<JobListing>? flaggedJobs,
    JobStatistics? jobStatistics,
    UserStatistics? userStatistics,
    PlatformOverview? platformOverview,
    List<MostReportedContent>? mostReportedContent,
    bool? isLoadingReports,
    bool? isLoadingJobs,
    bool? isLoadingFlaggedJobs,
    bool? isLoadingAnalytics,
    bool? isLoadingPlatformOverview,
    String? error,
  }) {
    return AdminState(
      reports: reports ?? this.reports,
      jobs: jobs ?? this.jobs,
      flaggedJobs: flaggedJobs ?? this.flaggedJobs,
      jobStatistics: jobStatistics ?? this.jobStatistics,
      userStatistics: userStatistics ?? this.userStatistics,
      platformOverview: platformOverview ?? this.platformOverview,
      mostReportedContent: mostReportedContent ?? this.mostReportedContent,
      isLoadingReports: isLoadingReports ?? this.isLoadingReports,
      isLoadingJobs: isLoadingJobs ?? this.isLoadingJobs,
      isLoadingFlaggedJobs: isLoadingFlaggedJobs ?? this.isLoadingFlaggedJobs,
      isLoadingAnalytics: isLoadingAnalytics ?? this.isLoadingAnalytics,
      isLoadingPlatformOverview:
          isLoadingPlatformOverview ?? this.isLoadingPlatformOverview,
      error: error ?? this.error,
    );
  }
}

class AdminNotifier extends StateNotifier<AdminState> {
  final AdminService _adminService;

  AdminNotifier(this._adminService) : super(AdminState());

  Future<void> fetchReports() async {
    try {
      state = state.copyWith(isLoadingReports: true, error: null);
      final reports = await _adminService.fetchReports();
      state = state.copyWith(reports: reports, isLoadingReports: false);
    } catch (e) {
      state = state.copyWith(isLoadingReports: false, error: e.toString());
    }
  }

  Future<void> resolveReport(String reportId) async {
    try {
      state = state.copyWith(isLoadingReports: true, error: null);
      await _adminService.resolveReport(reportId);
      final updatedReports =
          state.reports.map((report) {
            if (report.reportId == reportId) {
              return Report(
                reportId: report.reportId,
                contentId: report.contentId,
                reportedBy: report.reportedBy,
                contentType: report.contentType,
                status: 'resolved',
              );
            }
            return report;
          }).toList();
      state = state.copyWith(reports: updatedReports, isLoadingReports: false);
    } catch (e) {
      state = state.copyWith(isLoadingReports: false, error: e.toString());
    }
  }

  Future<void> deleteContent(String contentId, String contentType) async {
    try {
      state = state.copyWith(isLoadingReports: true, error: null);
      if (contentType == 'post') {
        await _adminService.deletePost(contentId);
      } else if (contentType == 'comment') {
        await _adminService.deleteComment(contentId);
      }
      final updatedReports =
          state.reports
              .where((report) => report.contentId != contentId)
              .toList();
      state = state.copyWith(reports: updatedReports, isLoadingReports: false);
    } catch (e) {
      state = state.copyWith(isLoadingReports: false, error: e.toString());
    }
  }

  Future<void> fetchJobs() async {
    try {
      state = state.copyWith(isLoadingJobs: true, error: null);
      final jobs = await _adminService.fetchJobs();
      state = state.copyWith(jobs: jobs, isLoadingJobs: false);
    } catch (e) {
      state = state.copyWith(isLoadingJobs: false, error: e.toString());
    }
  }

  Future<void> fetchFlaggedJobs() async {
    try {
      state = state.copyWith(isLoadingFlaggedJobs: true, error: null);
      final flaggedJobs = await _adminService.fetchFlaggedJobs();
      state = state.copyWith(
        flaggedJobs: flaggedJobs,
        isLoadingFlaggedJobs: false,
      );
    } catch (e) {
      state = state.copyWith(isLoadingFlaggedJobs: false, error: e.toString());
    }
  }

  Future<void> deleteJob(String jobId) async {
    try {
      state = state.copyWith(
        isLoadingJobs: true,
        isLoadingFlaggedJobs: true,
        error: null,
      );
      await _adminService.deleteJob(jobId);
      final updatedJobs = state.jobs.where((job) => job.id != jobId).toList();
      final updatedFlaggedJobs =
          state.flaggedJobs.where((job) => job.id != jobId).toList();
      state = state.copyWith(
        jobs: updatedJobs,
        flaggedJobs: updatedFlaggedJobs,
        isLoadingJobs: false,
        isLoadingFlaggedJobs: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoadingJobs: false,
        isLoadingFlaggedJobs: false,
        error: e.toString(),
      );
    }
  }

  Future<void> updateJobStatus(String jobId, String status) async {
    try {
      state = state.copyWith(
        isLoadingJobs: true,
        isLoadingFlaggedJobs: true,
        error: null,
      );
      await _adminService.updateJobStatus(jobId, status);
      final updatedJobs =
          state.jobs.map((job) {
            if (job.id == jobId) {
              return JobListing(
                id: job.id,
                userId: job.userId,
                companyId: job.companyId,
                companyName: job.companyName,
                title: job.title,
                description: job.description,
                salary: job.salary,
                industry: job.industry,
                location: job.location,
                employmentType: job.employmentType,
                workplaceType: job.workplaceType,
                experienceLevel: job.experienceLevel,
                postedAt: job.postedAt,
                expiresAt: job.expiresAt,
                status: status,
              );
            }
            return job;
          }).toList();
      final updatedFlaggedJobs =
          state.flaggedJobs.where((job) => job.id != jobId).toList();
      state = state.copyWith(
        jobs: updatedJobs,
        flaggedJobs: updatedFlaggedJobs,
        isLoadingJobs: false,
        isLoadingFlaggedJobs: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoadingJobs: false,
        isLoadingFlaggedJobs: false,
        error: e.toString(),
      );
    }
  }

  Future<void> fetchAnalytics() async {
    try {
      state = state.copyWith(isLoadingAnalytics: true, error: null);
      final jobStats = await _adminService.fetchJobStatistics();
      final userStats = await _adminService.fetchUserStatistics();
      final mostReported = await _adminService.fetchMostReportedContent();
      state = state.copyWith(
        jobStatistics: jobStats,
        userStatistics: userStats,
        mostReportedContent: mostReported,
        isLoadingAnalytics: false,
      );
    } catch (e) {
      state = state.copyWith(isLoadingAnalytics: false, error: e.toString());
    }
  }

  Future<void> fetchPlatformOverview(String timeRange) async {
    try {
      state = state.copyWith(isLoadingPlatformOverview: true, error: null);
      final overview = await _adminService.fetchPlatformOverview(timeRange);
      state = state.copyWith(
        platformOverview: overview,
        isLoadingPlatformOverview: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoadingPlatformOverview: false,
        error: e.toString(),
      );
    }
  }
}

final adminServiceProvider = Provider<AdminService>((ref) {
  return AdminService();
});

final adminProvider = StateNotifierProvider<AdminNotifier, AdminState>((ref) {
  final adminService = ref.watch(adminServiceProvider);
  return AdminNotifier(adminService);
});
