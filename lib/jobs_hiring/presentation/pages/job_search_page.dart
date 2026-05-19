import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:project/jobs_hiring/data/repositories/application_repository.dart';
import 'package:project/jobs_hiring/data/repositories/job_repository.dart';
import 'package:project/jobs_hiring/presentation/blocs/application_status/application_status_bloc.dart';
import 'package:project/jobs_hiring/presentation/blocs/job_application/job_application_bloc.dart';
import 'package:project/jobs_hiring/presentation/blocs/job_application/job_application_event.dart';
import 'package:project/jobs_hiring/presentation/blocs/job_search/job_search_bloc.dart';
import 'package:project/jobs_hiring/presentation/blocs/job_search/job_search_event.dart';
import 'package:project/jobs_hiring/presentation/blocs/job_search/job_search_state.dart';
import 'package:project/jobs_hiring/presentation/blocs/saved_jobs/saved_jobs_bloc.dart';
import 'package:project/jobs_hiring/presentation/blocs/saved_jobs/saved_jobs_event.dart';
import 'package:project/jobs_hiring/presentation/widgets/job_post_card.dart';

class JobSearchPage extends StatelessWidget {
  final String token; // Add token parameter

  const JobSearchPage({super.key, required this.token});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => JobSearchBloc(context.read<JobRepository>()),
        ),
        BlocProvider(
          create:
              (context) =>
                  SavedJobsBloc(context.read<JobRepository>())
                    ..add(LoadSavedJobs(token)), // Dispatch initial event
        ),
        BlocProvider(
          create:
              (context) => JobApplicationsBloc(
                context.read<ApplicationRepository>(),
              )..add(FetchUserApplications(token)), // Dispatch initial event
        ),
        BlocProvider(
          create:
              (context) =>
                  ApplicationStatusBloc(context.read<ApplicationRepository>()),
        ),
      ],
      child: Scaffold(
        appBar: AppBar(title: const Text('Search Jobs')),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: JobSearchContent(
            token: token,
          ), // Pass token to JobSearchContent
        ),
      ),
    );
  }
}

class JobSearchContent extends StatefulWidget {
  final String token; // Add token parameter

  const JobSearchContent({super.key, required this.token});

  @override
  State<JobSearchContent> createState() => _JobSearchContentState();
}

class _JobSearchContentState extends State<JobSearchContent> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Search Bar
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search jobs by query...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                ),
                onSubmitted: (value) {
                  if (value.trim().isNotEmpty) {
                    context.read<JobSearchBloc>().add(
                      SearchJobs(value.trim(), widget.token),
                    ); // Pass token
                  }
                },
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () {
                _searchController.clear();
                context.read<JobSearchBloc>().add(
                  const SearchJobs('', ''),
                ); // Clear search
              },
            ),
          ],
        ),
        const SizedBox(height: 16),
        // Search Results
        Expanded(
          child: BlocBuilder<JobSearchBloc, JobSearchState>(
            builder: (context, state) {
              if (state is JobSearchInitial) {
                return const Center(
                  child: Text('Enter a query to search for jobs'),
                );
              } else if (state is JobSearchLoading) {
                return const Center(child: CircularProgressIndicator());
              } else if (state is JobSearchLoaded) {
                if (state.jobs.isEmpty) {
                  return Center(
                    child: Text('No jobs found for "${state.query}"'),
                  );
                }
                return ListView.builder(
                  itemCount: state.jobs.length,
                  itemBuilder: (context, index) {
                    final job = state.jobs[index];
                    return JobCard(job: job, token: '');
                  },
                );
              } else if (state is JobSearchError) {
                return Center(child: Text(state.message));
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      ],
    );
  }
}
