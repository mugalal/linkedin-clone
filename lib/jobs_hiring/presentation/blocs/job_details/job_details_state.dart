import 'package:equatable/equatable.dart';
import 'package:project/jobs_hiring/data/models/job_model.dart';

abstract class JobDetailsState extends Equatable {
  const JobDetailsState();

  @override
  List<Object?> get props => [];
}

class JobDetailsInitial extends JobDetailsState {
  const JobDetailsInitial();
}

class JobDetailsLoading extends JobDetailsState {
  const JobDetailsLoading();
}

class JobDetailsLoaded extends JobDetailsState {
  final JobModel job;

  const JobDetailsLoaded(this.job);

  @override
  List<Object?> get props => [job];
}

class JobApplicationSuccess extends JobDetailsState {
  final String message;

  const JobApplicationSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class JobDetailsError extends JobDetailsState {
  final String message;

  const JobDetailsError(this.message);

  @override
  List<Object?> get props => [message];
}
