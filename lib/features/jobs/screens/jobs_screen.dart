import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:project/config/app_config.dart';
import 'package:project/core/services/auth_service.dart';
import 'package:project/jobs_hiring/data/models/job_model.dart';
import 'package:project/jobs_hiring/data/repositories/job_repository.dart';
import 'package:project/jobs_hiring/presentation/blocs/all_jobs/all_jobs_bloc.dart'
    as jobs_bloc;
import 'package:project/jobs_hiring/presentation/blocs/all_jobs/all_jobs_event.dart';
import 'package:project/jobs_hiring/presentation/blocs/all_jobs/all_jobs_state.dart';
import 'package:project/jobs_hiring/presentation/pages/job_details_page.dart';
import 'package:project/jobs_hiring/presentation/blocs/application_status/application_status_bloc.dart';
import 'package:project/jobs_hiring/presentation/blocs/saved_jobs/saved_jobs_bloc.dart';
import 'package:project/jobs_hiring/presentation/widgets/job_post_card.dart';
import 'package:project/main.dart' as main_providers;
import 'package:project/routes/app_routes.dart';

class JobsScreen extends ConsumerStatefulWidget {
  const JobsScreen(this.arg, {super.key});

  final String arg;

  @override
  ConsumerState<JobsScreen> createState() => _JobsScreenState();
}

class _JobsScreenState extends ConsumerState<JobsScreen> {
  String? token;
  bool _isLoading = true;
  final String baseUrl = AppConfig.apiUrl;

  @override
  void initState() {
    super.initState();
    _initializeToken();
  }

  Future<void> _initializeToken() async {
    try {
      final fetchedToken = await userSessionService.token;
      if (fetchedToken == null || fetchedToken.isEmpty) {
        if (mounted) {
          Navigator.pushReplacementNamed(context, AppRoutes.login);
        }
        return;
      }
      setState(() {
        token = fetchedToken;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to initialize session')),
        );
        Navigator.pushReplacementNamed(context, AppRoutes.login);
      }
    }
  }

  Future<void> applyForJob(String jobId, String token) async {
    try {
      final url = Uri.parse('$baseUrl/api/jobs/$jobId/apply');
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      if (response.statusCode != 200) {
        throw Exception('Failed to apply for job: ${response.body}');
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Successfully applied for the job!')),
        );
      }
    } catch (e) {
      if (mounted) {
        if (e.toString().contains('401') ||
            e.toString().contains('Invalid token')) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Session expired. Please login again'),
            ),
          );
          Navigator.pushReplacementNamed(context, AppRoutes.login);
        } else {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error: $e')));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading || token == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return BlocProvider(
      create: (context) {
        final repository = ref.read(main_providers.jobRepositoryProvider);
        return jobs_bloc.AllJobsBloc(repository)..add(FetchAllJobs(token!));
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Jobs'),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () {
                context.read<jobs_bloc.AllJobsBloc>().add(FetchAllJobs(token!));
              },
            ),
          ],
        ),
        body: BlocConsumer<jobs_bloc.AllJobsBloc, AllJobsState>(
          listener: (context, state) {
            if (state is AllJobsError) {
              if (state.message.contains('401') ||
                  state.message.contains('Invalid token')) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Session expired. Please login again'),
                  ),
                );
                Navigator.pushReplacementNamed(context, AppRoutes.login);
              }
            }
          },
          builder: (context, state) {
            if (state is AllJobsLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is AllJobsLoaded) {
              if (state.jobs.isEmpty) {
                return const Center(child: Text('No jobs available'));
              }
              return ListView.builder(
                padding: const EdgeInsets.all(8.0),
                itemCount: state.jobs.length,
                itemBuilder: (context, index) {
                  final job = state.jobs[index];
                  return InkWell(
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        AppRoutes.jobDetails,
                        arguments: {'jobId': job.id, 'token': token},
                      );
                    },
                    child: JobCard(
                      key: ValueKey(job.id),
                      job: job,
                      token: token!,
                    ),
                  );
                },
              );
            } else if (state is AllJobsError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Error: ${state.message}'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        context.read<jobs_bloc.AllJobsBloc>().add(
                          FetchAllJobs(token!),
                        );
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }
            return const Center(child: Text('Something went wrong'));
          },
        ),
      ),
    );
  }
}
