import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:project/jobs_hiring/data/repositories/application_repository.dart';
import 'package:project/jobs_hiring/presentation/blocs/job_application/job_application_bloc.dart';
import 'package:project/jobs_hiring/presentation/blocs/job_application/job_application_event.dart';
import 'package:project/jobs_hiring/presentation/blocs/job_application/job_application_state.dart';

class JobApplicationsPage extends StatelessWidget {
  final String jobId;
  final String jobTitle;
  final String token; // Add token parameter

  const JobApplicationsPage({
    super.key,
    required this.jobId,
    required this.jobTitle,
    required this.token,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create:
          (context) => JobApplicationsBloc(
            context.read<ApplicationRepository>(),
          )..add(FetchJobApplications(jobId, token)), // Pass jobId and token
      child: BlocListener<JobApplicationsBloc, JobApplicationsState>(
        listener: (context, state) {
          if (state is JobApplicationsError &&
              state.message.contains('Unauthorized')) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Session expired. Please log in again.'),
              ),
            );
            Navigator.pushReplacementNamed(context, '/login');
          }
        },
        child: Scaffold(
          appBar: AppBar(title: Text('Applications for $jobTitle')),
          body: RefreshIndicator(
            onRefresh: () async {
              context.read<JobApplicationsBloc>().add(
                FetchJobApplications(jobId, token),
              );
            },
            child: BlocBuilder<JobApplicationsBloc, JobApplicationsState>(
              builder: (context, state) {
                if (state is JobApplicationsLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is JobApplicationsLoaded) {
                  if (state.applications.isEmpty) {
                    return const Center(child: Text('No applications yet.'));
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.all(16.0),
                    itemCount: state.applications.length,
                    itemBuilder: (context, index) {
                      final application = state.applications[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 8.0),
                        child: ListTile(
                          title: Text(
                            application.applicantName ??
                                'Applicant ID: ${application.applicantId}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (application.applicantName != null)
                                Text(
                                  'Applicant ID: ${application.applicantId}',
                                ),
                              Text(
                                'Status: ${application.status}',
                                style: TextStyle(
                                  color:
                                      application.status == 'pending'
                                          ? Colors.orange
                                          : application.status == 'accepted'
                                          ? Colors.green
                                          : Colors.red,
                                ),
                              ),
                              Text(
                                'Applied At: ${application.appliedAt.toLocal().toString().split('.')[0]}',
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                } else if (state is JobApplicationsError) {
                  return Center(child: Text('Error: ${state.message}'));
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      ),
    );
  }
}
