import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:project/jobs_hiring/data/models/job_model.dart';
import 'package:project/jobs_hiring/presentation/blocs/job_application/job_application_bloc.dart';
import 'package:project/jobs_hiring/presentation/blocs/job_application/job_application_event.dart'
    as jobAppEvent;
import 'package:project/jobs_hiring/presentation/blocs/job_application/job_application_state.dart';
import 'package:project/jobs_hiring/presentation/blocs/job_details/job_details_bloc.dart';
import 'package:project/jobs_hiring/presentation/blocs/job_details/job_details_event.dart'
    as jobDetailsEvent;
import 'package:project/jobs_hiring/presentation/blocs/job_details/job_details_state.dart';
import 'package:project/main.dart'; // For jobDetailsBlocProvider and jobApplicationsBlocProvider

class JobDetailsPage extends ConsumerWidget {
  final String? jobId; // Allow null for safety
  final String? token; // Allow null for safety

  const JobDetailsPage({super.key, this.jobId, this.token});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (jobId == null || token == null) {
      return Scaffold(
        body: Center(
          child: Text(
            'Invalid job ID or token',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
              fontFamily: 'Roboto',
            ),
          ),
        ),
      );
    }

    final jobDetailsBloc = ref.read(jobDetailsBlocProvider(jobId!));
    final jobApplicationsBloc = ref.read(jobApplicationsBlocProvider);

    return MultiBlocProvider(
      providers: [
        BlocProvider.value(
          value:
              jobDetailsBloc
                ..add(jobDetailsEvent.FetchJobDetails(jobId!, token!)),
        ),
        BlocProvider.value(
          value:
              jobApplicationsBloc
                ..add(jobAppEvent.FetchJobApplicationStatus(jobId!, token!)),
        ),
      ],
      child: BlocListener<JobDetailsBloc, JobDetailsState>(
        listener: (context, state) {
          if (state is JobApplicationSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  state.message,
                  style: const TextStyle(fontFamily: 'Roboto'),
                ),
                backgroundColor: Colors.green,
              ),
            );
            context.read<JobApplicationsBloc>().add(
              jobAppEvent.FetchJobApplicationStatus(jobId!, token!),
            );
          } else if (state is JobDetailsError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  state.message,
                  style: const TextStyle(fontFamily: 'Roboto'),
                ),
                backgroundColor: Colors.red,
              ),
            );
            if (state.message.contains('Unauthorized')) {
              Navigator.pushReplacementNamed(context, '/login');
            }
          }
        },
        child: Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 1,
            title: BlocBuilder<JobDetailsBloc, JobDetailsState>(
              builder: (context, state) {
                if (state is JobDetailsLoaded) {
                  return Text(
                    state.job.title ?? 'Untitled Job',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                      fontFamily: 'Roboto',
                    ),
                  );
                }
                return const Text(
                  'Loading...',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                    fontFamily: 'Roboto',
                  ),
                );
              },
            ),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.black87),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: BlocBuilder<JobDetailsBloc, JobDetailsState>(
            builder: (context, state) {
              if (state is JobDetailsLoading) {
                return const Center(child: CircularProgressIndicator());
              } else if (state is JobDetailsLoaded) {
                final job = state.job;
                return SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Section
                      Container(
                        color: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 20,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Company Logo Placeholder
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: Colors.grey[200],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.business,
                                size: 40,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    job.title ?? 'Untitled Job',
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                      fontFamily: 'Roboto',
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  if (job.companyName != null)
                                    Text(
                                      job.companyName!,
                                      style: TextStyle(
                                        fontSize: 18,
                                        color: Colors.grey[700],
                                        fontFamily: 'Roboto',
                                      ),
                                    ),
                                  const SizedBox(height: 4),
                                  Text(
                                    job.location ?? 'Unknown Location',
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.grey[600],
                                      fontFamily: 'Roboto',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Apply Button Section
                      Container(
                        color: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: BlocBuilder<
                          JobApplicationsBloc,
                          JobApplicationsState
                        >(
                          builder: (context, state) {
                            bool canApply =
                                state is JobApplicationsError ||
                                (state is JobApplicationStatusLoaded &&
                                    (state.status ?? 'Not applied') ==
                                        'Not applied');
                            return Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor:
                                          canApply
                                              ? const Color(0xFF0A66C2)
                                              : Colors.grey[400],
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(24),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 32,
                                        vertical: 12,
                                      ),
                                      elevation: 2,
                                      shadowColor: Colors.black26,
                                    ),
                                    onPressed:
                                        canApply
                                            ? () {
                                              context
                                                  .read<JobDetailsBloc>()
                                                  .add(
                                                    jobDetailsEvent.ApplyForJob(
                                                      jobId!,
                                                      token!,
                                                    ),
                                                  );
                                            }
                                            : null,
                                    child: const Text(
                                      'Apply Now',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        fontFamily: 'Roboto',
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                IconButton(
                                  icon: const Icon(
                                    Icons.bookmark_border,
                                    color: Color(0xFF0A66C2),
                                    size: 28,
                                  ),
                                  onPressed: () {
                                    // Add save job functionality if needed
                                  },
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                      // Divider
                      Container(height: 8, color: Colors.grey[100]),
                      // Details Section
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 20,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Job Details',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                                fontFamily: 'Roboto',
                              ),
                            ),
                            const SizedBox(height: 16),
                            _buildDetailRow(
                              icon: Icons.work,
                              label: 'Employment Type',
                              value: job.employmentType ?? 'Not specified',
                            ),
                            const SizedBox(height: 12),
                            _buildDetailRow(
                              icon: Icons.access_time,
                              label: 'Posted On',
                              value:
                                  job.createdAt != null
                                      ? '${job.createdAt!.day}/${job.createdAt!.month}/${job.createdAt!.year}'
                                      : 'Unknown Date',
                            ),
                            const SizedBox(height: 12),
                            _buildDetailRow(
                              icon: Icons.location_on,
                              label: 'Location',
                              value: job.location ?? 'Unknown Location',
                            ),
                          ],
                        ),
                      ),
                      // Divider
                      Container(height: 8, color: Colors.grey[100]),
                      // Application Status Section
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 20,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Application Status',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                                fontFamily: 'Roboto',
                              ),
                            ),
                            const SizedBox(height: 12),
                            BlocBuilder<
                              JobApplicationsBloc,
                              JobApplicationsState
                            >(
                              builder: (context, state) {
                                if (state is JobApplicationStatusLoaded) {
                                  return Text(
                                    'Status: ${state.status ?? 'Unknown'}',
                                    style: TextStyle(
                                      fontSize: 16,
                                      color:
                                          (state.status ?? '').toLowerCase() ==
                                                  'pending'
                                              ? Colors.orange
                                              : (state.status ?? '')
                                                      .toLowerCase() ==
                                                  'accepted'
                                              ? Colors.green
                                              : Colors.red,
                                      fontFamily: 'Roboto',
                                    ),
                                  );
                                } else if (state is JobApplicationsLoading) {
                                  return const CircularProgressIndicator();
                                } else if (state is JobApplicationsError) {
                                  return Text(
                                    'Not applied',
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.grey[600],
                                      fontFamily: 'Roboto',
                                    ),
                                  );
                                }
                                return const CircularProgressIndicator();
                              },
                            ),
                          ],
                        ),
                      ),
                      // Divider
                      Container(height: 8, color: Colors.grey[100]),
                      // Description Section
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 20,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'About the Job',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                                fontFamily: 'Roboto',
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              job.description ?? 'No description available',
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.black87,
                                height: 1.5,
                                fontFamily: 'Roboto',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              } else if (state is JobDetailsError) {
                return Center(
                  child: Text(
                    'Error: ${state.message}',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                      fontFamily: 'Roboto',
                    ),
                  ),
                );
              }
              return const Center(child: CircularProgressIndicator());
            },
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Colors.grey[600], size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                  fontFamily: 'Roboto',
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.black87,
                  fontFamily: 'Roboto',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
