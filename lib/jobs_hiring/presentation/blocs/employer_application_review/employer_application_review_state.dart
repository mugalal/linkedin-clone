import 'package:equatable/equatable.dart';
import 'package:project/jobs_hiring/data/models/application_model.dart';

abstract class ApplicationReviewState extends Equatable {
  const ApplicationReviewState();

  @override
  List<Object?> get props => [];
}

class ApplicationReviewInitial extends ApplicationReviewState {}

class ApplicationReviewLoading extends ApplicationReviewState {}

class ApplicationReviewLoaded extends ApplicationReviewState {
  final List<ApplicationModel> applicants;

  const ApplicationReviewLoaded(this.applicants);

  @override
  List<Object?> get props => [applicants];
}

class ApplicationReviewError extends ApplicationReviewState {
  final String message;

  const ApplicationReviewError(this.message);

  @override
  List<Object?> get props => [message];
}
