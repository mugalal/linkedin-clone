import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:project/config/app_config.dart';
import 'package:project/jobs_hiring/data/models/job_model.dart';
import 'package:project/jobs_hiring/data/models/saved_job_model.dart';

String get baseUrl => AppConfig.apiUrl;

class JobRemoteDataSource {
  static Future<List<JobModel>> fetchAllJobs(String token) async {
    final url = Uri.parse('$baseUrl/api/jobs');
    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      return (json['jobs'] as List)
          .map((job) => JobModel.fromJson(job))
          .toList();
    } else {
      final errorJson = jsonDecode(response.body);
      throw Exception(
        'Failed to fetch all jobs: ${errorJson['message'] ?? response.statusCode}',
      );
    }
  }

  static Future<JobModel> getJobById(String jobId, String token) async {
    final url = Uri.parse('$baseUrl/api/jobs/$jobId');
    print('Requesting job with URL: $url, Token: $token');
    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    print(
      'Response Status: ${response.statusCode}, Headers: ${response.headers}, Body: ${response.body}',
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data is! Map<String, dynamic>) {
        throw Exception('Invalid response format: Expected a JSON object');
      }
      // Handle 'job' as a list or single object
      final jobData =
          data['job'] is List
              ? (data['job'] as List<dynamic>).firstWhere(
                (j) => j is Map<String, dynamic>,
                orElse: () => {},
              )
              : data['job'] ?? data; // Fallback to root if 'job' is the object
      if (jobData is! Map<String, dynamic> ||
          jobData.isEmpty ||
          !jobData.containsKey('id')) {
        throw Exception('Invalid job data in response: $jobData');
      }
      return JobModel.fromJson(jobData);
    } else {
      final errorJson = jsonDecode(response.body);
      throw Exception(
        'Failed to load job: ${errorJson['message'] ?? response.statusCode}',
      );
    }
  }

  static Future<List<JobModel>> searchJobs(String keyword, String token) async {
    final url = Uri.parse('$baseUrl/api/jobs/search?keyword=$keyword');
    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((job) => JobModel.fromJson(job)).toList();
    } else {
      final errorJson = jsonDecode(response.body);
      throw Exception(
        'Failed to search jobs: ${errorJson['message'] ?? response.statusCode}',
      );
    }
  }

  static Future<JobModel> postJob(
    Map<String, dynamic> jobData,
    String token,
  ) async {
    print('Posting job with token: $token');
    print('Request body: ${jsonEncode(jobData)}');
    final url = Uri.parse('$baseUrl/api/company/job');
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(jobData),
      );
      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        print('Decoded data: $data');
        if (data['job'] != null) {
          return JobModel.fromJson(data['job'] as Map<String, dynamic>);
        } else {
          throw Exception(
            'Job created but no job data returned: ${response.body}',
          );
        }
      } else {
        final errorJson = jsonDecode(response.body);
        throw Exception(
          'Failed to post job: ${errorJson['message'] ?? response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Failed to post job: $e');
    }
  }

  static Future<List<JobModel>> getAllPostedJobsByCompany(String token) async {
    final url = Uri.parse('$baseUrl/api/jobs');
    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((job) => JobModel.fromJson(job)).toList();
    } else {
      final errorJson = jsonDecode(response.body);
      throw Exception(
        'Failed to fetch company jobs: ${errorJson['message'] ?? response.statusCode}',
      );
    }
  }

  static Future<List<JobModel>> filterJobs(
    Map<String, String> filters,
    String token,
  ) async {
    final query = Uri(queryParameters: filters).query;
    final url = Uri.parse('$baseUrl/api/jobs/filter?$query');
    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((job) => JobModel.fromJson(job)).toList();
    } else {
      final errorJson = jsonDecode(response.body);
      throw Exception(
        'Failed to filter jobs: ${errorJson['message'] ?? response.statusCode}',
      );
    }
  }

  static Future<void> saveJob(String jobId, String token) async {
    final url = Uri.parse('$baseUrl/api/jobs/$jobId/save');
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    if (response.statusCode != 200) {
      final errorJson = jsonDecode(response.body);
      throw Exception(
        'Failed to save job: ${errorJson['message'] ?? response.statusCode}',
      );
    }
  }

  static Future<void> unsaveJob(String jobId, String token) async {
    final url = Uri.parse('$baseUrl/api/jobs/$jobId/unsave');
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    if (response.statusCode != 200) {
      final errorJson = jsonDecode(response.body);
      throw Exception(
        'Failed to unsave job: ${errorJson['message'] ?? response.statusCode}',
      );
    }
  }

  static Future<List<JobModel>> getJobsUserAppliedFor(String token) async {
    final url = Uri.parse('$baseUrl/api/jobs');
    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((job) => JobModel.fromJson(job)).toList();
    } else {
      final errorJson = jsonDecode(response.body);
      throw Exception(
        'Failed to fetch applied jobs: ${errorJson['message'] ?? response.statusCode}',
      );
    }
  }

  static Future<List<SavedJobModel>> getSavedJobs(String token) async {
    final url = Uri.parse('$baseUrl/api/jobs/applicant/jobs');
    print('Requesting saved jobs with token: $token'); // Log token
    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    print(
      'Response Status: ${response.statusCode}, Headers: ${response.headers}, Body: ${response.body}',
    ); // Detailed log
    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      return (json['job'] as List)
          .map((job) => SavedJobModel.fromJson(job))
          .toList();
    } else {
      final errorJson = jsonDecode(response.body);
      print(
        'API Error - Status: ${response.statusCode}, Body: ${response.body}',
      );
      throw Exception(
        'Failed to fetch saved jobs: ${errorJson['message'] ?? response.statusCode}',
      );
    }
  }
}

//   Future<List<JobModel>> getEmployerJobs() async {
//     final response = await http.get(
//       Uri.parse('$baseUrlPort3000/employer'),
//       headers: {
//         'Authorization': 'Bearer $token',
//       },
//     );
//     if (response.statusCode == 200) {
//       final json = jsonDecode(response.body);
//       return (json['job'] as List).map((job) => JobModel.fromJson(job)).toList();
//     } else {
//       throw Exception('Failed to fetch employer jobs: ${response.statusCode}');
//     }
//   }

//   Future<void> unsaveJob(String jobId) async {
//     final response = await http.delete(
//       Uri.parse('$baseUrlPort3000/$jobId/unsave'),
//       headers: {
//         'Authorization': 'Bearer $token',
//       },
//     );
//     if (response.statusCode != 200) {
//       throw Exception('Failed to unsave job: ${response.statusCode}');
//     }
//   }

// //getting status of job?
//fetch all jobs eh nezamha?
//eh how el jobs user applied for?
