import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:project/jobs_hiring/data/repositories/application_repository.dart';
import 'package:project/jobs_hiring/presentation/blocs/job_application/job_application_event.dart';
import 'package:project/jobs_hiring/presentation/blocs/job_application/job_application_state.dart';

class JobApplicationsBloc
    extends Bloc<JobApplicationsEvent, JobApplicationsState> {
  final ApplicationRepository repository;

  JobApplicationsBloc(this.repository) : super(JobApplicationsLoading()) {
    on<FetchJobApplications>((event, emit) async {
      emit(JobApplicationsLoading());
      try {
        final applications = await repository.getApplicationsForJob(
          event.jobId,
          event.token,
        );
        emit(JobApplicationsLoaded(applications));
      } catch (e) {
        emit(JobApplicationsError(e.toString()));
      }
    });

    on<ApplyForJob>((event, emit) async {
      emit(JobApplicationsLoading());
      try {
        await repository.applyForJob(event.jobId, event.token);
        emit(JobApplicationSubmitted());
      } catch (e) {
        emit(JobApplicationFailed(e.toString()));
      }
    });

    on<FetchJobApplicationStatus>((event, emit) async {
      print(
        'Fetching application status for jobId: ${event.jobId}, token: ${event.token}',
      );
      emit(JobApplicationsLoading());
      try {
        final status = await repository.getJobApplicationStatus(
          event.jobId,
          event.token,
        );
        print(
          'Fetched Application Status: $status (Type: ${status.runtimeType})',
        );
        if (status == null) {
          print(
            'Warning: Application status is null, defaulting to "Not applied"',
          );
        }
        emit(JobApplicationStatusLoaded(status ?? 'Not applied'));
      } catch (e) {
        print('Error fetching application status: $e');
        emit(JobApplicationsError(e.toString()));
      }
    });

    on<FetchUserApplications>((event, emit) async {
      emit(JobApplicationsLoading());
      try {
        final applications = await repository.getUserApplications(event.token);
        emit(UserApplicationsLoaded(applications));
      } catch (e) {
        emit(JobApplicationsError(e.toString()));
      }
    });

    on<CancelJobApplication>((event, emit) async {
      emit(JobApplicationsLoading());
      try {
        await repository.cancelJobApplication(event.applicationId, event.token);
        emit(JobApplicationCancelled());
      } catch (e) {
        emit(JobApplicationsError(e.toString()));
      }
    });
  }
}
