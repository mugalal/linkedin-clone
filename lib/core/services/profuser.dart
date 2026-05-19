import 'dart:async';
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:project/config/app_config.dart';
import 'package:project/core/services/auth_service.dart';
import 'package:project/provider/profile_provider.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:project/features/messaging_comm/data/models/conversation.dart';
import 'package:project/features/messaging_comm/data/models/messages_request.dart';
import 'package:project/features/messaging_comm/data/models/message.dart';
import 'package:project/features/auth/domain/auth_provider.dart';
import 'dart:developer' as dev;
import 'package:jwt_decoder/jwt_decoder.dart'; // Import UserSessionService

class ApiService {
  final String baseUrl = AppConfig.apiUrl;
  static String wsBaseUrl = AppConfig.apiUrl;
  static const String cloudinaryUploadUrl =
      'https://api.cloudinary.com/v1_1/dstkcosby/image/upload';
  static const String cloudinaryUploadPreset = 'my_presets';

  final Ref ref;
  IO.Socket? _socket;
  String? _userId;
  late String token = '';
  final _newMessageController = StreamController<Message>.broadcast();
  final _messageRequestController =
      StreamController<MessageRequest>.broadcast();
  final _typingStatusController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _readStatusController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _unseenCountController = StreamController<int>.broadcast();
  final Set<String> _blockedUsers = {};
  final UserSessionService _userSessionService =
      UserSessionService(); // Initialize UserSessionService

  bool get isConnected => _socket?.connected ?? false;

  Stream<Message> get onNewMessage => _newMessageController.stream;
  Stream<MessageRequest> get onMessageRequest =>
      _messageRequestController.stream;
  Stream<Map<String, dynamic>> get onTypingStatus =>
      _typingStatusController.stream;
  Stream<Map<String, dynamic>> get onReadStatus => _readStatusController.stream;
  Stream<int> get onUnseenCount => _unseenCountController.stream;

  ApiService(this.ref);

  Future<void> _initializeToken() async {
    try {
      final authState = ref.read(authProvider);
      if (authState.isAuthenticated && authState.user != null) {
        final newToken = await ref.read(authRepositoryProvider).getToken();
        if (newToken != null) {
          token = newToken;
          dev.log(
            'Initialized ApiService with token: $token',
            name: 'ApiService',
          );
        } else {
          dev.log('Warning: Token is empty or null', name: 'ApiService');
          token = '';
        }
      } else {
        dev.log('User not authenticated', name: 'ApiService');
        token = '';
      }
    } catch (e) {
      dev.log('Error initializing token: $e', name: 'ApiService');
      token = '';
    }
  }

  void _extractUserIdFromToken() {
    try {
      if (token.isNotEmpty) {
        final decodedToken = JwtDecoder.decode(token);
        _userId = decodedToken['id']?.toString();
        if (_userId == null) {
          dev.log(
            'Error: userId not found in JWT token payload: $decodedToken',
            name: 'ApiService',
          );
          throw Exception('userId not found in JWT token');
        }
        dev.log('Extracted userId from JWT: $_userId', name: 'ApiService');
      } else {
        dev.log('Cannot extract userId: Token is empty', name: 'ApiService');
        throw Exception('Token is empty');
      }
    } catch (e) {
      dev.log('Error decoding JWT token: $e', name: 'ApiService');
      throw Exception('Failed to decode JWT token: $e');
    }
  }

