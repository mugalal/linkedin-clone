import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:project/jobs_hiring/data/repositories/job_repository.dart';
import 'package:project/jobs_hiring/presentation/blocs/all_jobs/all_jobs_event.dart';
import 'package:project/jobs_hiring/presentation/blocs/all_jobs/all_jobs_state.dart';

class AllJobsBloc extends Bloc<AllJobsEvent, AllJobsState> {
  final JobRepository repository;

  AllJobsBloc(this.repository) : super(AllJobsLoading()) {
    on<FetchAllJobs>((event, emit) async {
      emit(AllJobsLoading());
      try {
        final jobs = await repository.fetchAllJobs(event.token);
        emit(AllJobsLoaded(jobs));
      } catch (e) {
        emit(AllJobsError(e.toString()));
      }
    });

    on<ApplyFilters>((event, emit) async {
      emit(AllJobsLoading());
      try {
        final jobs = await repository.filterJobs(event.filters, event.token);
        emit(AllJobsLoaded(jobs, filters: event.filters));
      } catch (e) {
        emit(AllJobsError(e.toString()));
      }
    });

    on<ClearFilters>((event, emit) async {
      emit(AllJobsLoading());
      try {
        final jobs = await repository.fetchAllJobs(event.token);
        emit(AllJobsLoaded(jobs));
      } catch (e) {
        emit(AllJobsError(e.toString()));
      }
    });
  }
}
