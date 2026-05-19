import 'package:project/core/Api_services/api_services.dart';

class CompanyApiService {
  final ApiService _apiService;

  CompanyApiService(this._apiService);

  Future<Map<String, dynamic>> createCompany(
    Map<String, dynamic> companyData,
  ) async {
    return await _apiService.post('company', companyData);
  }

  Future<Map<String, dynamic>> uploadLogo(
    Map<String, dynamic> companyData,
  ) async {
    return await _apiService.post('uploadlogo', companyData);
  }

  Future<Map<String, dynamic>> updateCompany(
    Map<String, dynamic> companyData,
  ) async {
    return await _apiService.put('update profile', companyData);
  }

  Future<Map<String, dynamic>> postJob(Map<String, dynamic> companyData) async {
    return await _apiService.post('post job', companyData);
  }

  Future<Map<String, dynamic>> postUpdates(
    String companyId,
    Map<String, dynamic> companyData,
  ) async {
    return await _apiService.post('company/$companyId/update', companyData);
  }

  Future<List<dynamic>> getAllCompanyUpdates() async {
    final response = await _apiService.get('company/updates');
    return response as List<dynamic>;
  }

  Future<Map<String, dynamic>> getUpdatesByCompanyId(String companyId) async {
    return await _apiService.get('company/$companyId/update');
  }

  Future<Map<String, dynamic>> viewCompanyPage(String companyId) async {
    return await _apiService.post('company/$companyId/view', {});
  }

  Future<Map<String, dynamic>> getVisitorsAnalytics(String companyId) async {
    return await _apiService.get('company/$companyId/visitors');
  }

  Future<List<dynamic>> getAllJobs(String companyId) async {
    final response = await _apiService.get('company/$companyId/getalljob');
    return response['jobs'] as List<dynamic>;
  }

  Future<List<dynamic>> getContentAnalytics(String companyId) async {
    final response = await _apiService.get('company/$companyId/content');
    return response as List<dynamic>;
  }

  Future<Map<String, dynamic>> getFollowersAnalytics(String companyId) async {
    return await _apiService.get('company/$companyId/followers-analytics');
  }

  Future<List<dynamic>> getFollowersList(String companyId) async {
    final response = await _apiService.get('company/$companyId/followers-list');
    return response as List<dynamic>;
  }

  Future<List<dynamic>> getJobApplications(String companyId) async {
    final response = await _apiService.get('company/$companyId/applications');
    return response['applications'] as List<dynamic>;
  }
}
