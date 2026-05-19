import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:project/jobs_hiring/data/repositories/application_repository.dart';
import 'package:project/jobs_hiring/presentation/blocs/application_status/application_status_event.dart';
import 'package:project/jobs_hiring/presentation/blocs/application_status/application_status_state.dart';

class ApplicationStatusBloc
    extends Bloc<ApplicationStatusEvent, ApplicationStatusState> {
  final ApplicationRepository repository;

  ApplicationStatusBloc(this.repository) : super(ApplicationStatusInitial()) {
    on<FetchApplicationStatus>((event, emit) async {
      emit(ApplicationStatusLoading());
      try {
        final status = await repository.getJobApplicationStatus(
          event.jobId,
          event.token,
        );
        emit(ApplicationStatusLoaded(event.jobId, status));
      } catch (e) {
        emit(ApplicationStatusError(e.toString()));
      }
    });
  }
}
