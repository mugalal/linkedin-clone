import 'package:equatable/equatable.dart';

abstract class JobApplicationsEvent extends Equatable {
  const JobApplicationsEvent();

  @override
  List<Object?> get props => [];
}

class FetchJobApplications extends JobApplicationsEvent {
  final String jobId;
  final String token;

  const FetchJobApplications(this.jobId, this.token);

  @override
  List<Object?> get props => [jobId, token];
}

class ApplyForJob extends JobApplicationsEvent {
  final String jobId;
  final String token;

  const ApplyForJob(this.jobId, this.token);

  @override
  List<Object?> get props => [jobId, token];
}

class FetchJobApplicationStatus extends JobApplicationsEvent {
  final String jobId;
  final String token;

  const FetchJobApplicationStatus(this.jobId, this.token);

  @override
  List<Object?> get props => [jobId, token];
}

class FetchUserApplications extends JobApplicationsEvent {
  final String token;

  const FetchUserApplications(this.token);

  @override
  List<Object?> get props => [token];
}

class CancelJobApplication extends JobApplicationsEvent {
  final String applicationId;
  final String token;

  const CancelJobApplication(this.applicationId, this.token);

  @override
  List<Object?> get props => [applicationId, token];
}
