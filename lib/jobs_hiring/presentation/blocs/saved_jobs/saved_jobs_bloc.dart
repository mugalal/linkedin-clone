import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:project/jobs_hiring/data/repositories/job_repository.dart';
import 'package:project/jobs_hiring/presentation/blocs/saved_jobs/saved_jobs_event.dart';
import 'package:project/jobs_hiring/presentation/blocs/saved_jobs/saved_jobs_state.dart';

class SavedJobsBloc extends Bloc<SavedJobsEvent, SavedJobsState> {
  final JobRepository repository;

  SavedJobsBloc(this.repository) : super(SavedJobsLoading()) {
    on<LoadSavedJobs>((event, emit) async {
      emit(SavedJobsLoading());
      try {
        final savedJobs = await repository.getSavedJobs(event.token);
        emit(SavedJobsLoaded(savedJobs));
      } catch (e) {
        emit(SavedJobsError(e.toString()));
      }
    });

    on<SaveJob>((event, emit) async {
      try {
        await repository.saveJob(event.jobId, event.token);
        final savedJobs = await repository.getSavedJobs(event.token);
        emit(SavedJobsLoaded(savedJobs));
      } catch (e) {
        emit(SavedJobsError(e.toString()));
      }
    });

    on<UnsaveJob>((event, emit) async {
      try {
        await repository.unsaveJob(event.jobId, event.token);
        final savedJobs = await repository.getSavedJobs(event.token);
        emit(SavedJobsLoaded(savedJobs));
      } catch (e) {
        emit(SavedJobsError(e.toString()));
      }
    });
  }
}
