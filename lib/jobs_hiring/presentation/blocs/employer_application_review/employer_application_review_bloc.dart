import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:project/jobs_hiring/data/repositories/application_repository.dart';
import 'package:project/jobs_hiring/presentation/blocs/employer_application_review/employer_application_review_event.dart';
import 'package:project/jobs_hiring/presentation/blocs/employer_application_review/employer_application_review_state.dart';

class ApplicationReviewBloc
    extends Bloc<ApplicationReviewEvent, ApplicationReviewState> {
  final ApplicationRepository repository;

  ApplicationReviewBloc(this.repository) : super(ApplicationReviewInitial()) {
    on<FetchApplications>((event, emit) async {
      emit(ApplicationReviewLoading());
      try {
        final applicants = await repository.getApplicationsForJob(
          event.jobId,
          event.token,
        );
        emit(ApplicationReviewLoaded(applicants));
      } catch (e) {
        emit(ApplicationReviewError(_parseError(e)));
      }
    });
  }

  String _parseError(dynamic e) {
    final errorString = e.toString();
    if (errorString.contains('401')) {
      return 'Unauthorized: Invalid or expired token. Please log in again.';
    } else if (errorString.contains('404')) {
      return 'No applications found for this job.';
    } else {
      return 'An error occurred: $errorString';
    }
  }
}
