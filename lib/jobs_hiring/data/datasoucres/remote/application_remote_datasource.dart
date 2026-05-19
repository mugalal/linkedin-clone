import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:project/config/app_config.dart';
import 'package:project/jobs_hiring/data/models/application_model.dart';

String get baseUrl => AppConfig.apiUrl;

class ApplicationRemoteDataSource {
  static Future<void> applyForJob(String jobId, String token) async {
    final url = Uri.parse('$baseUrl/api/jobs/$jobId/apply');
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to apply for job');
    }
  }

  static Future<String> getJobApplicationStatus(
    String jobId,
    String token,
  ) async {
    final url = Uri.parse('$baseUrl/api/jobs/$jobId/status');
    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['status'];
    } else {
      throw Exception('Failed to fetch application status');
    }
  }

  static Future<List<ApplicationModel>> getUserApplications(
    String token,
  ) async {
    final url = Uri.parse('$baseUrl/api/jobs/applications');
    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((app) => ApplicationModel.fromJson(app)).toList();
    } else {
      throw Exception('Failed to fetch user applications');
    }
  }

  static Future<void> cancelJobApplication(
    String applicationId,
    String token,
  ) async {
    final url = Uri.parse('$baseUrl/api/jobs/$applicationId/cancel');
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to cancel application');
    }
  }

  static Future<List<ApplicationModel>> getApplicationsForJob(
    String jobId,
    String token,
  ) async {
    final url = Uri.parse('$baseUrl/api/jobs/$jobId');
    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((app) => ApplicationModel.fromJson(app)).toList();
    } else {
      throw Exception('Failed to fetch applications for job');
    }
  }
}
