import 'package:equatable/equatable.dart';
import 'package:project/jobs_hiring/data/models/job_model.dart';

abstract class EmployerJobsState extends Equatable {
  const EmployerJobsState();

  @override
  List<Object?> get props => [];
}

class EmployerJobsInitial extends EmployerJobsState {}

class EmployerJobsLoading extends EmployerJobsState {}

class EmployerJobsLoaded extends EmployerJobsState {
  final List<JobModel> jobs;

  const EmployerJobsLoaded(this.jobs);

  @override
  List<Object?> get props => [jobs];
}

class EmployerJobsError extends EmployerJobsState {
  final String message;

  const EmployerJobsError(this.message);

  @override
  List<Object?> get props => [message];
}

class JobPostedSuccess extends EmployerJobsState {
  final JobModel job;

  const JobPostedSuccess(this.job);

  @override
  List<Object?> get props => [job];
}

class JobEditedSuccess extends EmployerJobsState {}

class JobDeletedSuccess extends EmployerJobsState {
  final String jobId;

  const JobDeletedSuccess(this.jobId);

  @override
  List<Object?> get props => [jobId];
}
