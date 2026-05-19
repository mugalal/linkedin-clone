import 'package:equatable/equatable.dart';
import 'package:project/jobs_hiring/data/models/job_model.dart';

abstract class SavedJobsState extends Equatable {
  const SavedJobsState();

  @override
  List<Object?> get props => [];
}

class SavedJobsLoading extends SavedJobsState {
  // final List<SavedJobsLoading> savedJobs;
  // const SavedJobsLoading(this.savedJobs);
  // @override
  // List<Object?> get props => [savedJobs];
}

class SavedJobsLoaded extends SavedJobsState {
  final List<JobModel>
  savedJobs; // Changed from List<SavedJobModel> to List<JobModel>

  const SavedJobsLoaded(this.savedJobs);

  @override
  List<Object?> get props => [savedJobs];
}

class SavedJobsError extends SavedJobsState {
  final String message;

  const SavedJobsError(this.message);

  @override
  List<Object?> get props => [message];
}
