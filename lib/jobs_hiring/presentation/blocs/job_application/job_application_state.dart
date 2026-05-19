import 'package:equatable/equatable.dart';
import 'package:project/jobs_hiring/data/models/application_model.dart';

abstract class JobApplicationsState extends Equatable {
  const JobApplicationsState();

  @override
  List<Object?> get props => [];
}

class JobApplicationsLoading extends JobApplicationsState {}

class JobApplicationsLoaded extends JobApplicationsState {
  final List<ApplicationModel> applications;

  const JobApplicationsLoaded(this.applications);

  @override
  List<Object?> get props => [applications];
}

class JobApplicationsError extends JobApplicationsState {
  final String message;

  const JobApplicationsError(this.message);

  @override
  List<Object?> get props => [message];
}

class JobApplicationSubmitted extends JobApplicationsState {}

class JobApplicationFailed extends JobApplicationsState {
  final String message;

  const JobApplicationFailed(this.message);

  @override
  List<Object?> get props => [message];
}

class JobApplicationStatusLoaded extends JobApplicationsState {
  final String status;

  const JobApplicationStatusLoaded(this.status);

  @override
  List<Object?> get props => [status];
}

class UserApplicationsLoaded extends JobApplicationsState {
  final List<ApplicationModel> applications;

  const UserApplicationsLoaded(this.applications);

  @override
  List<Object?> get props => [applications];
}

class JobApplicationCancelled extends JobApplicationsState {}
