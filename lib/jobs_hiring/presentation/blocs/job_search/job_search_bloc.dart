import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:project/jobs_hiring/data/repositories/job_repository.dart';
import 'package:project/jobs_hiring/presentation/blocs/job_search/job_search_event.dart';
import 'package:project/jobs_hiring/presentation/blocs/job_search/job_search_state.dart';

class JobSearchBloc extends Bloc<JobSearchEvent, JobSearchState> {
  final JobRepository repository;

  JobSearchBloc(this.repository) : super(JobSearchInitial()) {
    on<SearchJobs>((event, emit) async {
      emit(JobSearchLoading());
      try {
        final jobs = await repository.searchJobs(event.query, event.token);
        emit(JobSearchLoaded(jobs, event.query));
      } catch (e) {
        emit(JobSearchError(e.toString()));
      }
    });
  }
}
