import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:project/core/Api_services/company_remote_datasource.dart'
    as ApiConfig;
import 'package:project/config/app_config.dart';

String get baseUrl => AppConfig.apiUrl;

class CompanyRemoteDataSource {
  Future<Map<String, dynamic>> createCompany(
    Map<String, dynamic> companyData,
    String token,
  ) async {
    final url = Uri.parse('$baseUrl/api/company');
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(companyData),
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      final errorJson = jsonDecode(response.body);
      throw Exception(
        'Failed to create company: ${errorJson['message'] ?? response.statusCode}',
      );
    }
  }

  Future<Map<String, dynamic>> getCompanyProfile(
    String companyId,
    String token,
  ) async {
    final url = Uri.parse('$baseUrl/api/company/$companyId');
    final response = await http.get(
      url,
      headers: {'Authorization': 'Bearer $token'},
    );
    print(
      'getCompanyProfile response: status=${response.statusCode}, body=${response.body}',
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      return jsonDecode(response.body);
    }
  }

  //  Future<Map<String, dynamic>> uploadLogo(String logoFilePath, String token) async {
  //     final url = Uri.parse('$baseUrl/api/company/upload-logo');
  //     final request = http.MultipartRequest('POST', url);
  //     request.headers['Authorization'] = 'Bearer $token';
  //     request.files.add(await http.MultipartFile.fromPath('logo', logoFilePath));
  //     final response = await request.send();
  //     final responseBody = await response.stream.bytesToString();

  //     if (response.statusCode == 200 || response.statusCode == 201) {
  //       return jsonDecode(responseBody) as Map<String, dynamic>;
  //     } else {
  //       final errorJson = jsonDecode(responseBody);
  //       throw Exception('Failed to upload logo: ${errorJson['message'] ?? response.statusCode}');
  //     }
  //   }

  Future<Map<String, dynamic>> updateCompany(
    Map<String, dynamic> companyData,
    String token,
    String companyId,
  ) async {
    final url = Uri.parse('$baseUrl/api/company/$companyId');
    final response = await http.put(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(companyData),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      final errorJson = jsonDecode(response.body);
      throw Exception(
        'Failed to update company: ${errorJson['message'] ?? response.statusCode}',
      );
    }
  }

  Future<Map<String, dynamic>> postUpdates(
    String companyId,
    Map<String, dynamic> updateData,
    String token,
  ) async {
    final url = Uri.parse('$baseUrl/api/company/$companyId/update');
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(updateData),
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      final errorJson = jsonDecode(response.body);
      throw Exception(
        'Failed to post updates: ${errorJson['message'] ?? response.statusCode}',
      );
    }
  }

  Future<List<dynamic>> getAllCompanyUpdates(String token) async {
    final url = Uri.parse('$baseUrl/api/company/updates');
    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    } else {
      final errorJson = jsonDecode(response.body);
      throw Exception(
        'Failed to fetch all company updates: ${errorJson['message'] ?? response.statusCode}',
      );
    }
  }

  Future<Map<String, dynamic>> getUpdatesByCompanyId(
    String companyId,
    String token,
  ) async {
    final url = Uri.parse('$baseUrl/api/company/$companyId/updates');
    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      final errorJson = jsonDecode(response.body);
      throw Exception(
        'Failed to fetch updates for company: ${errorJson['message'] ?? response.statusCode}',
      );
    }
  }

  Future<Map<String, dynamic>> viewCompanyPage(
    String companyId,
    String token,
  ) async {
    final url = Uri.parse('$baseUrl/api/company/$companyId/view');
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({}),
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      final errorJson = jsonDecode(response.body);
      throw Exception(
        'Failed to view company page: ${errorJson['message'] ?? response.statusCode}',
      );
    }
  }

  Future<Map<String, dynamic>> getVisitorsAnalytics(
    String companyId,
    String token,
  ) async {
    final url = Uri.parse('$baseUrl/api/company/$companyId/analytics/visitors');
    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      final errorJson = jsonDecode(response.body);
      throw Exception(
        'Failed to fetch visitor analytics: ${errorJson['message'] ?? response.statusCode}',
      );
    }
  }

  Future<List<dynamic>> getAllJobs(String companyId, String token) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/api/company/$companyId/getalljob'),
        headers: {'Authorization': 'Bearer $token'},
      );
      print(
        'getAllJobs status: ${response.statusCode}, body: ${response.body}',
      );
      if (response.statusCode == 404) return [];
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['jobs'] as List<dynamic>? ?? [];
      }
      throw Exception('Failed to fetch jobs: ${response.statusCode}');
    } catch (e) {
      print('Error in getAllJobs: $e');
      return [];
    }
  }
  // Future<List<dynamic>> getAllJobs(String companyId, String token) async {
  //   final url = Uri.parse('$baseUrl/company/$companyId/getalljob');
  //   final response = await http.get(
  //     url,
  //     headers: {
  //       'Content-Type': 'application/json',
  //       'Authorization': 'Bearer $token',
  //     },
  //   );
  //   if (response.statusCode == 200) {
  //     final json = jsonDecode(response.body);
  //     return json['jobs'] as List<dynamic>;
  //   } else {
  //     final errorJson = jsonDecode(response.body);
  //     throw Exception('Failed to fetch all jobs for company: ${errorJson['message'] ?? response.statusCode}');
  //   }
  // }

  Future<List<dynamic>> getContentAnalytics(
    String companyId,
    String token,
  ) async {
    final url = Uri.parse('$baseUrl/api/company/$companyId/analytics/content');
    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    } else {
      final errorJson = jsonDecode(response.body);
      throw Exception(
        'Failed to fetch content analytics: ${errorJson['message'] ?? response.statusCode}',
      );
    }
  }

  Future<Map<String, dynamic>> getFollowersAnalytics(
    String companyId,
    String token,
  ) async {
    final url = Uri.parse(
      '$baseUrl/api/company/$companyId/analytics/followers',
    );
    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      final errorJson = jsonDecode(response.body);
      throw Exception(
        'Failed to fetch followers analytics: ${errorJson['message'] ?? response.statusCode}',
      );
    }
  }

  Future<List<dynamic>> getFollowersList(String companyId, String token) async {
    final url = Uri.parse('$baseUrl/api/company/$companyId/follower-list');
    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    } else {
      final errorJson = jsonDecode(response.body);
      throw Exception(
        'Failed to fetch followers list: ${errorJson['message'] ?? response.statusCode}',
      );
    }
  }

  Future<List<dynamic>> getJobApplications(
    String companyId,
    String token,
  ) async {
    final url = Uri.parse('$baseUrl/api/company/$companyId/job-applications');
    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      return json['applications'] as List<dynamic>;
    } else {
      final errorJson = jsonDecode(response.body);
      throw Exception(
        'Failed to fetch job applications: ${errorJson['message'] ?? response.statusCode}',
      );
    }
  }
}
