import 'dart:async';
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:project/features/messaging_comm/data/models/conversation.dart';
import 'package:project/features/messaging_comm/data/models/messages_request.dart';
import 'package:project/features/messaging_comm/data/models/message.dart';
import 'package:project/features/auth/domain/auth_provider.dart';
import 'dart:developer' as dev;
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:project/config/app_config.dart';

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
  final _connectionStatusController = StreamController<bool>.broadcast();
  final Set<String> _blockedUsers = {};

  bool get isConnected => _socket?.connected ?? false;

  Stream<Message> get onNewMessage => _newMessageController.stream;
  Stream<MessageRequest> get onMessageRequest =>
      _messageRequestController.stream;
  Stream<Map<String, dynamic>> get onTypingStatus =>
      _typingStatusController.stream;
  Stream<Map<String, dynamic>> get onReadStatus => _readStatusController.stream;
  Stream<int> get onUnseenCount => _unseenCountController.stream;
  Stream<bool> get onConnectionStatus => _connectionStatusController.stream;

  ApiService(this.ref) {
    _initializeToken();
  }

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
        _connectionStatusController.add(true);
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
    _connectionStatusController.add(false);
    return false;
  }

  void connect(String token, String userId) {
    this.token = token;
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
      _connectionStatusController.add(true);
      dev.log(
        'Emitting join_room event for userId: $_userId',
        name: 'ApiService',
      );
      _socket!.emit('join_room', _userId);

      // Request initial unread count when connected
      getUnseenCount();
    });

    _socket!.onDisconnect((_) {
      dev.log('WebSocket disconnected', name: 'ApiService');
      _connectionStatusController.add(false);
      _attemptReconnect(5, const Duration(seconds: 2));
    });

    _socket!.on('unseen_count', (data) {
      dev.log('Received unseen count: $data', name: 'ApiService');
      _unseenCountController.add(data);
    });

    _socket!.on('error', (error) {
      dev.log('WebSocket error: $error', name: 'ApiService');
    });

    _socket!.on('receive_message', (data) {
      dev.log('Received receive_message event: $data', name: 'ApiService');
      final messageData = data as Map<String, dynamic>;
      final message = Message(
        id: messageData['id'] as String,
        content: messageData['content'] as String? ?? '',
        mediaUrl: messageData['media_url'] as String?,
        mediaType: messageData['media_type'] as String?,
        fileName: messageData['fileName'] as String?,
        timestamp: DateTime.parse(messageData['sent_at'] as String),
        status: 'sent',
        isSender: messageData['isSender'] as bool? ?? false,
      );
      _newMessageController.add(message);
    });

    _socket!.on('send_media', (data) {
      final messageData = data as Map<String, dynamic>;
      final tempId = messageData['tempId'] as String;
      final message = Message(
        id: messageData['id'] as String,
        content: '',
        mediaUrl: messageData['media_url'] as String,
        mediaType: messageData['media_type'] as String,
        fileName: messageData['fileName'] as String?,
        timestamp: DateTime.parse(messageData['sent_at'] as String),
        status: 'sent',
        isSender: true,
      );
      _newMessageController.add(message.copyWith(id: tempId, status: 'sent'));
    });

    _socket!.on('createMediaMessageResponse', (data) {
      final messageData = data as Map<String, dynamic>;
      final message = Message(
        id: messageData['id'] as String,
        content: '',
        mediaUrl: messageData['media_url'] as String,
        mediaType: messageData['media_type'] as String,
        fileName: messageData['fileName'] as String?,
        timestamp: DateTime.parse(messageData['sent_at'] as String),
        status: 'sent',
        isSender: messageData['isSender'] as bool? ?? false,
      );
      _newMessageController.add(message);
    });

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

    _socket!.on('acceptthisRequestResponse', (data) {
      final messageData = data as List<dynamic>;
      final message = Message(
        id: messageData[0]['id'] as String,
        content: messageData[0]['content'] as String,
        timestamp: DateTime.parse(messageData[0]['sent_at'] as String),
        status: 'sent',
        isSender: false,
      );
      _newMessageController.add(message);
    });

    _socket!.on('typing', (data) {
      final typingData = data as Map<String, dynamic>;
      final from = typingData['from'] as String;
      _typingStatusController.add({'senderId': from, 'isTyping': true});
    });

    _socket!.on('typing_status', (data) {
      final typingData = data as Map<String, dynamic>;
      _typingStatusController.add({
        'senderId': typingData['senderID'] as String,
        'receiverId': typingData['receiverID'] as String,
        'isTyping': typingData['isTyping'] as bool,
      });
    });

    _socket!.on('getLastMessageReadStatusResponse', (data) {
      final readStatusData = data as Map<String, dynamic>;
      _readStatusController.add(readStatusData);
    });

    _socket!.on('getUnreadMessageCountResponse', (data) {
      final unseenCount = data as int;
      _unseenCountController.add(unseenCount);
    });

    _socket!.connect();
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

  Future<void> _ensureConnected() async {
    if (_socket == null || !_socket!.connected) {
      dev.log(
        'Attempting to establish WebSocket connection...',
        name: 'ApiService',
      );
      connect(token, _userId!);

      // Wait for connection with timeout
      final completer = Completer<void>();
      _socket!.onConnect((_) => completer.complete());
      _socket!.onConnectError((err) => completer.completeError(err));

      try {
        await completer.future.timeout(Duration(seconds: 10));
        dev.log('WebSocket connection established', name: 'ApiService');
      } catch (e) {
        dev.log(
          'Failed to establish WebSocket connection: $e',
          name: 'ApiService',
        );
        throw Exception('Failed to connect to messaging server');
      }
    }
  }

  Future<void> sendMessage(
    String connectionId,
    String content,
    String contentType, {
    String? mediaUrl,
    String? fileName,
  }) async {
    try {
      // Create a temporary message with 'sending' status
      final tempMessage = Message(
        id: 'temp-${DateTime.now().millisecondsSinceEpoch}',
        content: content,
        mediaUrl: mediaUrl,
        mediaType: contentType,
        fileName: fileName,
        timestamp: DateTime.now(),
        status: 'sending',
        isSender: true,
      );

      // Add the temporary message to the stream
      _newMessageController.add(tempMessage);

      // Send the message through WebSocket
      final response = await _emitAndListen<Map<String, dynamic>>(
        event: 'send_text',
        data: {
          'receiverId': connectionId,
          'content': content,
          'mediaUrl': mediaUrl,
          'mediaType': contentType,
          'fileName': fileName,
        },
        responseEvent: 'receive_message',
        parser: (data) => data as Map<String, dynamic>,
      );

      // Create the final message with the server response
      final finalMessage = Message(
        id: response['id'],
        content: content,
        mediaUrl: mediaUrl,
        mediaType: contentType,
        fileName: fileName,
        timestamp: DateTime.parse(response['sent_at']),
        status: 'sent',
        isSender: true,
      );

      // Update the message in the stream
      _newMessageController.add(finalMessage);
    } catch (e) {
      dev.log('Error sending message: $e', name: 'ApiService');
      throw Exception('Failed to send message: $e');
    }
  }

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
        responseEvent: 'receive_message',
        parser: (_) {},
      );
    } catch (e) {
      dev.log('Error sending message request: $e', name: 'ApiService');
      throw Exception('Failed to send message request: $e');
    }
  }

  Future<List<Message>> fetchMessages(String connectionId) async {
    try {
      await _refreshTokenIfNeeded();
      return await _emitAndListen<List<Message>>(
        event: 'get_conversation',
        data: {'userId1': _userId, 'userId2': connectionId},
        responseEvent: 'conversation_history',
        parser: (data) {
          dev.log(
            'Received getConversationBetweenUsersResponse: $data',
            name: 'ApiService',
          );
          final List<dynamic> messagesData = data;
          return messagesData
              .map(
                (json) => Message(
                  id: json['id'] as String,
                  content: json['content'] as String? ?? '',
                  mediaUrl: json['media_url'] as String?,
                  mediaType: json['media_type'] as String?,
                  fileName: null,
                  timestamp: DateTime.parse(json['sent_at'] as String),
                  status: 'sent',
                  isSender: json['isSender'] as bool? ?? false,
                ),
              )
              .toList();
        },
      );
    } catch (e) {
      dev.log('Error fetching messages: $e', name: 'ApiService');
      return [];
    }
  }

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
        event: 'get_all_conversations',
        data: _userId,
        responseEvent: 'all_conversations',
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
        event: 'get_message_requests',
        data: _userId,
        responseEvent: 'message_requests',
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
        event: 'accept_message_request',
        data: {'senderId': request.senderId},
        responseEvent: 'request_accepted',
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
        event: 'decline_request',
        data: {'senderId': request.senderId},
        responseEvent: 'request_declined',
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
        event: 'mark_as_read',
        data: {'userId1': _userId, 'userId2': otherUserId},
        responseEvent: 'conversation_read',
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
        event: 'mark_as_unread',
        data: {'userId1': _userId, 'userId2': otherUserId},
        responseEvent: 'conversation_unread',
        parser: (_) {},
      );
    } catch (e) {
      dev.log('Error marking as unread: $e', name: 'ApiService');
      throw Exception('Failed to mark as unread: $e');
    }
  }

  Future<T> _emitAndListen<T>({
    required String event,
    required dynamic data,
    required String responseEvent,
    required T Function(dynamic) parser,
    Function(String)? onError,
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
        if (onError != null) {
          onError(e.toString());
        }
        completer.completeError(e);
      }
    });

    //   dev.log('Emitting event: $event, data: $data', name: 'ApiService');
    //   _socket!.emit(event, data);
    //   return completer.future.timeout(const Duration(seconds: 10), onTimeout: () {
    //     dev.log('Timeout waiting for $responseEvent', name: 'ApiService');
    //     throw TimeoutException('Operation timed out waiting for $responseEvent');
    //   });
    // }

    // Listen for the response event
    _socket!.once(responseEvent, (response) {
      try {
        if (response is Map && response.containsKey('error')) {
          throw Exception('Server error: ${response['message']}');
        }
        final result = parser(response);
        completer.complete(result);
      } catch (e) {
        dev.log('Error parsing $responseEvent: $e', name: 'ApiService');
        if (onError != null) {
          onError(e.toString());
        }
        completer.completeError(e);
      }
    });

    // Emit the event with acknowledgment
    _socket!.emitWithAck(event, data);
    return completer.future.timeout(
      const Duration(seconds: 15),
      onTimeout: () {
        dev.log('Timeout waiting for $responseEvent', name: 'ApiService');
        if (onError != null) {
          onError('Timeout waiting for $responseEvent');
        }
        throw TimeoutException(
          'Operation timed out waiting for $responseEvent',
        );
      },
    );

    //   return completer.future.timeout(const Duration(seconds: 15), onTimeout: () {
    //     dev.log('Timeout waiting for $responseEvent', name: 'ApiService');
    //     if (onError != null) {
    //       onError('Timeout waiting for $responseEvent');
    //     }
    //     throw TimeoutException('Operation timed out waiting for $responseEvent');
    //   });
  }

  Future<void> blockUser(String userId) async {
    _blockedUsers.add(userId);
  }

  Future<void> unblockUser(String userId) async {
    _blockedUsers.remove(userId);
  }

  Future<bool> isUserBlocked(String userId) async {
    try {
      await _refreshTokenIfNeeded();
      final response = await http.get(
        Uri.parse('$baseUrl/api/users/$userId/blocked'),
        headers: {'Authorization': 'Bearer $token'},
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['isBlocked'] == true;
      }
      return false;
    } catch (e) {
      dev.log('Error checking block status: $e', name: 'ApiService');
      return false;
    }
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

  void sendMediaMessage({
    required String receiverId,
    required String fileBase64,
    required String tempId,
    required String mimetype,
  }) {
    if (_socket == null || !_socket!.connected) {
      dev.log('WebSocket not connected', name: 'ApiService');
      return;
    }
    _socket!.emitWithAck(
      'send_media',
      {
        'receiverId': receiverId,
        'file': fileBase64,
        'tempId': tempId,
        'mimetype': mimetype,
      },
      ack: (data) {
        dev.log('send_media ack: $data', name: 'ApiService');
        // Optionally handle the ack callback here if needed
      },
    );
  }

  Future<Map<String, dynamic>> getLastMessageReadStatus(
    String otherUserId,
  ) async {
    try {
      await _refreshTokenIfNeeded();
      return await _emitAndListen<Map<String, dynamic>>(
        event: 'getLastMessageReadStatus',
        data: {'userId1': _userId, 'userId2': otherUserId},
        responseEvent: 'getLastMessageReadStatusResponse',
        parser: (data) => data as Map<String, dynamic>,
      );
    } catch (e) {
      dev.log('Error getting last message read status: $e', name: 'ApiService');
      throw Exception('Failed to get last message read status: $e');
    }
  }
}

final apiServiceProvider = Provider<ApiService>((ref) {
  return ApiService(ref);
});
