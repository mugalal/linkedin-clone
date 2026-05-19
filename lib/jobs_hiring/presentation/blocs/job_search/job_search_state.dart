import 'package:equatable/equatable.dart';
import 'package:project/jobs_hiring/data/models/job_model.dart';

abstract class JobSearchState extends Equatable {
  const JobSearchState();

  @override
  List<Object?> get props => [];
}

class JobSearchInitial extends JobSearchState {}

class JobSearchLoading extends JobSearchState {}

class JobSearchLoaded extends JobSearchState {
  final List<JobModel> jobs;
  final String query;

  const JobSearchLoaded(this.jobs, this.query);

  @override
  List<Object?> get props => [jobs, query];
}

class JobSearchError extends JobSearchState {
  final String message;

  const JobSearchError(this.message);

  @override
  List<Object?> get props => [message];
}
