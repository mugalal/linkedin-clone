import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import 'package:project/config/app_config.dart';
import 'admin_models.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AdminService {
  final String baseUrl = AppConfig.apiUrl;
  final Logger logger = Logger();
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  Future<String?> _getToken() async {
    return await _secureStorage.read(key: 'auth_token');
  }

  Future<List<Report>> fetchReports() async {
    final url = Uri.parse('$baseUrl/api/admin/reports');
    final token = await _getToken();
    if (token == null) throw Exception('No authentication token found');
    try {
      final response = await http.get(
        url,
        headers: {'Authorization': 'Bearer $token'},
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Report.fromJson(json)).toList();
      } else {
        throw Exception('Failed to fetch reports: ${response.statusCode}');
      }
    } catch (e) {
      logger.e('AdminService: Error fetching reports: $e');
      rethrow;
    }
  }

  Future<String> resolveReport(String reportId) async {
    final url = Uri.parse('$baseUrl/api/admin/reports/$reportId/resolve');
    final token = await _getToken();
    if (token == null) throw Exception('No authentication token found');
    try {
      final response = await http.put(
        url,
        headers: {'Authorization': 'Bearer $token'},
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['message'];
      } else {
        throw Exception('Failed to resolve report: ${response.statusCode}');
      }
    } catch (e) {
      logger.e('AdminService: Error resolving report: $e');
      rethrow;
    }
  }

  Future<String> deletePost(String postId) async {
    final url = Uri.parse('$baseUrl/api/admin/posts/$postId');
    final token = await _getToken();
    if (token == null) throw Exception('No authentication token found');
    try {
      final response = await http.delete(
        url,
        headers: {'Authorization': 'Bearer $token'},
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['message'];
      } else {
        throw Exception('Failed to delete post: ${response.statusCode}');
      }
    } catch (e) {
      logger.e('AdminService: Error deleting post: $e');
      rethrow;
    }
  }

  Future<String> deleteComment(String commentId) async {
    final url = Uri.parse('$baseUrl/api/admin/comments/$commentId');
    final token = await _getToken();
    if (token == null) throw Exception('No authentication token found');
    try {
      final response = await http.delete(
        url,
        headers: {'Authorization': 'Bearer $token'},
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['message'];
      } else {
        throw Exception('Failed to delete comment: ${response.statusCode}');
      }
    } catch (e) {
      logger.e('AdminService: Error deleting comment: $e');
      rethrow;
    }
  }

  Future<List<JobListing>> fetchJobs() async {
    final url = Uri.parse('$baseUrl/api/admin/jobs');
    final token = await _getToken();
    if (token == null) throw Exception('No authentication token found');
    try {
      logger.i('Fetching jobs with URL: $url');
      final response = await http.get(
        url,
        headers: {'Authorization': 'Bearer $token'},
      );
      logger.i(
        'Response status: ${response.statusCode}, body: ${response.body}',
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) {
          try {
            return JobListing.fromJson(json);
          } catch (e) {
            logger.e('Error parsing JobListing: $e, data: $json');
            rethrow;
          }
        }).toList();
      } else {
        throw Exception(
          'Failed to fetch jobs: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      logger.e('AdminService: Error fetching jobs: $e');
      rethrow;
    }
  }

  Future<List<JobListing>> fetchFlaggedJobs() async {
    final url = Uri.parse('$baseUrl/api/admin/jobs/flagged');
    final token = await _getToken();
    if (token == null) throw Exception('No authentication token found');
    try {
      final response = await http.get(
        url,
        headers: {'Authorization': 'Bearer $token'},
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => JobListing.fromJson(json)).toList();
      } else {
        throw Exception('Failed to fetch flagged jobs: ${response.statusCode}');
      }
    } catch (e) {
      logger.e('AdminService: Error fetching flagged jobs: $e');
      rethrow;
    }
  }

  Future<String> deleteJob(String jobId) async {
    final url = Uri.parse('$baseUrl/api/admin/jobs/$jobId');
    final token = await _getToken();
    if (token == null) throw Exception('No authentication token found');
    try {
      final response = await http.delete(
        url,
        headers: {'Authorization': 'Bearer $token'},
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['message'];
      } else {
        throw Exception('Failed to delete job: ${response.statusCode}');
      }
    } catch (e) {
      logger.e('AdminService: Error deleting job: $e');
      rethrow;
    }
  }

  Future<String> updateJobStatus(String jobId, String status) async {
    final url = Uri.parse('$baseUrl/api/admin/jobs/$jobId/status');
    final token = await _getToken();
    if (token == null) throw Exception('No authentication token found');
    try {
      final response = await http.put(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'status': status}),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['message'];
      } else {
        throw Exception('Failed to update job status: ${response.statusCode}');
      }
    } catch (e) {
      logger.e('AdminService: Error updating job status: $e');
      rethrow;
    }
  }

  Future<JobStatistics> fetchJobStatistics() async {
    final url = Uri.parse('$baseUrl/api/admin/analytics/jobs');
    final token = await _getToken();
    if (token == null) throw Exception('No authentication token found');
    try {
      final response = await http.get(
        url,
        headers: {'Authorization': 'Bearer $token'},
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return JobStatistics.fromJson(data);
      } else {
        throw Exception(
          'Failed to fetch job statistics: ${response.statusCode}',
        );
      }
    } catch (e) {
      logger.e('AdminService: Error fetching job statistics: $e');
      rethrow;
    }
  }

  Future<UserStatistics> fetchUserStatistics() async {
    final url = Uri.parse('$baseUrl/api/admin/users/statistics');
    final token = await _getToken();
    if (token == null) throw Exception('No authentication token found');
    try {
      final response = await http.get(
        url,
        headers: {'Authorization': 'Bearer $token'},
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return UserStatistics.fromJson(data);
      } else {
        throw Exception(
          'Failed to fetch user statistics: ${response.statusCode}',
        );
      }
    } catch (e) {
      logger.e('AdminService: Error fetching user statistics: $e');
      rethrow;
    }
  }

  Future<PlatformOverview> fetchPlatformOverview(String timeRange) async {
    final url = Uri.parse(
      '$baseUrl/api/admin/analytics/overview?range=$timeRange',
    );
    final token = await _getToken();
    if (token == null) throw Exception('No authentication token found');
    try {
      logger.i('Fetching platform overview with URL: $url');
      final response = await http.get(
        url,
        headers: {'Authorization': 'Bearer $token'},
      );
      logger.i(
        'Response status: ${response.statusCode}, body: ${response.body}',
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return PlatformOverview.fromJson(data);
      } else {
        throw Exception(
          'Failed to fetch platform overview: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      logger.e('AdminService: Error fetching platform overview: $e');
      rethrow;
    }
  }

  Future<List<MostReportedContent>> fetchMostReportedContent() async {
    final url = Uri.parse('$baseUrl/api/admin/analytics/most-reported');
    final token = await _getToken();
    if (token == null) throw Exception('No authentication token found');
    try {
      final response = await http.get(
        url,
        headers: {'Authorization': 'Bearer $token'},
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => MostReportedContent.fromJson(json)).toList();
      } else {
        throw Exception(
          'Failed to fetch most reported content: ${response.statusCode}',
        );
      }
    } catch (e) {
      logger.e('AdminService: Error fetching most reported content: $e');
      rethrow;
    }
  }
}