  Future<bool> _validateToken() async {
    if (token.isEmpty) {
      return false;
    }
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/users/me'),
        headers: {'Authorization': 'Bearer $token'},
      );
      return response.statusCode == 200;
    } catch (e) {
      dev.log('Token validation failed: $e', name: 'ApiService');
      return false;
    }
  }

  Future<void> _refreshTokenIfNeeded() async {
    if (!(await _validateToken())) {
      final authNotifier = ref.read(authProvider.notifier);
      await authNotifier.rehydrateUser();
      final newToken = await ref.read(authRepositoryProvider).getToken();
      if (newToken == null) {
        throw Exception(
          'Authentication failed: Session expired. Please log in again.',
        );
      }
      token = newToken;
      _extractUserIdFromToken();
      dev.log('Token refreshed: $token', name: 'ApiService');
    }
  }

  Future<List<ProfileState>> getBlockedUsers(String userId) async {
    try {
      await _refreshTokenIfNeeded();
      // Use UserSessionService to fetch blocked users
      final blockedUsersData = await _userSessionService.getBlockedUsers();

      // Map the response to List<ProfileState>
      return blockedUsersData.map((user) {
        return ProfileState(
          userId: user['id'] as String,
          userName: user['userName'] as String? ?? '',
          firstName: user['firstName'] as String? ?? '',
          lastName: user['lastName'] as String? ?? '',
        );
      }).toList();
    } catch (e) {
      dev.log('Error fetching blocked users: $e', name: 'ApiService');
      throw Exception('Failed to fetch blocked users: $e');
    }
  }

  Future<Map<String, dynamic>> sendConnectionRequest(String receiverId) async {
    try {
      await _refreshTokenIfNeeded();
      final response = await http.post(
        Uri.parse('$baseUrl/api/connections/users/$receiverId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'Failed to send connection request: ${response.statusCode}',
        );
      }
    } catch (e) {
      dev.log('Error sending connection request: $e', name: 'ApiService');
      throw Exception('Failed to send connection request: $e');
    }
  }

  Future<Map<String, dynamic>> acceptConnectionRequest(
    String connectionId,
  ) async {
    try {
      await _refreshTokenIfNeeded();
      final response = await http.post(
        Uri.parse('$baseUrl/api/connections/$connectionId/accept'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to accept connection: ${response.statusCode}');
      }
    } catch (e) {
      dev.log('Error accepting connection: $e', name: 'ApiService');
      throw Exception('Failed to accept connection: $e');
    }
  }

  /// Declines a pending connection request
  Future<Map<String, dynamic>> declineConnectionRequest(
    String connectionId,
  ) async {
    try {
      await _refreshTokenIfNeeded();
      final response = await http.post(
        Uri.parse('$baseUrl/api/connections/$connectionId/decline'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to decline connection: ${response.statusCode}');
      }
    } catch (e) {
      dev.log('Error declining connection: $e', name: 'ApiService');
      throw Exception('Failed to decline connection: $e');
    }
  }

  /// Removes an existing connection
  Future<void> removeConnection(String connectionId) async {
    try {
      await _refreshTokenIfNeeded();
      final response = await http.delete(
        Uri.parse('$baseUrl/api/connections/$connectionId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to remove connection: ${response.statusCode}');
      }
    } catch (e) {
      dev.log('Error removing connection: $e', name: 'ApiService');
      throw Exception('Failed to remove connection: $e');
    }
  }

  /// Gets a list of all connections
  Future<List<Map<String, dynamic>>> getConnections() async {
    try {
      await _refreshTokenIfNeeded();
      final response = await http.get(
        Uri.parse('$baseUrl/api/connections/'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return List<Map<String, dynamic>>.from(data['connections'] ?? []);
      } else {
        throw Exception('Failed to get connections: ${response.statusCode}');
      }
    } catch (e) {
      dev.log('Error getting connections: $e', name: 'ApiService');
      throw Exception('Failed to get connections: $e');
    }
  }

  /// Gets a list of pending connection requests
  Future<List<Map<String, dynamic>>> getPendingConnectionRequests() async {
    try {
      await _refreshTokenIfNeeded();
      final response = await http.get(
        Uri.parse('$baseUrl/api/connections/pending'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return List<Map<String, dynamic>>.from(data['pendingRequests'] ?? []);
      } else {
        throw Exception(
          'Failed to get pending requests: ${response.statusCode}',
        );
      }
    } catch (e) {
      dev.log('Error getting pending requests: $e', name: 'ApiService');
      throw Exception('Failed to get pending requests: $e');
    }
  }

  /// Gets a list of sent connection requests
  Future<List<Map<String, dynamic>>> getSentConnectionRequests() async {
    try {
      await _refreshTokenIfNeeded();
      final response = await http.get(
        Uri.parse('$baseUrl/api/connections/sent'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return List<Map<String, dynamic>>.from(data['sentRequests'] ?? []);
      } else {
        throw Exception('Failed to get sent requests: ${response.statusCode}');
      }
    } catch (e) {
      dev.log('Error getting sent requests: $e', name: 'ApiService');
      throw Exception('Failed to get sent requests: $e');
    }
  }

  /// Follows a user
  Future<Map<String, dynamic>> followUser(String userId) async {
    try {
      await _refreshTokenIfNeeded();
      final response = await http.post(
        Uri.parse('$baseUrl/api/following/users/$userId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to follow user: ${response.statusCode}');
      }
    } catch (e) {
      dev.log('Error following user: $e', name: 'ApiService');
      throw Exception('Failed to follow user: $e');
    }
  }

  /// Unfollows a user
  Future<Map<String, dynamic>> unfollowUser(String userId) async {
    try {
      await _refreshTokenIfNeeded();
      final response = await http.delete(
        Uri.parse('$baseUrl/api/following/users/$userId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to unfollow user: ${response.statusCode}');
      }
    } catch (e) {
      dev.log('Error unfollowing user: $e', name: 'ApiService');
      throw Exception('Failed to unfollow user: $e');
    }
  }

  /// Gets a list of users the current user is following
  Future<List<Map<String, dynamic>>> getFollowing() async {
    try {
      await _refreshTokenIfNeeded();
      final response = await http.get(
        Uri.parse('$baseUrl/api/following/'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        return List<Map<String, dynamic>>.from(jsonDecode(response.body));
      } else {
        throw Exception('Failed to get following list: ${response.statusCode}');
      }
    } catch (e) {
      dev.log('Error getting following list: $e', name: 'ApiService');
      throw Exception('Failed to get following list: $e');
    }
  }

  /// Gets a list of followers
  Future<List<Map<String, dynamic>>> getFollowers() async {
    try {
      await _refreshTokenIfNeeded();
      final response = await http.get(
        Uri.parse('$baseUrl/api/following/followers'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        return List<Map<String, dynamic>>.from(jsonDecode(response.body));
      } else {
        throw Exception('Failed to get followers list: ${response.statusCode}');
      }
    } catch (e) {
      dev.log('Error getting followers list: $e', name: 'ApiService');
      throw Exception('Failed to get followers list: $e');
    }
  }

  Future<List<Map<String, dynamic>>> searchUsers(
    String query, [
    String? userId,
  ]) async {
    try {
      await _refreshTokenIfNeeded();
      if (token.isEmpty) {
        throw Exception(
          'Authentication failed: No token available. Please log in again.',
        );
      }

      dev.log(
        'Searching users with query: $query, token: $token',
        name: 'ApiService',
      );

      final uri = Uri.parse(
        '$baseUrl/api/users/me/search',
      ).replace(queryParameters: {'q': query});

      final headers = {'Authorization': 'Bearer $token'};
      dev.log(
        'Sending request to $uri with headers: $headers',
        name: 'ApiService',
      );

      final response = await http.get(uri, headers: headers);

      dev.log(
        'Response status: ${response.statusCode}, body: ${response.body}',
        name: 'ApiService',
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['users'] == null) {
          dev.log('API returned null users array: $data', name: 'ApiService');
          return [];
        }
        final List<dynamic> users = data['users'];
        return users.cast<Map<String, dynamic>>();
      } else if (response.statusCode == 401 || response.statusCode == 403) {
        throw Exception('Authentication failed: Please log in again.');
      } else {
        dev.log(
          'Search users failed: ${response.statusCode}, ${response.body}',
          name: 'ApiService',
        );
        throw Exception('Failed to search users: ${response.statusCode}');
      }
    } catch (e) {
      dev.log('Exception in searchUsers: $e', name: 'ApiService');
      if (e.toString().contains('Authentication failed')) {
        rethrow;
      }
      throw Exception('Error searching users: $e');
    }
  }

  Future<bool> _attemptReconnect(int maxAttempts, Duration delay) async {
    int attempts = 0;
    while (attempts < maxAttempts) {
      if (_socket != null && _socket!.connected) {
        dev.log(
          'WebSocket reconnected successfully after $attempts attempts',
          name: 'ApiService',
        );
        return true;
      }

      dev.log(
        'Attempting to reconnect WebSocket (attempt ${attempts + 1}/$maxAttempts)',
        name: 'ApiService',
      );
      _socket?.connect();

      await Future.delayed(delay);
      attempts++;
    }

    dev.log(
      'Failed to reconnect WebSocket after $maxAttempts attempts',
      name: 'ApiService',
    );
    return false;
  }

  void connect(String token, String userId) {
    this.token = token; // Update the token when connect is called
    _userId = userId;
    dev.log(
      'ApiService initialized with token: $token, userId: $userId',
      name: 'ApiService',
    );
    if (token.isEmpty) {
      throw Exception('Token is empty or null in ApiService');
    }

    _socket = IO.io(wsBaseUrl, <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': false,
      'auth': {'token': token},
      'query': {'userId': userId},
    });

    _socket!.onConnect((_) {
      dev.log('WebSocket connected', name: 'ApiService');
      dev.log(
        'Emitting join_room event for userId: $_userId',
        name: 'ApiService',
      );
      _socket!.emit('join_room', _userId);
    });

    _socket!.onDisconnect((_) {
      dev.log(
        'WebSocket disconnected, attempting reconnect',
        name: 'ApiService',
      );
      _attemptReconnect(3, Duration(seconds: 2));
    });

    _socket!.on('join_room_success', (data) {
      final roomId = data['roomId'] as String?;
      dev.log('Successfully joined room: $roomId', name: 'ApiService');
    });

    // _socket!.on('createTextMessageResponse', (data) {
    //   final messageData = data as Map<String, dynamic>;
    //   final senderId = messageData['senderId'] as String? ?? (messageData['isSender'] ? _userId! : 'unknown');
    //   final receiverId = messageData['receiverId'] as String? ?? (messageData['isSender'] ? 'unknown' : _userId!);
    //   final conversationId = messageData['isSender'] ? receiverId : senderId;

    //   if (senderId == 'unknown' || receiverId == 'unknown' || conversationId == 'unknown') {
    //     dev.log('Error: Missing senderId, receiverId, or conversationId in createTextMessageResponse: $messageData', name: 'ApiService');
    //     return;
    //   }

    //   final message = Message(
    //     id: messageData['id'] as String,
    //     senderId: messageData['senderId'] as String,
    //     receiverId: messageData['receiverId'] as String,
    //     conversationId: messageData['isSender'] ? messageData['receiverId'] : messageData['senderId'],
    //     content: messageData['content'] as String,
    //     mediaUrl: null,
    //     mediaType: null,
    //     fileName: null,
    //     timestamp: DateTime.parse(messageData['sent_at'] as String),
    //   );
    //   _newMessageController.add(message);
    // });

    // _socket!.on('createMediaMessageResponse', (data) {
    //   final messageData = data as Map<String, dynamic>;
    //   final receiverId = messageData['receiverId'] as String;
    //   final message = Message(
    //     id: messageData['id'] as String,
    //     senderId: _userId!,
    //     receiverId: receiverId,
    //     conversationId: receiverId,
    //     content: '',
    //     mediaUrl: messageData['media_url'] as String,
    //     mediaType: messageData['media_type'] as String,
    //     fileName: messageData['fileName'] as String?,
    //     timestamp: DateTime.parse(messageData['sent_at'] as String),
    //   );
    //   _newMessageController.add(message);
    // });

    _socket!.on('newConversation', (data) {
      dev.log('New conversation received: $data', name: 'ApiService');
    });

    _socket!.on('getAllRequestsResponse', (data) {
      final requestData = data as List<dynamic>;
      final messageRequests =
          requestData
              .map(
                (json) => MessageRequest(
                  requestId: json['id'] as String,
                  senderId: json['participants'][0]['id'] as String,
                  receiverId: _userId!,
                  content: json['lastMessage'] as String,
                  timestamp: DateTime.parse(json['timestamp'] as String),
                ),
              )
              .toList();
      for (var request in messageRequests) {
        _messageRequestController.add(request);
      }
    });

    // _socket!.on('acceptthisRequestResponse', (data) {
    //   final messageData = data as List<dynamic>;
    //   final message = Message(
    //     id: messageData[0]['id'] as String,
    //     senderId: messageData[0]['sender_id'] as String,
    //     receiverId: messageData[0]['receiver_id'] as String,
    //     conversationId: messageData[0]['receiver_id'] == _userId ? messageData[0]['sender_id'] as String : messageData[0]['receiver_id'] as String,
    //     content: messageData[0]['content'] as String,
    //     mediaUrl: null,
    //     mediaType: null,
    //     fileName: null,
    //     timestamp: DateTime.parse(messageData[0]['sent_at'] as String),
    //   );
    //   _newMessageController.add(message);
    // });

    _socket!.on('receive_typing', (data) {
      final typingData = data as Map<String, dynamic>;
      _typingStatusController.add(typingData);
    });

    _socket!.on('getLastMessageReadStatusResponse', (data) {
      final readStatusData = data as Map<String, dynamic>;
      _readStatusController.add(readStatusData);
    });

    _socket!.on('getUnreadMessageCountResponse', (data) {
      final unseenCount = data as int;
      _unseenCountController.add(unseenCount);
    });

    _socket!.onConnectError((data) => print('Connect error: $data'));
    _socket!.onDisconnect((_) => print('WebSocket disconnected'));
    _socket!.onError((data) => print('Error: $data'));

    _socket!.connect();
  }

  Future<String> uploadToCloudinary(String fileBase64, String fileName) async {
    try {
      final uri = Uri.parse(cloudinaryUploadUrl);
      final request =
          http.MultipartRequest('POST', uri)
            ..fields['upload_preset'] = cloudinaryUploadPreset
            ..fields['file'] = fileBase64;

      final response = await request.send();
      final responseData = await http.Response.fromStream(response);

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(responseData.body);
        return jsonResponse['secure_url'] as String;
      } else {
        throw Exception('Failed to upload to Cloudinary: ${responseData.body}');
      }
    } catch (e) {
      throw Exception('Cloudinary upload error: $e');
    }
  }

  // Future<void> sendMessage(
  //   String connectionId,
  //   String content,
  //   String contentType, {
  //   String? mediaUrl,
  //   String? fileName,
  // }) async {
  //   try {
  //     // Validate token before sending the message
  //     await _refreshTokenIfNeeded();

  //     // Check WebSocket connection and reconnect if needed
  //     if (_socket == null || !_socket!.connected) {
  //       dev.log('WebSocket not connected, attempting to reconnect', name: 'ApiService');
  //       if (_userId == null || token.isEmpty) {
  //         throw Exception('User ID or token is missing. Please log in again.');
  //       }
  //       connect(token, _userId!);
  //       // Wait for the connection to establish
  //       final reconnected = await _attemptReconnect(3, Duration(seconds: 2));
  //       if (!reconnected) {
  //         throw Exception('Failed to reconnect WebSocket');
  //       }
  //     }

  //     final isBlockedByRecipient = await isUserBlocked(connectionId);
  //     if (isBlockedByRecipient) {
  //       throw Exception('You are blocked by this user and cannot send messages.');
  //     }

  //     if (contentType == 'text') {
  //       await _emitAndListen<void>(
  //         event: 'createTextMessage',
  //         data: {
  //           'senderId': _userId,
  //           'receiverId': connectionId,
  //           'content': content,
  //         },
  //         responseEvent: 'createTextMessageResponse',
  //         parser: (data) {
  //           dev.log('Parsed createTextMessageResponse: $data', name: 'ApiService');
  //           final messageData = data as Map<String, dynamic>;
  //           final message = Message(
  //             id: messageData['id'] as String,
  //             senderId: messageData['senderId'] as String,
  //             receiverId: messageData['receiverId'] as String,
  //             conversationId: messageData['isSender'] ? messageData['receiverId'] : messageData['senderId'],
  //             content: messageData['content'] as String,
  //             mediaUrl: null,
  //             mediaType: null,
  //             fileName: null,
  //             timestamp: DateTime.parse(messageData['sent_at'] as String),
  //           );
  //           _newMessageController.add(message);
  //         },
  //       );
  //     } else {
  //       dev.log('Sending media message to $connectionId', name: 'ApiService');
  //       await _emitAndListen<void>(
  //         event: 'createMediaMessage',
  //         data: {
  //           'senderId': _userId,
  //           'receiverId': connectionId,
  //           'mediaUrl': mediaUrl,
  //           'mediaType': contentType,
  //           'fileName': fileName,
  //         },
  //         responseEvent: 'createMediaMessageResponse',
  //         parser: (data) {
  //           dev.log('Parsed createMediaMessageResponse: $data', name: 'ApiService');
  //           final messageData = data as Map<String, dynamic>;
  //           final message = Message(
  //             id: messageData['id'] as String,
  //             senderId: _userId!,
  //             receiverId: messageData['receiverId'] as String,
  //             conversationId: messageData['receiverId'] as String,
  //             content: '',
  //             mediaUrl: messageData['media_url'] as String,
  //             mediaType: messageData['media_type'] as String,
  //             fileName: messageData['fileName'] as String?,
  //             timestamp: DateTime.parse(messageData['sent_at'] as String),
  //           );
  //           _newMessageController.add(message);
  //         },
  //       );
  //     }
  //   } catch (e) {
  //     dev.log('Error sending message: $e', name: 'ApiService');
  //     throw Exception('Failed to send message: $e');
  //   }
  // }

  Future<void> sendMessageRequest(String receiverId, String content) async {
    try {
      await _refreshTokenIfNeeded();
      await _emitAndListen<void>(
        event: 'createTextMessage',
        data: {
          'senderId': _userId,
          'receiverId': receiverId,
          'content': content,
        },
        responseEvent: 'createTextMessageResponse',
        parser: (_) {},
      );
    } catch (e) {
      dev.log('Error sending message request: $e', name: 'ApiService');
      throw Exception('Failed to send message request: $e');
    }
  }

  // Future<List<Message>> fetchMessages(String connectionId) async {
  //   try {
  //     await _refreshTokenIfNeeded();
  //     return await _emitAndListen<List<Message>>(
  //       event: 'getConversationBetweenUsers',
  //       data: {
  //         'userId1': _userId,
  //         'userId2': connectionId,
  //       },
  //       responseEvent: 'getConversationBetweenUsersResponse',
  //       parser: (data) {
  //         dev.log('Received getConversationBetweenUsersResponse: $data', name: 'ApiService');
  //         final List<dynamic> messagesData = data;
  //         return messagesData.map((json) => Message(
  //           id: json['id'] as String,
  //           senderId: json['sender_id'] as String,
  //           receiverId: json['receiver_id'] as String,
  //           conversationId: json['receiver_id'] == _userId ? json['sender_id'] as String : json['receiver_id'] as String,
  //           content: json['content'] as String? ?? '',
  //           mediaUrl: json['media_url'] as String?,
  //           mediaType: json['media_type'] as String?,
  //           fileName: null,
  //           timestamp: DateTime.parse(json['sent_at'] as String),
  //         )).toList();
  //       },
  //     );
  //   } catch (e) {
  //     dev.log('Error fetching messages: $e', name: 'ApiService');
  //     return [];
  //   }
  // }

  Future<List<Map<String, dynamic>>> fetchConversationParticipants(
    List<String> userIds,
  ) async {
    try {
      await _refreshTokenIfNeeded();
      return await _emitAndListen<List<Map<String, dynamic>>>(
        event: 'getConversationParticipants',
        data: userIds,
        responseEvent: 'getConversationParticipantsResponse',
        parser: (data) => List<Map<String, dynamic>>.from(data),
      );
    } catch (e) {
      dev.log(
        'Error fetching conversation participants: $e',
        name: 'ApiService',
      );
      throw Exception('Failed to fetch conversation participants: $e');
    }
  }

  Future<List<Conversation>> fetchConversations() async {
    try {
      await _refreshTokenIfNeeded();
      return await _emitAndListen<List<Conversation>>(
        event: 'getAllConversationsForUser',
        data: _userId,
        responseEvent: 'getAllConversationsForUserResponse',
        parser: (data) {
          final List<dynamic> conversationsData = data;
          return conversationsData.map((json) {
            final participant = json['participants'][0];
            return Conversation(
              id: json['id'] as String,
              connectionId: participant['id'] as String,
              connectionName:
                  '${participant['firstName']} ${participant['lastName']}'
                      .trim(),
              profilePictureUrl: json['profilePicture'] as String?,
              lastMessage: json['lastMessage'] as String,
              lastMessageTime: DateTime.parse(json['timestamp'] as String),
              unreadCount: 0,
              folderId: null,
            );
          }).toList();
        },
      );
    } catch (e) {
      dev.log('Error fetching conversations: $e', name: 'ApiService');
      throw Exception('Failed to fetch conversations: $e');
    }
  }

  Future<List<MessageRequest>> fetchMessageRequests() async {
    try {
      await _refreshTokenIfNeeded();
      return await _emitAndListen<List<MessageRequest>>(
        event: 'getAllRequests',
        data: _userId,
        responseEvent: 'getAllRequestsResponse',
        parser: (data) {
          final List<dynamic> requestsData = data;
          return requestsData
              .map(
                (json) => MessageRequest(
                  requestId: json['id'] as String,
                  senderId: json['participants'][0]['id'] as String,
                  receiverId: _userId!,
                  content: json['lastMessage'] as String,
                  timestamp: DateTime.parse(json['timestamp'] as String),
                ),
              )
              .toList();
        },
      );
    } catch (e) {
      dev.log('Error fetching message requests: $e', name: 'ApiService');
      throw Exception('Failed to fetch message requests: $e');
    }
  }

  Future<void> acceptMessageRequest(String requestId) async {
    try {
      await _refreshTokenIfNeeded();
      final request = (await fetchMessageRequests()).firstWhere(
        (req) => req.requestId == requestId,
      );
      await _emitAndListen<void>(
        event: 'acceptthisRequest',
        data: {'userId1': request.receiverId, 'userId2': request.senderId},
        responseEvent: 'acceptthisRequestResponse',
        parser: (_) {},
      );
    } catch (e) {
      dev.log('Error accepting message request: $e', name: 'ApiService');
      throw Exception('Failed to accept message request: $e');
    }
  }

  Future<void> declineMessageRequest(String requestId) async {
    try {
      await _refreshTokenIfNeeded();
      final request = (await fetchMessageRequests()).firstWhere(
        (req) => req.requestId == requestId,
      );
      await _emitAndListen<void>(
        event: 'declinehisRequest',
        data: {'userId1': request.receiverId, 'userId2': request.senderId},
        responseEvent: 'declinehisRequestResponse',
        parser: (_) {},
      );
    } catch (e) {
      dev.log('Error declining message request: $e', name: 'ApiService');
      throw Exception('Failed to decline message request: $e');
    }
  }

  Future<void> sendTypingStatus(String connectionId, bool isTyping) async {
    try {
      if (_socket == null || !_socket!.connected) {
        throw Exception('WebSocket not connected');
      }
      _socket!.emit('typing', {
        'senderId': _userId,
        'receiverId': connectionId,
        'isTyping': isTyping,
      });
    } catch (e) {
      dev.log('Error sending typing status: $e', name: 'ApiService');
      throw Exception('Failed to send typing status: $e');
    }
  }

  Future<Map<String, dynamic>> fetchTypingStatus(String connectionId) async {
    try {
      await _refreshTokenIfNeeded();
      return await _emitAndListen<Map<String, dynamic>>(
        event: 'get_typing_status',
        data: {'senderId': _userId, 'receiverId': connectionId},
        responseEvent: 'typing_status',
        parser: (data) => data as Map<String, dynamic>,
      );
    } catch (e) {
      dev.log('Error fetching typing status: $e', name: 'ApiService');
      throw Exception('Failed to fetch typing status: $e');
    }
  }

  Future<void> markAsRead(String otherUserId) async {
    try {
      await _refreshTokenIfNeeded();
      await _emitAndListen<void>(
        event: 'markConversationAsRead',
        data: {'userId1': _userId, 'userId2': otherUserId},
        responseEvent: 'markConversationAsReadResponse',
        parser: (_) {},
      );
    } catch (e) {
      dev.log('Error marking as read: $e', name: 'ApiService');
      throw Exception('Failed to mark as read: $e');
    }
  }

  Future<void> markAsUnread(String otherUserId) async {
    try {
      await _refreshTokenIfNeeded();
      await _emitAndListen<void>(
        event: 'markConversationAsUnread',
        data: {'userId1': _userId, 'userId2': otherUserId},
        responseEvent: 'markConversationAsUnreadResponse',
        parser: (_) {},
      );
    } catch (e) {
      dev.log('Error marking as unread: $e', name: 'ApiService');
      throw Exception('Failed to mark as unread: $e');
    }
  }

  Future<int> getUnseenCount() async {
    try {
      await _refreshTokenIfNeeded();
      return await _emitAndListen<int>(
        event: 'getUnreadMessageCount',
        data: _userId,
        responseEvent: 'getUnreadMessageCountResponse',
        parser: (data) => data as int,
      );
    } catch (e) {
      dev.log('Error getting unseen count: $e', name: 'ApiService');
      throw Exception('Failed to get unseen count: $e');
    }
  }

  Future<Map<String, dynamic>> getReadStatus(String otherUserId) async {
    try {
      await _refreshTokenIfNeeded();
      return await _emitAndListen<Map<String, dynamic>>(
        event: 'getLastMessageReadStatus',
        data: {'userId1': _userId, 'userId2': otherUserId},
        responseEvent: 'getLastMessageReadStatusResponse',
        parser: (data) => data as Map<String, dynamic>,
      );
    } catch (e) {
      dev.log('Error getting read status: $e', name: 'ApiService');
      throw Exception('Failed to get read status: $e');
    }
  }

  Future<T> _emitAndListen<T>({
    required String event,
    required dynamic data,
    required String responseEvent,
    required T Function(dynamic) parser,
  }) async {
    if (_socket == null || !_socket!.connected) {
      throw Exception('WebSocket not connected');
    }

    final completer = Completer<T>();
    _socket!.once(responseEvent, (response) {
      try {
        final result = parser(response);
        completer.complete(result);
      } catch (e) {
        dev.log('Error parsing $responseEvent: $e', name: 'ApiService');
        completer.completeError(e);
      }
    });

    dev.log('Emitting event: $event, data: $data', name: 'ApiService');
    _socket!.emit(event, data);
    return completer.future.timeout(
      const Duration(seconds: 10),
      onTimeout: () {
        dev.log('Timeout waiting for $responseEvent', name: 'ApiService');
        throw TimeoutException(
          'Operation timed out waiting for $responseEvent',
        );
      },
    );
  }

  Future<void> blockUser(String userId) async {
    _blockedUsers.add(userId);
  }

  Future<void> unblockUser(String userId) async {
    _blockedUsers.remove(userId);
  }

  Future<bool> isUserBlocked(String userId) async {
    return _blockedUsers.contains(userId);
  }

  void disconnect() {
    _socket?.disconnect();
    _socket?.dispose();
    _newMessageController.close();
    _messageRequestController.close();
    _typingStatusController.close();
    _readStatusController.close();
    _unseenCountController.close();
    _blockedUsers.clear();
  }
}

final apiServiceProvider = Provider<ApiService>((ref) {
  return ApiService(ref);
});
