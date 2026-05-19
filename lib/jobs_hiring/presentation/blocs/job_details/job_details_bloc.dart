import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:project/jobs_hiring/data/models/job_model.dart';
import 'package:project/jobs_hiring/data/repositories/application_repository.dart';
import 'package:project/jobs_hiring/data/repositories/job_repository.dart';
import 'package:project/jobs_hiring/presentation/blocs/job_details/job_details_event.dart';
import 'package:project/jobs_hiring/presentation/blocs/job_details/job_details_state.dart';

class JobDetailsBloc extends Bloc<JobDetailsEvent, JobDetailsState> {
  final JobRepository jobRepository;
  final ApplicationRepository applicationRepository;

  JobDetailsBloc(this.jobRepository, this.applicationRepository)
    : super(const JobDetailsInitial()) {
    on<FetchJobDetails>(_onFetchJobDetails);
    on<ApplyForJob>(_onApplyForJob);
  }

  Future<void> _onFetchJobDetails(
    FetchJobDetails event,
    Emitter<JobDetailsState> emit,
  ) async {
    print(
      'Fetching job details for jobId: ${event.jobId}, token: ${event.token}',
    );
    emit(const JobDetailsLoading());
    try {
      final job = await jobRepository.getJobById(event.jobId, event.token);
      print(
        'Fetched Job: title=${job.title}, location=${job.location}, description=${job.description}, '
        'employmentType=${job.employmentType}, companyName=${job.companyName}, createdAt=${job.createdAt}',
      );
      if (job.title == null) print('Warning: Job title is null');
      emit(JobDetailsLoaded(job));
    } catch (e) {
      print('Error fetching job details: $e');
      emit(JobDetailsError(_parseError(e)));
    }
  }

  Future<void> _onApplyForJob(
    ApplyForJob event,
    Emitter<JobDetailsState> emit,
  ) async {
    print('Applying for job with jobId: ${event.jobId}, token: ${event.token}');
    emit(const JobDetailsLoading());
    try {
      await applicationRepository.applyForJob(event.jobId, event.token);
      final job = await jobRepository.getJobById(event.jobId, event.token);
      print(
        'After Apply - Fetched Job: title=${job.title}, location=${job.location}, description=${job.description}, '
        'employmentType=${job.employmentType}, companyName=${job.companyName}, createdAt=${job.createdAt}',
      );
      if (job.title == null) print('Warning: Job title is null after apply');
      emit(JobDetailsLoaded(job));
      emit(const JobApplicationSuccess('Successfully applied for the job!'));
    } catch (e) {
      print('Error applying for job: $e');
      emit(JobDetailsError(_parseError(e)));
    }
  }

  String _parseError(dynamic e) {
    final errorString = e.toString();
    if (errorString.contains('401')) {
      return 'Unauthorized: Invalid or expired token. Please log in again.';
    } else if (errorString.contains('404')) {
      return 'Job not found.';
    } else if (errorString.contains('409')) {
      return 'You have already applied for this job.';
    } else {
      return 'An error occurred: $errorString';
    }
  }
}
