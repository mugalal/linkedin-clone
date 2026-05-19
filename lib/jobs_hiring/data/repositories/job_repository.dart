import 'package:project/jobs_hiring/data/datasoucres/remote/job_remote_datasource.dart';
import 'package:project/jobs_hiring/data/models/job_model.dart';
import 'package:project/jobs_hiring/data/models/saved_job_model.dart';
import 'package:project/jobs_hiring/data/repositories/application_repository.dart';

abstract class JobRepository {
  JobRepository(ApplicationRepository applicationRepository);

  Future<List<JobModel>> fetchAllJobs(String token);
  Future<JobModel> getJobById(String jobId, String token);
  Future<List<JobModel>> searchJobs(String keyword, String token);
  Future<JobModel> postJob(Map<String, dynamic> jobData, String token);
  Future<List<JobModel>> getAllPostedJobsByCompany(String token);
  Future<List<JobModel>> filterJobs(Map<String, String> filters, String token);
  Future<void> saveJob(String jobId, String token);
  Future<void> unsaveJob(String jobId, String token);
  Future<List<JobModel>> getJobsUserAppliedFor(String token);
  Future<List<JobModel>> getSavedJobs(String token);
}

class JobRepositoryImpl implements JobRepository {
  final JobRemoteDataSource remoteDataSource;
  final ApplicationRepository applicationRepository;

  JobRepositoryImpl(this.remoteDataSource, this.applicationRepository);

  @override
  Future<List<JobModel>> fetchAllJobs(String token) async {
    return await JobRemoteDataSource.fetchAllJobs(token);
  }

  @override
  Future<JobModel> getJobById(String jobId, String token) async {
    print('Calling getJobById with jobId: $jobId'); // Debug log
    return await JobRemoteDataSource.getJobById(jobId, token);
  }

  @override
  Future<List<JobModel>> searchJobs(String keyword, String token) async {
    return await JobRemoteDataSource.searchJobs(keyword, token);
  }

  @override
  Future<JobModel> postJob(Map<String, dynamic> jobData, String token) async {
    return await JobRemoteDataSource.postJob(jobData, token);
  }

  @override
  Future<List<JobModel>> getAllPostedJobsByCompany(String token) async {
    return await JobRemoteDataSource.getAllPostedJobsByCompany(token);
  }

  @override
  Future<List<JobModel>> filterJobs(
    Map<String, String> filters,
    String token,
  ) async {
    return await JobRemoteDataSource.filterJobs(filters, token);
  }

  @override
  Future<void> saveJob(String jobId, String token) async {
    return await JobRemoteDataSource.saveJob(jobId, token);
  }

  @override
  Future<void> unsaveJob(String jobId, String token) async {
    return await JobRemoteDataSource.unsaveJob(jobId, token);
  }

  @override
  Future<List<JobModel>> getJobsUserAppliedFor(String token) async {
    return await JobRemoteDataSource.getJobsUserAppliedFor(token);
  }

  @override
  Future<List<JobModel>> getSavedJobs(String token) async {
    try {
      print('Starting getSavedJobs with token: $token');
      final savedJobs = await JobRemoteDataSource.getSavedJobs(token);
      print(
        'Received savedJobs: ${savedJobs.map((sj) => sj.toString()).toList()}',
      );
      final jobIds = savedJobs.map((savedJob) => savedJob.jobId).toList();
      print('Extracted jobIds before filtering: $jobIds');
      final uuidRegex = RegExp(
        r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
      );
      final validJobIds =
          jobIds.where((id) => id != null && uuidRegex.hasMatch(id)).toList();
      print('Valid jobIds after UUID check: $validJobIds');
      if (validJobIds.isEmpty) {
        print('No valid jobIds found, returning empty list');
        return [];
      }
      final jobs = <JobModel>[];
      for (final jobId in validJobIds) {
        try {
          print('Attempting to fetch job with jobId: $jobId');
          final job = await getJobById(jobId, token);
          print('Successfully fetched job: $job');
          jobs.add(job);
        } catch (e) {
          print('Failed to fetch job $jobId: $e');
        }
      }
      print('Returning jobs: $jobs');
      return jobs;
    } catch (e) {
      print('Error in getSavedJobs: $e');
      return [];
    }
  }
}
