// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:project/jobs_hiring/data/datasoucres/remote/application_remote_datasource.dart';
// import 'package:project/jobs_hiring/data/datasoucres/remote/job_remote_datasource.dart';
// import 'package:project/jobs_hiring/data/repositories/application_repository.dart';
// import 'package:project/jobs_hiring/data/repositories/job_repository.dart';
// import 'package:project/jobs_hiring/presentation/blocs/employer_job_post/employer_job_post_bloc.dart';
// import 'package:project/jobs_hiring/presentation/blocs/employer_job_post/employer_job_post_event.dart';
// import 'package:project/jobs_hiring/presentation/blocs/employer_job_post/employer_job_post_state.dart';
// import 'package:project/jobs_hiring/presentation/pages/post_job_page.dart';
// import 'package:project/jobs_hiring/presentation/widgets/JobPostingCard.dart';
// import 'package:project/model/job_action.dart';

// class EmployerDashboardPage extends StatelessWidget {
//   final String token;

//   const EmployerDashboardPage({super.key, required this.token});

//   @override
//   Widget build(BuildContext context) {
//     return MultiBlocProvider(
//       providers: [
//         BlocProvider(
//           create: (context) => EmployerJobsBloc(
//             JobRepositoryImpl(
//               JobRemoteDataSource(),
//               ApplicationRepositoryImpl(
//                 ApplicationRemoteDataSource(),
//               ),
//             ),
//           )..add(FetchEmployerJobs(token)),
//         ),
//       ],
//       child: BlocListener<EmployerJobsBloc, EmployerJobsState>(
//         listener: (context, state) {
//           if (state is EmployerJobsError && state.message.contains('Unauthorized')) {
//             ScaffoldMessenger.of(context).showSnackBar(
//               const SnackBar(content: Text('Session expired. Please log in again.')),
//             );
//             Navigator.pushReplacementNamed(context, '/login');
//           } else if (state is JobDeletedSuccess) {
//             ScaffoldMessenger.of(context).showSnackBar(
//               const SnackBar(content: Text('Job deleted successfully')),
//             );
//             // Refresh the job list after deletion
//             context.read<EmployerJobsBloc>().add(FetchEmployerJobs(token));
//           }
//         },
//         child: Scaffold(
//           appBar: AppBar(
//             title: const Text('Employer Dashboard'),
//           ),
//           body: EmployerDashboardContent(token: token),
//           floatingActionButton: FloatingActionButton(
//             onPressed: () {
//               Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                   builder: (context) => PostJobPage(token: token, job: null),
//                 ),
//               ).then((_) {
//                 // Refresh jobs after returning from PostJobPage
//                 context.read<EmployerJobsBloc>().add(FetchEmployerJobs(token));
//               });
//             },
//             tooltip: 'Post a New Job',
//             child: const Icon(Icons.add),
//           ),
//         ),
//       ),
//     );
//   }
// }

// class EmployerDashboardContent extends StatelessWidget {
//   final String token;

//   const EmployerDashboardContent({super.key, required this.token});

//   @override
//   Widget build(BuildContext context) {
//     return RefreshIndicator(
//       onRefresh: () async {
//         context.read<EmployerJobsBloc>().add(FetchEmployerJobs(token));
//       },
//       child: BlocBuilder<EmployerJobsBloc, EmployerJobsState>(
//         builder: (context, state) {
//           if (state is EmployerJobsLoading) {
//             return const Center(child: CircularProgressIndicator());
//           } else if (state is EmployerJobsLoaded) {
//             if (state.jobs.isEmpty) {
//               return const Center(child: Text('No jobs posted yet.'));
//             }
//             return ListView.builder(
//               padding: const EdgeInsets.all(16.0),
//               itemCount: state.jobs.length,
//               itemBuilder: (context, index) {
//                 final job = state.jobs[index];
//                 return JobPostingCard(
//                   id: job.id,
//                   title: job.title,
//                   description: job.description,
//                   position: job.industry, // Maps to 'position' in JobPostingCard
//                   location: job.location,
//                   type: job.employmentType, // Maps to 'type' in JobPostingCard
//                   salary: (job.salaryMin != null && job.salaryMax != null)
//                       ? '\$${job.salaryMin} - \$${job.salaryMax}'
//                       : 'Not specified',
//                   skills: job.responsibilities?.join(', ') ?? '',
//                   experience: job.experienceLevel,
//                   qualifications: job.qualifications?.join(', ') ?? '',
//                   applicantsCount: job.applicantsCount ?? 0,
//                   isActive: job.isActive,
//                   companyName: job.companyName,
//                   postedAt: job.postedAt ?? DateTime.now(),
//                   onEdit: () {
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: (context) => PostJobPage(token: token, job: job),
//                       ),
//                     ).then((_) {
//                       context.read<EmployerJobsBloc>().add(FetchEmployerJobs(token));
//                     });
//                   },
//                   onDelete: () {
//                     context.read<EmployerJobsBloc>().add(DeleteJob(job.id, token));
//                   },
//                   onViewApplications: () {
//                     // Navigation is handled in JobActions
//                   },
// onToggleStatus: () {
//                     context.read<EmployerJobsBloc>().add(ToggleJobStatus(job.id, token));
//                   },
//                   jobActions: const JobActions(),
//                   token: token,
//                 );
//               },
//             );
//           } else if (state is EmployerJobsError) {
//             return Center(child: Text('Error: ${state.message}'));
//           }
//           return const SizedBox.shrink();
//         },
//       ),
//     );
//   }
// }
