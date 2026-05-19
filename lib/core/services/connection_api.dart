import 'dart:developer' as dev;
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:project/config/app_config.dart';
import 'package:project/core/services/auth_service.dart';
import 'package:project/core/services/profilepage_api.dart';

final connectionApiServiceProvider = Provider<ConnectionApiService>((ref) {
  return ConnectionApiService(http.Client());
});

class ConnectionApiService {
  final String baseUrl = AppConfig.apiUrl;
  final http.Client client;
  static const Duration requestTimeout = Duration(seconds: 30);

  ConnectionApiService(this.client);

  Future<Map<String, String>> _getHeaders() async {
    final token = await userSessionService.token;
    if (token == null) throw Exception('No authentication token available');
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Future<http.Response> _handleResponse(http.Response response) async {
    if (response.statusCode == 401) {
      throw Exception('Unauthorized - Please log in again');
    }
    if (response.statusCode == 404) {
      throw Exception('Connection not found');
    }
    if (response.statusCode >= 400) {
      try {
        final errorData = jsonDecode(response.body);
        final error = errorData['error']?.toString() ?? 'Request failed';
        // Check if the error is related to connection requests being disabled
        if (response.statusCode == 400 &&
            error.toLowerCase().contains('not accepting connection requests')) {
          throw Exception('This user is not accepting connection requests');
        }
        throw Exception(error);
      } catch (_) {
        throw Exception('Request failed with status ${response.statusCode}');
      }
    }
    return response;
  }

  Future<Map<String, dynamic>> sendConnectionRequest(
    String receiverId,
    WidgetRef ref,
  ) async {
    try {
      // 1. Validate receiverId format (basic check)
      if (receiverId.isEmpty || !receiverId.contains('-')) {
        throw Exception('Invalid user ID format');
      }

      // 2. Check if user allows connection requests
      final profileApi = ref.read(profilepageApiProvider);
      final profileResponse = await profileApi.getUserProfileById(receiverId);
      final allowConnectionRequests =
          profileResponse['allowConnectionRequests'] as bool? ?? true;

      if (!allowConnectionRequests) {
        dev.log(
          'Connection request blocked: User $receiverId has disabled connection requests',
          name: 'ConnectionApiService',
        );
        throw Exception('This user is not accepting connection requests');
      }

      // 3. Make the API request with proper endpoint structure
      final response = await client
          .post(
            Uri.parse(
              '$baseUrl/api/connections/users/$receiverId',
            ), // Added /api prefix
            headers: await _getHeaders(),
            body: jsonEncode({
              'message':
                  'Connection request', // Optional message as per API docs
            }),
          )
          .timeout(requestTimeout);

      // 4. Handle response
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // Validate response structure matches documentation
        if (data is Map<String, dynamic> &&
            data.containsKey('connectionRequest')) {
          return {
            'message': data['message'] ?? 'Request sent successfully',
            'connectionRequest': data['connectionRequest'],
          };
        }
        throw Exception('Invalid response format from server');
      } else if (response.statusCode == 400) {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['error'] ?? 'Invalid request');
      } else {
        throw Exception('Request failed with status ${response.statusCode}');
      }
    } catch (e) {
      dev.log(
        'Failed to send connection request to $receiverId: $e',
        name: 'ConnectionApiService',
        error: e,
        stackTrace: StackTrace.current,
      );
      throw Exception(
        'Failed to send connection request: ${e.toString().replaceAll('Exception: ', '')}',
      );
    }
  }
  // Future<List<Map<String, dynamic>>> getFollowingList() async {
  //     try {
  //       final response = await _handleResponse(
  //         await client.get(
  //           Uri.parse('$baseUrl/following/'),
  //           headers: await _getHeaders(),
  //         ).timeout(requestTimeout),
  //       );
  //       final data = jsonDecode(response.body);
  //       return List<Map<String, dynamic>>.from(data);
  //     } catch (e) {
  //       dev.log('Failed to get following list: $e', name: 'ConnectionApiService');
  //       throw Exception('Failed to get following list: $e');
  //     }
  //   }

  // Future<List<Map<String, dynamic>>> getFollowing() async {
  //     final response = await http.get(
  //       Uri.parse('$baseUrl/following/'),
  //       headers:
  //        await _getHeaders(),
  //     );

  //     if (response.statusCode == 200) {
  //       final data = jsonDecode(response.body) as List;
  //       return data.cast<Map<String, dynamic>>();
  //     } else {
  //       throw Exception('Failed to fetch following list: ${response.statusCode}');
  //     }
  //   }
  // In your ApiService class
  Future<List<Map<String, dynamic>>> getFollowing() async {
    try {
      // Ensure headers are correctly generated
      final headers = await _getHeaders();
      if (headers.isEmpty) {
        throw Exception('Failed to fetch headers');
      }

      final response = await client.get(
        Uri.parse('$baseUrl/api/following/'),
        headers: headers,
      );

      // Check for a successful response
      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data is List) {
          return data.map((e) => Map<String, dynamic>.from(e)).toList();
        } else if (data is Map) {
          return [Map<String, dynamic>.from(data)];
        }

        return [];
      } else {
        print("API Error: ${response.statusCode} - ${response.body}");
        throw Exception('Failed to load following list');
      }
    } catch (e) {
      print("Error in getFollowing: $e");
      return [];
    }
  }

  Future<Map<String, dynamic>> acceptRequest(String connectionId) async {
    try {
      // Validate connectionId format
      if (connectionId.isEmpty || !connectionId.contains('-')) {
        throw Exception('Invalid connection ID format');
      }

      final response = await client
          .post(
            Uri.parse(
              '$baseUrl/api/connections/$connectionId/accept',
            ), // Added /api prefix
            headers: await _getHeaders(),
          )
          .timeout(requestTimeout);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // Validate response structure matches documentation
        if (data is Map<String, dynamic> &&
            data.containsKey('connectionRequest')) {
          return {
            'message': data['message'] ?? 'Request accepted successfully',
            'connectionRequest': data['connectionRequest'],
          };
        }
        throw Exception('Invalid response format from server');
      } else if (response.statusCode == 404) {
        throw Exception('Connection request not found or already processed');
      } else {
        throw Exception('Request failed with status ${response.statusCode}');
      }
    } catch (e) {
      throw Exception(
        'Failed to accept connection request: ${e.toString().replaceAll('Exception: ', '')}',
      );
    }
  }

  Future<Map<String, dynamic>> declineRequest(String connectionId) async {
    try {
      // Validate connectionId format
      if (connectionId.isEmpty || !connectionId.contains('-')) {
        throw Exception('Invalid connection ID format');
      }

      final response = await client
          .post(
            Uri.parse(
              '$baseUrl/api/connections/$connectionId/decline',
            ), // Added /api prefix
            headers: await _getHeaders(),
          )
          .timeout(requestTimeout);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // Validate response structure matches documentation
        if (data is Map<String, dynamic> &&
            data.containsKey('connectionRequest')) {
          return {
            'message': data['message'] ?? 'Request declined successfully',
            'connectionRequest': data['connectionRequest'],
          };
        }
        throw Exception('Invalid response format from server');
      } else if (response.statusCode == 404) {
        throw Exception('Connection request not found or already processed');
      } else {
        throw Exception('Request failed with status ${response.statusCode}');
      }
    } catch (e) {
      throw Exception(
        'Failed to decline connection request: ${e.toString().replaceAll('Exception: ', '')}',
      );
    }
  }
  //  Future<void> removeConnection(String connectionId) async {
  //     try {
  //       await _handleResponse(
  //         await client.delete(
  //           Uri.parse('$baseUrl/connections/$connectionId'),
  //           headers: await _getHeaders(),
  //         ).timeout(requestTimeout),
  //       );
  //     } catch (e) {
  //       throw Exception('Failed to remove connection: $e');
  //     }
  //   }

  // In your ConnectionApiService class
  Future<List<Map<String, dynamic>>> getConnections() async {
    try {
      final response = await _handleResponse(
        await client
            .get(
              Uri.parse('$baseUrl/connections/'),
              headers: await _getHeaders(),
            )
            .timeout(requestTimeout),
      );
      final data = jsonDecode(response.body);
      return List<Map<String, dynamic>>.from(data['connections'] ?? []);
    } catch (e) {
      throw Exception('Failed to get connections: $e');
    }
  }

  Future<void> removeConnection(String connectionId) async {
    try {
      final response = await client
          .delete(
            Uri.parse('$baseUrl/connections/$connectionId'),
            headers: await _getHeaders(),
          )
          .timeout(requestTimeout);
      dev.log(
        'Remove connection response: ${response.statusCode} ${response.body}',
        name: 'ConnectionApiService',
      );
      await _handleResponse(response);
    } catch (e) {
      dev.log('Error removing connection: $e', name: 'ConnectionApiService');
      throw Exception('Failed to remove connection: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getPendingRequests() async {
    try {
      final response = await client
          .get(
            Uri.parse('$baseUrl/api/connections/pending'),
            headers: await _getHeaders(),
          )
          .timeout(requestTimeout);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is Map && data.containsKey('pendingRequests')) {
          return List<Map<String, dynamic>>.from(data['pendingRequests']);
        }
        return [];
      } else if (response.statusCode == 404) {
        return []; // No pending requests
      } else {
        throw Exception(
          'Failed to load pending requests: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Failed to get pending requests: $e');
    }
  }

  Future<Map<String, dynamic>> getSentRequests() async {
    try {
      final response = await _handleResponse(
        await client
            .get(
              Uri.parse('$baseUrl/connections/sent'),
              headers: await _getHeaders(),
            )
            .timeout(requestTimeout),
      );
      return jsonDecode(response.body);
    } catch (e) {
      throw Exception('Failed to get sent requests: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getBlockedUsers() async {
    try {
      final response = await _handleResponse(
        await client
            .get(
              Uri.parse('$baseUrl/users/me/blocked'),
              headers: await _getHeaders(),
            )
            .timeout(requestTimeout),
      );
      return List<Map<String, dynamic>>.from(
        jsonDecode(response.body)['blockedUsers'] ?? [],
      );
    } catch (e) {
      throw Exception('Failed to get blocked users: $e');
    }
  }

  Future<Map<String, dynamic>> blockUser(String userId) async {
    try {
      final response = await _handleResponse(
        await client
            .post(
              Uri.parse('$baseUrl/users/$userId/block'),
              headers: await _getHeaders(),
            )
            .timeout(requestTimeout),
      );
      return jsonDecode(response.body);
    } catch (e) {
      throw Exception('Failed to block user: $e');
    }
  }

  Future<void> unblockUser(String userId) async {
    try {
      await _handleResponse(
        await client
            .post(
              Uri.parse('$baseUrl/users/$userId/unblock'),
              headers: await _getHeaders(),
            )
            .timeout(requestTimeout),
      );
    } catch (e) {
      throw Exception('Failed to unblock user: $e');
    }
  }

  Future<Map<String, dynamic>> searchUsers({
    String? q,
    String? company,
    String? industry,
  }) async {
    try {
      final queryParameters = <String, String>{};
      if (q != null) queryParameters['q'] = q;
      if (company != null) queryParameters['company'] = company;
      if (industry != null) queryParameters['industry'] = industry;

      final uri = Uri.parse(
        '$baseUrl/users/me/search',
      ).replace(queryParameters: queryParameters);
      final response = await _handleResponse(
        await client
            .get(uri, headers: await _getHeaders())
            .timeout(requestTimeout),
      );
      return jsonDecode(response.body);
    } catch (e) {
      throw Exception('Failed to search users: $e');
    }
  }

  Future<void> _refreshTokenIfNeeded() async {
    final token = await userSessionService.token;
    if (token == null) throw Exception('No authentication token available');

    final response = await client
        .post(
          Uri.parse('$baseUrl/auth/refresh'),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        )
        .timeout(requestTimeout);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      await userSessionService.saveSession({'token': data['token']});
    } else {
      throw Exception('Failed to refresh token: ${response.body}');
    }
  }

  //follow
  Future<Map<String, dynamic>> followUser(String userId) async {
    try {
      final response = await _handleResponse(
        await client
            .post(
              Uri.parse('$baseUrl/following/users/$userId'),
              headers: await _getHeaders(),
            )
            .timeout(requestTimeout),
      );
      return jsonDecode(response.body);
    } catch (e) {
      throw Exception('Failed to follow user: $e');
    }
  }

  Future<Map<String, dynamic>> unfollowUser(String userId) async {
    if (userId.isEmpty) {
      throw Exception("Invalid user ID: cannot be empty.");
    }

    try {
      final response = await client
          .delete(
            Uri.parse(
              '$baseUrl/api/following/users/$userId',
            ), // Correct endpoint
            headers: await _getHeaders(),
          )
          .timeout(requestTimeout);

      if (response.statusCode == 200) {
        print("Unfollow successful: ${response.body}");
        return jsonDecode(response.body);
      } else {
        print(
          "Error unfollowing user: ${response.statusCode} - ${response.body}",
        );
        throw Exception('Failed to unfollow user: ${response.body}');
      }
    } catch (e) {
      print("Exception in unfollowUser: $e");
      throw Exception('Failed to unfollow user: $e');
    }
  }

  Future<void> updateConnectionRequestSettings(
    bool allowConnectionRequests,
  ) async {
    try {
      final headers = await _getHeaders();
      final response = await client
          .put(
            Uri.parse('$baseUrl/profiles/me/allow-connection-requests'),
            headers: headers,
            body: jsonEncode({
              'allowConnectionRequests': allowConnectionRequests,
            }),
          )
          .timeout(requestTimeout);

      await _handleResponse(response);
      dev.log(
        'Connection request settings updated: $allowConnectionRequests',
        name: 'ConnectionApiService',
      );
    } catch (e) {
      dev.log(
        'Error updating connection request settings: $e',
        name: 'ConnectionApiService',
      );
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> getFollowersList() async {
    try {
      final response = await _handleResponse(
        await client
            .get(
              Uri.parse('$baseUrl/following/followers'),
              headers: await _getHeaders(),
            )
            .timeout(requestTimeout),
      );
      return List<Map<String, dynamic>>.from(jsonDecode(response.body));
    } catch (e) {
      throw Exception('Failed to get followers list: $e');
    }
  }

  void dispose() {
    client.close();
  }
}
