import 'package:equatable/equatable.dart';

abstract class SavedJobsEvent extends Equatable {
  const SavedJobsEvent();

  @override
  List<Object?> get props => [];
}

class LoadSavedJobs extends SavedJobsEvent {
  final String token;

  const LoadSavedJobs(this.token);

  @override
  List<Object?> get props => [token];
}

class SaveJob extends SavedJobsEvent {
  final String jobId;
  final String token;

  const SaveJob(this.jobId, this.token);

  @override
  List<Object?> get props => [jobId, token];
}

class UnsaveJob extends SavedJobsEvent {
  final String jobId;
  final String token;

  const UnsaveJob(this.jobId, this.token);

  @override
  List<Object?> get props => [jobId, token];
}
