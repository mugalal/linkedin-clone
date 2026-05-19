import 'package:equatable/equatable.dart';
import 'package:project/jobs_hiring/data/models/job_model.dart';

abstract class AllJobsState extends Equatable {
  const AllJobsState();

  @override
  List<Object?> get props => [];
}

class AllJobsLoading extends AllJobsState {}

class AllJobsLoaded extends AllJobsState {
  final List<JobModel> jobs;
  final Map<String, String> filters;

  const AllJobsLoaded(this.jobs, {this.filters = const {}});

  @override
  List<Object?> get props => [jobs, filters];
}

class AllJobsError extends AllJobsState {
  final String message;

  const AllJobsError(this.message);

  @override
  List<Object?> get props => [message];
}
