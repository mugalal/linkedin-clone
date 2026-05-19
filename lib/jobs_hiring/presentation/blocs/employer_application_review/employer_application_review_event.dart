import 'package:equatable/equatable.dart';

abstract class ApplicationReviewEvent extends Equatable {
  const ApplicationReviewEvent();

  @override
  List<Object?> get props => [];
}

class FetchApplications extends ApplicationReviewEvent {
  final String jobId;
  final String token;

  const FetchApplications(this.jobId, this.token);

  @override
  List<Object?> get props => [jobId, token];
}
