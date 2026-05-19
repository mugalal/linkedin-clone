import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:project/jobs_hiring/data/models/job_model.dart';
import 'package:project/jobs_hiring/presentation/blocs/application_status/application_status_bloc.dart';
import 'package:project/jobs_hiring/presentation/blocs/application_status/application_status_event.dart';
import 'package:project/jobs_hiring/presentation/blocs/application_status/application_status_state.dart';
import 'package:project/jobs_hiring/presentation/blocs/saved_jobs/saved_jobs_event.dart';
import 'package:project/jobs_hiring/presentation/blocs/saved_jobs/saved_jobs_state.dart';
import 'package:project/jobs_hiring/presentation/pages/job_details_page.dart';
import 'package:project/jobs_hiring/presentation/pages/saved_jobs_page.dart';
import 'package:project/main.dart';
import 'package:project/features/auth/domain/auth_provider.dart';

class JobCard extends ConsumerWidget {
  final JobModel job;
  final String token;

  const JobCard({super.key, required this.job, required this.token});

  Future<void> _applyForJob(
    BuildContext context,
    ApplicationStatusBloc bloc,
    WidgetRef ref,
  ) async {
    try {
      final authState = ref.read(authProvider);
      if (authState.user == null) {
        throw Exception('User not authenticated. Please log in.');
      }

      final user = authState.user!; // Safe due to prior null check
      // Extract fields to local variables to satisfy the analyzer
      final String firstName = user.firstName;
      final String lastName = user.lastName;
      final String email = user.email;
      final String applicantId = user.id;

      // Perform checks using local variables
      if (firstName.isEmpty || applicantId.isEmpty) {
        throw Exception(
          'User profile incomplete. Please update your profile with your first name.',
        );
      }

      // Validate job.id as a UUID
      final uuidRegex = RegExp(
        r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
      );
      print('Job ID to validate: ${job.id}'); // Log before validation
      if (!uuidRegex.hasMatch(job.id ?? '')) {
        print('Invalid job.id format: ${job.id}');
        throw Exception(
          'Invalid job ID format. Please try again with a valid job.',
        );
      }

      print('Applying for job with id: ${job.id}');
      await bloc.repository.applyForJob(
        job.id ?? '',
        token,
      ); // Only pass job.id and token
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Successfully applied for the job!')),
      );
      bloc.add(FetchApplicationStatus(job.id ?? '', token));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to apply for job: ${e.toString()}')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isMobile = MediaQuery.of(context).size.width < 600;
    final savedJobsBloc = ref.watch(savedJobsBlocProvider);
    final isSaved =
        savedJobsBloc.state is SavedJobsLoaded &&
        (savedJobsBloc.state as SavedJobsLoaded).savedJobs.any(
          (savedJob) => savedJob.id == job.id,
        );
    final applicationStatusBloc = ref.read(
      applicationStatusBlocProvider(job.id ?? ''),
    );

    return BlocProvider.value(
      value:
          applicationStatusBloc
            ..add(FetchApplicationStatus(job.id ?? '', token)),
      child: BlocListener<ApplicationStatusBloc, ApplicationStatusState>(
        listener: (context, state) {
          if (state is ApplicationStatusError &&
              state.message.contains('Unauthorized')) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Session expired. Please log in again.'),
              ),
            );
            Navigator.pushReplacementNamed(context, '/login');
          }
        },
        child: Card(
          margin: EdgeInsets.symmetric(
            vertical: isMobile ? 8 : 12,
            horizontal: isMobile ? 8 : 16,
          ),
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: BorderSide(color: Colors.grey.shade300),
          ),
          color: Colors.white,
          child: Padding(
            padding: EdgeInsets.all(isMobile ? 12 : 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  job.title ?? '',
                  style: TextStyle(
                    fontSize: isMobile ? 18 : 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                if (job.companyName != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    job.companyName!,
                    style: TextStyle(
                      color: Colors.grey[700],
                      fontSize: isMobile ? 14 : 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: isMobile ? 16 : 18,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            job.location ?? '',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: isMobile ? 12 : 14,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          size: isMobile ? 16 : 18,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          job.createdAt != null
                              ? _formatDate(job.createdAt ?? DateTime.now())
                              : 'Unknown',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: isMobile ? 12 : 14,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    if (job.workplaceType == 'on-site')
                      _buildWorkTypeChip('On-site', isMobile),
                    if (job.workplaceType == 'remote')
                      _buildWorkTypeChip('Remote', isMobile),
                    if (job.employmentType != null)
                      _buildWorkTypeChip(job.employmentType!, isMobile),
                    BlocBuilder<ApplicationStatusBloc, ApplicationStatusState>(
                      builder: (context, state) {
                        if (state is ApplicationStatusLoading) {
                          return _buildWorkTypeChip(
                            'Checking...',
                            isMobile,
                            backgroundColor: Colors.grey[300],
                          );
                        } else if (state is ApplicationStatusLoaded) {
                          return _buildWorkTypeChip(
                            'Applied (${state.status})',
                            isMobile,
                            backgroundColor:
                                state.status == 'pending'
                                    ? Colors.orange[100]
                                    : state.status == 'accepted'
                                    ? Colors.green[100]
                                    : Colors.red[100],
                          );
                        } else if (state is ApplicationStatusError) {
                          return _buildWorkTypeChip(
                            'Not applied',
                            isMobile,
                            backgroundColor: Colors.grey[100],
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: BlocBuilder<
                        ApplicationStatusBloc,
                        ApplicationStatusState
                      >(
                        builder: (context, state) {
                          return ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0A66C2),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              padding: EdgeInsets.symmetric(
                                vertical: isMobile ? 8 : 10,
                              ),
                            ),
                            onPressed: () {
                              HapticFeedback.mediumImpact();
                              if (state is ApplicationStatusLoaded &&
                                  state.status != 'not applied') {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (context) => JobDetailsPage(
                                          jobId: job.id,
                                          token: token,
                                        ),
                                  ),
                                );
                              } else {
                                _applyForJob(
                                  context,
                                  applicationStatusBloc,
                                  ref,
                                );
                              }
                            },
                            child: Text(
                              state is ApplicationStatusLoaded &&
                                      state.status != 'not applied'
                                  ? 'View Details'
                                  : 'Apply Now',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: isMobile ? 14 : 16,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Row(
                      children: [
                        IconButton(
                          icon: Icon(
                            isSaved ? Icons.bookmark : Icons.bookmark_border,
                            color:
                                isSaved
                                    ? const Color(0xFF0A66C2)
                                    : Colors.grey[600],
                            size: isMobile ? 24 : 28,
                          ),
                          onPressed: () {
                            HapticFeedback.lightImpact();
                            if (isSaved) {
                              savedJobsBloc.add(UnsaveJob(job.id ?? '', token));
                            } else {
                              savedJobsBloc.add(SaveJob(job.id ?? '', token));
                            }
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  isSaved ? 'Job unsaved' : 'Job saved',
                                ),
                                duration: const Duration(seconds: 1),
                              ),
                            );
                          },
                        ),
                        IconButton(
                          icon: Icon(
                            Icons.list,
                            color: Colors.grey[600],
                            size: isMobile ? 24 : 28,
                          ),
                          onPressed: () {
                            HapticFeedback.lightImpact();
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (context) => SavedJobsScreen(token: token),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWorkTypeChip(
    String label,
    bool isMobile, {
    Color? backgroundColor,
  }) {
    return Chip(
      label: Text(label),
      backgroundColor: backgroundColor ?? const Color(0xFFE7F3FF),
      labelPadding: EdgeInsets.symmetric(
        horizontal: isMobile ? 6 : 8,
        vertical: 2,
      ),
      labelStyle: TextStyle(
        fontSize: isMobile ? 10 : 12,
        color: const Color(0xFF0A66C2),
        fontWeight: FontWeight.w500,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFF0A66C2), width: 1),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date); // Example format
  }
}
