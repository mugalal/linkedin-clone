import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:project/jobs_hiring/data/repositories/job_repository.dart';
import 'package:project/jobs_hiring/presentation/blocs/employer_job_post/employer_job_post_event.dart';
import 'package:project/jobs_hiring/presentation/blocs/employer_job_post/employer_job_post_state.dart';

class EmployerJobsBloc extends Bloc<EmployerJobsEvent, EmployerJobsState> {
  final JobRepository repository;

  EmployerJobsBloc(this.repository) : super(EmployerJobsLoading()) {
    on<FetchEmployerJobs>((event, emit) async {
      emit(EmployerJobsLoading());
      try {
        final jobs = await repository.getAllPostedJobsByCompany(event.token);
        emit(EmployerJobsLoaded(jobs));
      } catch (e) {
        emit(EmployerJobsError(e.toString()));
      }
    });

    on<PostJob>((event, emit) async {
      emit(EmployerJobsLoading());
      try {
        final job = await repository.postJob(event.jobData, event.token);
        emit(JobPostedSuccess(job));
        // Refresh the list of employer jobs
        final jobs = await repository.getAllPostedJobsByCompany(event.token);
        emit(EmployerJobsLoaded(jobs));
      } catch (e) {
        emit(EmployerJobsError(e.toString()));
      }
    });
  }
}
