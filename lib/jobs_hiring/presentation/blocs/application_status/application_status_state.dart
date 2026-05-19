import 'package:equatable/equatable.dart';

abstract class ApplicationStatusState extends Equatable {
  const ApplicationStatusState();

  @override
  List<Object?> get props => [];
}

class ApplicationStatusInitial extends ApplicationStatusState {}

class ApplicationStatusLoading extends ApplicationStatusState {}

class ApplicationStatusLoaded extends ApplicationStatusState {
  final String jobId;
  final String status;

  const ApplicationStatusLoaded(this.jobId, this.status);

  @override
  List<Object?> get props => [jobId, status];
}

class ApplicationStatusError extends ApplicationStatusState {
  final String message;

  const ApplicationStatusError(this.message);

  @override
  List<Object?> get props => [message];
}
