import 'package:equatable/equatable.dart';

abstract class ApplicationStatusEvent extends Equatable {
  const ApplicationStatusEvent();

  @override
  List<Object?> get props => [];
}

class FetchApplicationStatus extends ApplicationStatusEvent {
  final String jobId;
  final String token;

  const FetchApplicationStatus(this.jobId, this.token);

  @override
  List<Object?> get props => [jobId];
}
