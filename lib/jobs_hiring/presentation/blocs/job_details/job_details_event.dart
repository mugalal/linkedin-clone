import 'package:equatable/equatable.dart';

abstract class JobDetailsEvent extends Equatable {
  const JobDetailsEvent();

  @override
  List<Object?> get props => [];
}

class FetchJobDetails extends JobDetailsEvent {
  final String jobId;
  final String token;

  const FetchJobDetails(this.jobId, this.token);

  @override
  List<Object?> get props => [jobId, token];
}

class ApplyForJob extends JobDetailsEvent {
  final String jobId;
  final String token;

  const ApplyForJob(this.jobId, this.token);

  @override
  List<Object?> get props => [jobId, token];
}
