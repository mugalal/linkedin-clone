import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:project/jobs_hiring/data/repositories/application_repository.dart';
import 'package:project/jobs_hiring/data/repositories/job_repository.dart';
import 'package:project/jobs_hiring/presentation/blocs/all_jobs/all_jobs_bloc.dart';
import 'package:project/jobs_hiring/presentation/blocs/all_jobs/all_jobs_event.dart';
import 'package:project/jobs_hiring/presentation/blocs/all_jobs/all_jobs_state.dart';
import 'package:project/jobs_hiring/presentation/blocs/application_status/application_status_bloc.dart';
import 'package:project/jobs_hiring/presentation/blocs/job_application/job_application_bloc.dart';
import 'package:project/jobs_hiring/presentation/blocs/saved_jobs/saved_jobs_bloc.dart';
import 'package:project/jobs_hiring/presentation/blocs/saved_jobs/saved_jobs_event.dart';
import 'package:project/jobs_hiring/presentation/widgets/job_filter_dialog.dart';
import 'package:project/jobs_hiring/presentation/widgets/job_post_card.dart';

class AllJobsPage extends StatelessWidget {
  final String token; // Add token parameter

  const AllJobsPage({super.key, required this.token});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create:
              (context) => AllJobsBloc(context.read<JobRepository>())
                ..add(FetchAllJobs(token)), // Dispatch initial event with token
        ),
        BlocProvider(
          create:
              (context) => SavedJobsBloc(
                context.read<JobRepository>(),
              )..add(LoadSavedJobs(token)), // Dispatch initial event with token
        ),
        BlocProvider(
          create:
              (context) =>
                  JobApplicationsBloc(context.read<ApplicationRepository>()),
        ),
        BlocProvider(
          create:
              (context) =>
                  ApplicationStatusBloc(context.read<ApplicationRepository>()),
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
          title: const Text('All Jobs'),
          actions: [
            IconButton(
              icon: const Icon(Icons.filter_list),
              onPressed: () {
                final state = context.read<AllJobsBloc>().state;
                if (state is AllJobsLoaded) {
                  showDialog(
                    context: context,
                    builder:
                        (context) => JobFilterDialog(
                          initialLocation: state.filters?['location'],
                          initialEmploymentType:
                              state.filters?['employment_type'],
                          initialWorkplaceType:
                              state.filters?['workplace_type'],
                          initialExperienceLevel:
                              state.filters?['experience_level'],
                          initialSalaryMin:
                              state.filters?['salary_min'] != null
                                  ? double.tryParse(
                                    state.filters!['salary_min']!,
                                  )
                                  : null,
                          initialSalaryMax:
                              state.filters?['salary_max'] != null
                                  ? double.tryParse(
                                    state.filters!['salary_max']!,
                                  )
                                  : null,
                          initialIndustry: state.filters?['industry'],
                          onApply: (
                            location,
                            employmentType,
                            workplaceType,
                            experienceLevel,
                            salaryMin,
                            salaryMax,
                            industry,
                          ) {
                            final filters = <String, String>{};
                            if (location != null && location.isNotEmpty) {
                              filters['location'] = location;
                            }
                            if (employmentType != null &&
                                employmentType.isNotEmpty) {
                              filters['employment_type'] = employmentType;
                            }
                            if (workplaceType != null &&
                                workplaceType.isNotEmpty) {
                              filters['workplace_type'] = workplaceType;
                            }
                            if (experienceLevel != null &&
                                experienceLevel.isNotEmpty) {
                              filters['experience_level'] = experienceLevel;
                            }
                            if (salaryMin != null) {
                              filters['salary_min'] = salaryMin.toString();
                            }
                            if (salaryMax != null) {
                              filters['salary_max'] = salaryMax.toString();
                            }
                            if (industry != null && industry.isNotEmpty) {
                              filters['industry'] = industry;
                            }
                            context.read<AllJobsBloc>().add(
                              ApplyFilters(filters, token),
                            ); // Pass token
                          },
                        ),
                  );
                }
              },
            ),
          ],
        ),
        body: BlocBuilder<AllJobsBloc, AllJobsState>(
          builder: (context, state) {
            return Column(
              children: [
                // Display Current Filters
                if (state is AllJobsLoaded &&
                    state.filters != null &&
                    state.filters!.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Wrap(
                      spacing: 8.0,
                      children: [
                        ...state.filters!.entries.map((entry) {
                          final displayKey =
                              entry.key.replaceAll('_', ' ').capitalize();
                          return Chip(
                            label: Text('$displayKey: ${entry.value}'),
                            onDeleted: () {
                              final updatedFilters = Map<String, String>.from(
                                state.filters!,
                              )..remove(entry.key);
                              context.read<AllJobsBloc>().add(
                                ApplyFilters(updatedFilters, token),
                              ); // Pass token
                            },
                          );
                        }),
                        TextButton(
                          onPressed: () {
                            context.read<AllJobsBloc>().add(
                              ClearFilters(token),
                            ); // Pass token
                          },
                          child: const Text('Clear All'),
                        ),
                      ],
                    ),
                  ),
                ],
                // Job List
                Expanded(
                  child:
                      state is AllJobsLoading
                          ? const Center(child: CircularProgressIndicator())
                          : state is AllJobsLoaded
                          ? state.jobs.isEmpty
                              ? const Center(
                                child: Text('No jobs match your filters'),
                              )
                              : ListView.builder(
                                itemCount: state.jobs.length,
                                itemBuilder: (context, index) {
                                  final job = state.jobs[index];
                                  return JobCard(job: job, token: token);
                                },
                              )
                          : state is AllJobsError
                          ? Center(child: Text(state.message))
                          : Container(),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// Extension to capitalize the first letter of a string
extension StringExtension on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${substring(1)}";
  }
}
