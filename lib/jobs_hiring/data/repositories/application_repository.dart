import 'package:project/jobs_hiring/data/datasoucres/remote/application_remote_datasource.dart';
import 'package:project/jobs_hiring/data/models/application_model.dart';

abstract class ApplicationRepository {
  ApplicationRepository(
    ApplicationRemoteDataSource applicationRemoteDataSource,
  );

  Future<List<ApplicationModel>> getApplicationsForJob(
    String jobId,
    String token,
  );
  Future<void> applyForJob(String jobId, String token);
  Future<String> getJobApplicationStatus(String jobId, String token);
  Future<List<ApplicationModel>> getUserApplications(String token);
  Future<void> cancelJobApplication(String applicationId, String token);
}

class ApplicationRepositoryImpl implements ApplicationRepository {
  final ApplicationRemoteDataSource remoteDataSource;

  ApplicationRepositoryImpl(this.remoteDataSource);

  @override
  Future<List<ApplicationModel>> getApplicationsForJob(
    String jobId,
    String token,
  ) async {
    return await ApplicationRemoteDataSource.getApplicationsForJob(
      jobId,
      token,
    );
  }

  @override
  Future<int> FetchApplicantsCount(String jobId, String token) async {
    final applications =
        await ApplicationRemoteDataSource.getApplicationsForJob(jobId, token);
    return applications.length;
  }

  @override
  Future<void> applyForJob(String jobId, String token) async {
    await ApplicationRemoteDataSource.applyForJob(jobId, token);
  }

  @override
  Future<String> getJobApplicationStatus(String jobId, String token) async {
    return await ApplicationRemoteDataSource.getJobApplicationStatus(
      jobId,
      token,
    );
  }

  @override
  Future<List<ApplicationModel>> getUserApplications(String token) async {
    return await ApplicationRemoteDataSource.getUserApplications(token);
  }

  @override
  Future<void> cancelJobApplication(String applicationId, String token) async {
    return await ApplicationRemoteDataSource.cancelJobApplication(
      applicationId,
      token,
    );
  }
}
