import 'package:equatable/equatable.dart';

abstract class EmployerJobsEvent extends Equatable {
  const EmployerJobsEvent();

  @override
  List<Object?> get props => [];
}

class FetchEmployerJobs extends EmployerJobsEvent {
  final String token;

  const FetchEmployerJobs(this.token);

  @override
  List<Object?> get props => [token];
}

class PostJob extends EmployerJobsEvent {
  final Map<String, dynamic> jobData;
  final String token;

  const PostJob({required this.jobData, required this.token});

  @override
  List<Object?> get props => [jobData, token];
}

class EditJob extends EmployerJobsEvent {
  final String jobId;
  final Map<String, dynamic> jobData;
  final String token;

  const EditJob(this.jobId, this.jobData, this.token);

  @override
  List<Object?> get props => [jobId, jobData, token];
}

class DeleteJob extends EmployerJobsEvent {
  final String jobId;
  final String token;

  const DeleteJob(this.jobId, this.token);

  @override
  List<Object?> get props => [jobId, token];
}
