import 'dart:async';
import 'dart:convert';
import 'package:project/core/models/user.dart';
import 'package:project/features/auth/domain/auth_provider.dart' as auth;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:project/features/connections/conn_repo_interface.dart';
import 'package:project/presentation/profile_page/user_profile.dart';
import 'package:project/provider/connection_prov.dart';
import 'dart:developer' as dev;
import 'package:project/config/app_config.dart';
import 'package:project/provider/user_profile_prov.dart' as prof;

class ConnectionsRepositoryImpl implements ConnectionsRepository {
  final http.Client client;
  String baseUrl = AppConfig.apiUrl;
  final String? token;

  ConnectionsRepositoryImpl({
    required this.client,
    required this.baseUrl,
    this.token,
  });

  Map<String, String> get _headers {
    if (token == null) {
      dev.log(
        'Token is null when accessing headers',
        name: 'ConnectionsRepositoryImpl',
      );
      throw Exception('Authentication token is missing');
    }
    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
  }

  // Connection Management
  @override
  Future<Connection> acceptConnectionRequest(String connectionId) async {
    try {
      final response = await client
          .post(
            Uri.parse('$baseUrl/api/connections/$connectionId/accept'),
            headers: _headers,
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        return Connection(
          id: json['connectionRequest']['id'],
          from: json['connectionRequest']['requester_id'],
          to: json['connectionRequest']['receiver_id'],
          status: json['connectionRequest']['status'],
        );
      }
      throw Exception(
        'Failed to accept connection: ${response.statusCode} - ${response.body}',
      );
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<Connection> declineConnectionRequest(String connectionId) async {
    try {
      final response = await client
          .post(
            Uri.parse('$baseUrl/api/connections/$connectionId/decline'),
            headers: _headers,
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        return Connection(
          id: json['connectionRequest']['id'],
          from: json['connectionRequest']['requester_id'],
          to: json['connectionRequest']['receiver_id'],
          status: json['connectionRequest']['status'],
        );
      }
      throw Exception(
        'Failed to decline connection: ${response.statusCode} - ${response.body}',
      );
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<Connection>> getPendingConnections(String userId) async {
    try {
      final response = await client
          .get(Uri.parse('$baseUrl/api/connections/pending'), headers: _headers)
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final pendingRequests = json['pendingRequests'] as List<dynamic>? ?? [];
        return pendingRequests
            .map((item) => Connection.fromJson(item as Map<String, dynamic>))
            .toList();
      }
      throw Exception(
        'Failed to get pending connections: ${response.statusCode} - ${response.body}',
      );
    } catch (e) {
      rethrow;
    }
  }

  // Get all connection requests with their statuses
  Future<List<Connection>> getAllConnectionRequests() async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/api/connections/'),
        headers: {'Authorization': 'Bearer YOUR_TOKEN'}, // Add your auth token
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return (data['connections'] as List)
            .map(
              (conn) => Connection(
                id: conn['connectionId'] ?? conn['id'],
                from: conn['requester_id'] ?? conn['userId'],
                to: conn['receiver_id'] ?? conn['userId'],
                status: conn['status'],
              ),
            )
            .toList();
      }
      throw Exception('Failed to load connections: ${response.statusCode}');
    } catch (e) {
      throw Exception('Failed to load connections: $e');
    }
  }

