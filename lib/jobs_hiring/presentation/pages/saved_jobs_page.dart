import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:project/jobs_hiring/data/datasoucres/remote/application_remote_datasource.dart';
import 'package:project/jobs_hiring/data/datasoucres/remote/job_remote_datasource.dart';
import 'package:project/jobs_hiring/presentation/blocs/saved_jobs/saved_jobs_bloc.dart';
import 'package:project/jobs_hiring/presentation/blocs/saved_jobs/saved_jobs_event.dart';
import 'package:project/jobs_hiring/presentation/blocs/saved_jobs/saved_jobs_state.dart';
import 'package:project/jobs_hiring/data/models/job_model.dart';
import 'package:project/jobs_hiring/data/repositories/job_repository.dart';
import 'package:project/jobs_hiring/data/repositories/application_repository.dart';
import 'package:project/jobs_hiring/presentation/pages/job_details_page.dart';
import 'package:project/jobs_hiring/presentation/widgets/saved_job_card.dart'; // Import the new widget

class SavedJobsScreen extends StatelessWidget {
  final String token;

  const SavedJobsScreen({super.key, required this.token});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved Jobs'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          context.read<SavedJobsBloc>().add(LoadSavedJobs(token));
        },
        child: BlocProvider(
          create:
              (context) => SavedJobsBloc(
                JobRepositoryImpl(
                  JobRemoteDataSource(),
                  ApplicationRepositoryImpl(ApplicationRemoteDataSource()),
                ),
              )..add(LoadSavedJobs(token)),
          child: BlocBuilder<SavedJobsBloc, SavedJobsState>(
            builder: (context, state) {
              if (state is SavedJobsLoading) {
                return const Center(child: CircularProgressIndicator());
              } else if (state is SavedJobsLoaded) {
                final savedJobs = state.savedJobs;
                if (savedJobs.isEmpty) {
                  return const Center(child: Text('No saved jobs yet.'));
                }
                return ListView.builder(
                  itemCount: savedJobs.length,
                  itemBuilder: (context, index) {
                    final job = savedJobs[index];
                    return SavedJobCard(
                      key: ValueKey(job.id), // Unique key for each job
                      job: job,
                      token: token,
                      onUnsave: () {
                        context.read<SavedJobsBloc>().add(
                          UnsaveJob(job.id ?? '', token),
                        );
                      },
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (context) =>
                                    JobDetailsPage(jobId: job.id, token: token),
                          ),
                        );
                      },
                    );
                  },
                );
              } else if (state is SavedJobsError) {
                print(
                  'Error fetching saved jobs: ${state.message}',
                ); // Debug log
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Error: ${state.message}'),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          context.read<SavedJobsBloc>().add(
                            LoadSavedJobs(token),
                          );
                        },
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                );
              }
              return const Center(child: Text('Something went wrong.'));
            },
          ),
        ),
      ),
    );
  }
}