  // Get user profile by ID
  Future<prof.UserProfileProv> getUserProfile(String userId) async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/api/users/$userId'),
        headers: {'Authorization': 'Bearer YOUR_TOKEN'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return prof.UserProfileProv(
          id: userId,
          name: '${data['firstName'] ?? ''} ${data['lastName'] ?? ''}'.trim(),
          bio: data['bio'] ?? data['headline'] ?? '',
          profileImagePath:
              data['profilePictureUrl'] ?? data['profileImagePath'],
          location: data['location'],
          workExperience:
              data['workExperience'] != null
                  ? List<Map<String, dynamic>>.from(data['workExperience'])
                  : [],
          education:
              data['education'] != null
                  ? List<Map<String, dynamic>>.from(data['education'])
                  : [],
          industry: data['industry'],
          profileVisits: data['profileVisits'] ?? 0,
          coverImagePath: data['coverImagePath'],
          skills:
              data['skills'] != null ? List<String>.from(data['skills']) : [],
        );
      }
      throw Exception('Failed to load user profile: ${response.statusCode}');
    } catch (e) {
      throw Exception('Failed to load user profile: $e');
    }
  }

  @override
  Future<List<Connection>> getAcceptedConnections(String userId) async {
    try {
      final response = await client
          .get(Uri.parse('$baseUrl/api/connections/'), headers: _headers)
          .timeout(const Duration(seconds: 30));
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final connections = json['connections'] as List<dynamic>? ?? [];
        return connections
            .map((item) => Connection.fromJson(item as Map<String, dynamic>))
            .toList();
      }
      throw Exception(
        'Failed to get accepted connections: ${response.statusCode} - ${response.body}',
      );
    } catch (e) {
      rethrow;
    }
  }
  // @override
  // Future<List<Connection>> getConnections() async {
  //   try {
  //     final response = await client.get(
  //       Uri.parse('$baseUrl/api/connections/'),
  //       headers: _headers,
  //     );
  //     dev.log('Get connections response: ${response.statusCode} ${response.body}',
  //         name: 'ConnectionsRepositoryImpl');
  //     return _handleConnectionListResponse(
  //       response,
  //       'Failed to fetch connections',
  //       'connections',
  //     );
  //   } catch (e) {
  //     dev.log('Error getting connections: $e',
  //         name: 'ConnectionsRepositoryImpl');
  //     rethrow;
  //   }
  // }

  @override
  @override
  Future<void> removeConnection(String connectionId) async {
    try {
      final response = await client.delete(
        Uri.parse('$baseUrl/api/connections/$connectionId'),
        headers: _headers,
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to remove connection: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> sendMessageRequestToNonConnection({
    required String receiverId,
    required String message,
  }) async {
    try {
      final response = await client.post(
        Uri.parse('$baseUrl/api/connections/users/$receiverId'),
        headers: _headers,
        body: jsonEncode({'message': message}),
      );

      dev.log(
        'Send message request response: ${response.statusCode} ${response.body}',
        name: 'ConnectionsRepositoryImpl',
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        return {
          'success': true,
          'message': json['message'] as String,
          'connectionRequest':
              json['connectionRequest'] as Map<String, dynamic>,
        };
      }
      throw Exception(
        'Failed to send message request: ${response.statusCode} - ${response.body}',
      );
    } catch (e) {
      dev.log(
        'Error sending message request: $e',
        name: 'ConnectionsRepositoryImpl',
      );
      rethrow;
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getPendingMessageRequests() async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/api/connections/pending'),
        headers: _headers,
      );

      dev.log(
        'Get pending message requests response: ${response.statusCode} ${response.body}',
        name: 'ConnectionsRepositoryImpl',
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        return (json['pendingRequests'] as List<dynamic>)
            .map((item) => item as Map<String, dynamic>)
            .toList();
      }
      throw Exception(
        'Failed to get pending message requests: ${response.statusCode}',
      );
    } catch (e) {
      dev.log(
        'Error getting pending message requests: $e',
        name: 'ConnectionsRepositoryImpl',
      );
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> acceptMessageRequest(String requestId) async {
    try {
      final response = await client.post(
        Uri.parse('$baseUrl/api/connections/$requestId/accept'),
        headers: _headers,
      );

      dev.log(
        'Accept message request response: ${response.statusCode} ${response.body}',
        name: 'ConnectionsRepositoryImpl',
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        return {
          'success': true,
          'message': json['message'] as String,
          'connectionRequest':
              json['connectionRequest'] as Map<String, dynamic>,
        };
      }
      throw Exception(
        'Failed to accept message request: ${response.statusCode}',
      );
    } catch (e) {
      dev.log(
        'Error accepting message request: $e',
        name: 'ConnectionsRepositoryImpl',
      );
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> declineMessageRequest(String requestId) async {
    try {
      final response = await client.post(
        Uri.parse('$baseUrl/api/connections/$requestId/decline'),
        headers: _headers,
      );

      dev.log(
        'Decline message request response: ${response.statusCode} ${response.body}',
        name: 'ConnectionsRepositoryImpl',
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        return {
          'success': true,
          'message': json['message'] as String,
          'connectionRequest':
              json['connectionRequest'] as Map<String, dynamic>,
        };
      }
      throw Exception(
        'Failed to decline message request: ${response.statusCode}',
      );
    } catch (e) {
      dev.log(
        'Error declining message request: $e',
        name: 'ConnectionsRepositoryImpl',
      );
      rethrow;
    }
  }

  // Connection Retrieval
  @override
  Future<List<Connection>> getConnections() async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/api/connections/'),
        headers: _headers,
      );

      dev.log(
        'Get connections response: ${response.statusCode} ${response.body}',
        name: 'ConnectionsRepositoryImpl',
      );

      return _handleConnectionListResponse(
        response,
        'Failed to fetch connections',
        'connections',
      );
    } catch (e) {
      dev.log(
        'Error getting connections: $e',
        name: 'ConnectionsRepositoryImpl',
      );
      rethrow;
    }
  }

  @override
  Future<List<Connection>> getPendingRequests() async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/api/connections/pending'),
        headers: _headers,
      );

      dev.log(
        'Get pending requests response: ${response.statusCode} ${response.body}',
        name: 'ConnectionsRepositoryImpl',
      );

      return _handleConnectionListResponse(
        response,
        'Failed to fetch pending requests',
        'pendingRequests',
      );
    } catch (e) {
      dev.log(
        'Error getting pending requests: $e',
        name: 'ConnectionsRepositoryImpl',
      );
      rethrow;
    }
  }

  @override
  Future<List<User>> getSentRequests() async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/api/connections/sent'),
        headers: _headers,
      );

      dev.log(
        'Get sent requests response: ${response.statusCode} ${response.body}',
        name: 'ConnectionsRepositoryImpl',
      );

      return _handleSentRequestsResponse(
        response,
        'Failed to fetch sent requests',
      );
    } catch (e) {
      dev.log(
        'Error getting sent requests: $e',
        name: 'ConnectionsRepositoryImpl',
      );
      rethrow;
    }
  }

  @override
  Future<List<Connection>> sendConnectionRequest(
    String userId,
    String message,
  ) async {
    try {
      final response = await client.post(
        Uri.parse('$baseUrl/api/connections/users/$userId'),
        headers: _headers,
        body: jsonEncode({'message': message}),
      );

      dev.log(
        'Send connection request response: ${response.statusCode} ${response.body}',
        name: 'ConnectionsRepositoryImpl',
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final connectionRequest = json['connectionRequest'];
        if (connectionRequest == null) {
          throw Exception('Missing connectionRequest in response');
        }
        return [
          Connection(
            id: connectionRequest['id'] as String,
            from: connectionRequest['requester_id'] as String,
            to: connectionRequest['receiver_id'] as String,
            status: connectionRequest['status'] as String,
          ),
        ];
      }
      throw Exception(
        'Failed to send connection request: ${response.statusCode}',
      );
    } catch (e) {
      dev.log(
        'Error sending connection request: $e',
        name: 'ConnectionsRepositoryImpl',
      );
      rethrow;
    }
  }

  // Follow Management
  @override
  Future<void> followUser(String userId) async {
    try {
      if (!RegExp(
        r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
      ).hasMatch(userId)) {
        throw Exception('Invalid user ID format');
      }

      final response = await client.post(
        Uri.parse('$baseUrl/api/following/users/$userId'),
        headers: _headers,
      );

      dev.log(
        'Follow user response: ${response.statusCode} ${response.body}',
        name: 'ConnectionsRepositoryImpl',
      );

      if (response.statusCode == 404) {
        throw Exception('User not found');
      } else if (response.statusCode == 401) {
        throw Exception('Authentication failed');
      } else if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception('Failed to follow user: ${response.body}');
      }
    } catch (e) {
      dev.log('Error following user: $e', name: 'ConnectionsRepositoryImpl');
      rethrow;
    }
  }

  @override
  Future<void> unfollowUser(String userId) async {
    try {
      final response = await client.delete(
        Uri.parse('$baseUrl/api/following/users/$userId'),
        headers: _headers,
      );

      dev.log(
        'Unfollow user response: ${response.statusCode} ${response.body}',
        name: 'ConnectionsRepositoryImpl',
      );

      if (response.statusCode == 404) {
        throw Exception('User not found or not currently being followed');
      } else if (response.statusCode != 200) {
        throw Exception('Failed to unfollow user: ${response.body}');
      }
    } catch (e) {
      dev.log('Error unfollowing user: $e', name: 'ConnectionsRepositoryImpl');
      rethrow;
    }
  }

  @override
  Future<List<Follow>> getFollowingList() async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/api/following/'),
        headers: _headers,
      );

      dev.log(
        'Get following list response: ${response.statusCode} ${response.body}',
        name: 'ConnectionsRepositoryImpl',
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as List<dynamic>;
        return json
            .map((item) => Follow.fromJson(item as Map<String, dynamic>))
            .toList();
      }
      throw Exception('Failed to get following list: ${response.statusCode}');
    } catch (e) {
      dev.log(
        'Error getting following list: $e',
        name: 'ConnectionsRepositoryImpl',
      );
      rethrow;
    }
  }

  @override
  Future<List<Follow>> getFollowersList() async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/api/following/followers'),
        headers: _headers,
      );

      dev.log(
        'Get followers list response: ${response.statusCode} ${response.body}',
        name: 'ConnectionsRepositoryImpl',
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as List<dynamic>;
        return json
            .map((item) => Follow.fromJson(item as Map<String, dynamic>))
            .toList();
      }
      throw Exception('Failed to get followers list: ${response.statusCode}');
    } catch (e) {
      dev.log(
        'Error getting followers list: $e',
        name: 'ConnectionsRepositoryImpl',
      );
      rethrow;
    }
  }

  // Block Management
  @override
  Future<Map<String, dynamic>> blockUser(String userId) async {
    try {
      final response = await client.post(
        Uri.parse('$baseUrl/api/users/$userId/block'),
        headers: _headers,
      );

      dev.log(
        'Block user response: ${response.statusCode} ${response.body}',
        name: 'ConnectionsRepositoryImpl',
      );

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);

        // Return the blocked user data in a consistent format
        return {
          'userId': userId,
          'message': jsonResponse['message'] ?? 'User blocked successfully',
          'blockedAt': DateTime.now().toIso8601String(),
        };
      } else {
        throw Exception('Failed to block user: ${response.statusCode}');
      }
    } catch (e) {
      dev.log('Error blocking user: $e', name: 'ConnectionsRepositoryImpl');
      throw Exception('Failed to block user: $e');
    }
  }

  @override
  Future<void> unblockUser(String userId) async {
    try {
      final response = await client.post(
        Uri.parse('$baseUrl/api/users/$userId/unblock'),
        headers: _headers,
      );

      dev.log(
        'Unblock user response: ${response.statusCode} ${response.body}',
        name: 'ConnectionsRepositoryImpl',
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to unblock user: ${response.statusCode}');
      }

      // Parse the response to ensure successful unblock
      final jsonResponse = json.decode(response.body);
      if (jsonResponse['message'] == null ||
          !jsonResponse['message'].toString().toLowerCase().contains(
            'success',
          )) {
        throw Exception('Failed to unblock user: ${jsonResponse['message']}');
      }
    } catch (e) {
      dev.log('Error unblocking user: $e', name: 'ConnectionsRepositoryImpl');
      throw Exception('Failed to unblock user: $e');
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getBlockedUsers() async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/api/users/me/blocked'),
        headers: _headers,
      );

      dev.log(
        'Get blocked users response: ${response.statusCode} ${response.body}',
        name: 'ConnectionsRepositoryImpl',
      );

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);

        // Convert the API response to a consistent format
        if (jsonResponse['blockedUsers'] is List) {
          return (jsonResponse['blockedUsers'] as List).map((user) {
            return {
              'userId': user['userId'],
              'user_name':
                  user['user_name'] ??
                  '${user['firstName']} ${user['lastName']}',
              'firstName': user['firstName'],
              'lastName': user['lastName'],
              'headline': user['headline'],
              'profilePictureUrl': user['profilePictureUrl'],
            };
          }).toList();
        } else {
          throw Exception('Invalid blocked users data format');
        }
      } else {
        throw Exception(
          'Failed to fetch blocked users: ${response.statusCode}',
        );
      }
    } catch (e) {
      dev.log(
        'Error getting blocked users: $e',
        name: 'ConnectionsRepositoryImpl',
      );
      throw Exception('Failed to fetch blocked users: $e');
    }
  }

  // Search Users
  @override
  Future<List<User>> searchUsers({
    String? query,
    String? filter,
    String? company,
    String? industry,
    String? jobTitle,
    String? location,
    String? skills,
  }) async {
    try {
      final queryParams = <String, String>{};

      switch (filter) {
        case 'Company':
          queryParams['company'] = query ?? '';
          break;
        case 'Industry':
          queryParams['industry'] = query ?? '';
          break;
        default:
          if (query != null) queryParams['q'] = query;
      }

      if (company != null) queryParams['company'] = company;
      if (industry != null) queryParams['industry'] = industry;

      final uri = Uri.parse(
        '$baseUrl/api/users/me/search',
      ).replace(queryParameters: queryParams);

      dev.log(
        'Searching users with URI: $uri',
        name: 'ConnectionsRepositoryImpl',
      );

      final response = await client.get(uri, headers: _headers);

      dev.log(
        'Search users response: ${response.statusCode} ${response.body}',
        name: 'ConnectionsRepositoryImpl',
      );

      return _handleUserListResponse(response, 'Failed to search users');
    } catch (e) {
      dev.log('Error searching users: $e', name: 'ConnectionsRepositoryImpl');
      throw Exception('Error searching users: ${e.toString()}');
    }
  }

  // Response Handlers
  Connection _handleConnectionResponse(
    http.Response response,
    String errorMessage,
    String expectedMessage,
  ) {
    if (response.statusCode == 200) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final message = json['message'] as String?;
      if (message != expectedMessage) {
        throw Exception('$errorMessage: Invalid message - $message');
      }
      final connectionRequest = json['connectionRequest'];
      if (connectionRequest == null) {
        throw Exception('$errorMessage: Missing connectionRequest field');
      }
      return Connection.fromJson(connectionRequest as Map<String, dynamic>);
    }
    throw Exception('$errorMessage: ${response.statusCode}');
  }

  List<Connection> _handleConnectionListResponse(
    http.Response response,
    String errorMessage,
    String fieldName,
  ) {
    if (response.statusCode == 200) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final connections = json[fieldName] as List<dynamic>?;
      return connections
              ?.map((item) => Connection.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [];
    }
    throw Exception('$errorMessage: ${response.statusCode}');
  }

  List<User> _handleUserListResponse(
    http.Response response,
    String errorMessage,
  ) {
    if (response.statusCode == 200) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final message = json['message'] as String?;
      if (message == null || !message.contains('successfully')) {
        throw Exception('$errorMessage: Invalid message - $message');
      }
      final users = json['users'] as List<dynamic>?;
      if (users == null) {
        throw Exception('$errorMessage: Missing users field');
      }
      return users
          .map((item) => User.fromJson(item as Map<String, dynamic>))
          .toList();
    }
    throw Exception('$errorMessage: ${response.statusCode} - ${response.body}');
  }

  List<User> _handleSentRequestsResponse(
    http.Response response,
    String errorMessage,
  ) {
    if (response.statusCode == 200) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final sentRequests = json['sentRequests'] as List<dynamic>?;
      if (sentRequests == null) {
        throw Exception('$errorMessage: Missing sentRequests field');
      }
      return sentRequests.map((item) {
        final data = item as Map<String, dynamic>;
        return User(
          id: data['user_id'] as String,
          name: '${data['first_name'] ?? ''} ${data['last_name'] ?? ''}'.trim(),
          email: '',
        );
      }).toList();
    }
    throw Exception('$errorMessage: ${response.statusCode} - ${response.body}');
  }

  List<Map<String, dynamic>> _handleBlockedUsersResponse(
    http.Response response,
    String errorMessage,
  ) {
    if (response.statusCode == 200) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final blockedUsers = json['blockedUsers'] as List<dynamic>?;
      if (blockedUsers == null) {
        throw Exception('$errorMessage: Missing blockedUsers field');
      }
      return blockedUsers.cast<Map<String, dynamic>>();
    }
    throw Exception('$errorMessage: ${response.statusCode} - ${response.body}');
  }

  Map<String, dynamic> _handleBlockUserResponse(
    http.Response response,
    String errorMessage,
  ) {
    if (response.statusCode == 200) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final message = json['message'] as String?;
      if (message == null || message != 'User blocked successfully.') {
        throw Exception('$errorMessage: Invalid message - $message');
      }
      return json;
    }
    throw Exception('$errorMessage: ${response.statusCode} - ${response.body}');
  }

  @override
  void dispose() {
    client.close();
  }

  @override
  Future<List<Follow>> getFollows() async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/api/following/'),
        headers: _headers,
      );

      dev.log(
        'Get follows response: ${response.statusCode} ${response.body}',
        name: 'ConnectionsRepositoryImpl',
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as List<dynamic>;
        return json
            .map((item) => Follow.fromJson(item as Map<String, dynamic>))
            .toList();
      }
      throw Exception(
        'Failed to get follows: ${response.statusCode} - ${response.body}',
      );
    } catch (e) {
      dev.log('Error getting follows: $e', name: 'ConnectionsRepositoryImpl');
      rethrow;
    }
  }
}

final followsProvider = FutureProvider<List<Follow>>((ref) async {
  final repository = await ref.watch(connectionRepositoryProvider.future);
  return repository.getFollows();
});

final connectionRepositoryProvider = FutureProvider<ConnectionsRepository>((
  ref,
) async {
  final authTokenAsyncValue = ref.watch(auth.authTokenProvider);

  String? authToken;
  try {
    authToken = await authTokenAsyncValue;
  } catch (error, stack) {
    dev.log(
      'Error retrieving auth token: $error',
      name: 'connectionRepositoryProvider',
    );
    throw Exception('Failed to retrieve auth token: $error');
  }

  if (authToken == null) {
    dev.log('Auth token is null', name: 'connectionRepositoryProvider');
    throw Exception('Authentication token is missing');
  }

  dev.log('Auth token retrieved', name: 'connectionRepositoryProvider');

  return ConnectionsRepositoryImpl(
    client: http.Client(),
    baseUrl: AppConfig.apiUrl,
    token: authToken,
  );
});
