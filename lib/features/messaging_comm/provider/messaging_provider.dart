import 'dart:developer';
import 'dart:developer' as dev;
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:project/core/services/auth_service.dart';
import 'package:project/core/services/compuser.dart';
import 'package:project/features/messaging_comm/data/models/conversation.dart';
import 'package:project/features/messaging_comm/data/models/folder.dart';
import 'package:project/features/messaging_comm/data/models/message.dart';
import 'package:project/features/messaging_comm/data/models/messages_request.dart';
import 'package:project/features/messaging_comm/data/models/typing_status.dart';
import 'package:project/provider/connection_prov.dart'; // Ensure this is imported
// import 'package:flutter/foundation.dart' as dev;

class MessagingNotifier extends StateNotifier<List<Conversation>> {
  final Ref ref;
  final ApiService _apiService;
  final UserSessionService _userSessionService;

  MessagingNotifier(this.ref)
    : _apiService = ref.read(apiServiceProvider),
      _userSessionService = userSessionService,
      super([]);

  Future<List<Conversation>> fetchConversations() async {
    try {
      final conversations = await _apiService.fetchConversations();
      state = conversations;
      return conversations;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> markAsRead(String connectionId) async {
    try {
      await _apiService.markAsRead(connectionId);
      state =
          state.map((conv) {
            if (conv.connectionId == connectionId) {
              return conv.copyWith(unreadCount: 0);
            }
            return conv;
          }).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> markAsUnread(String connectionId) async {
    try {
      await _apiService.markAsUnread(connectionId);
      state =
          state.map((conv) {
            if (conv.connectionId == connectionId) {
              return conv.copyWith(unreadCount: 1);
            }
            return conv;
          }).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<bool> isUserBlocked(String userId) async {
    try {
      final isBlocked = await _apiService.isUserBlocked(userId);
      dev.log(
        'isUserBlocked for $userId: $isBlocked',
        name: 'MessagingNotifier',
      );
      return isBlocked;
    } catch (e) {
      dev.log(
        'Error checking if user is blocked: $e',
        name: 'MessagingNotifier',
      );
      return false;
    }
  }

  Future<void> blockUser(String userId) async {
    try {
      dev.log('Blocking user: $userId', name: 'MessagingNotifier');
      await _apiService.blockUser(userId);
      dev.log('User $userId blocked successfully', name: 'MessagingNotifier');
    } catch (e) {
      dev.log('Error blocking user $userId: $e', name: 'MessagingNotifier');
      rethrow;
    }
  }

  Future<void> unblockUser(String userId) async {
    try {
      dev.log('Unblocking user: $userId', name: 'MessagingNotifier');
      await _apiService.unblockUser(userId);
      dev.log('User $userId unblocked successfully', name: 'MessagingNotifier');
    } catch (e) {
      dev.log('Error unblocking user $userId: $e', name: 'MessagingNotifier');
      rethrow;
    }
  }

  Future<List<Message>> fetchMessages(String connectionId) async {
    try {
      return await _apiService.fetchMessages(connectionId);
    } catch (e) {
      rethrow;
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
      await _apiService.sendMessage(
        connectionId,
        content,
        contentType,
        mediaUrl: mediaUrl,
        fileName: fileName,
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<void> sendMessageRequest(String receiverId, String content) async {
    await _apiService.sendMessageRequest(receiverId, content);
  }

  Future<List<Map<String, dynamic>>> fetchConversationParticipants(
    List<String> userIds,
  ) async {
    return await _apiService.fetchConversationParticipants(userIds);
  }

  Future<List<MessageRequest>> fetchMessageRequests() async {
    return await _apiService.fetchMessageRequests();
  }

  Future<void> acceptMessageRequest(String requestId) async {
    await _apiService.acceptMessageRequest(requestId);
  }

  Future<void> declineMessageRequest(String requestId) async {
    await _apiService.declineMessageRequest(requestId);
  }

  Future<void> sendTypingStatus(String connectionId, bool isTyping) async {
    await _apiService.sendTypingStatus(connectionId, isTyping);
  }

  Future<Map<String, dynamic>> fetchTypingStatus(String connectionId) async {
    return await _apiService.fetchTypingStatus(connectionId);
  }

  Future<int> getUnseenCount() async {
    return await _apiService.getUnseenCount();
  }

  Future<Map<String, dynamic>> getLastMessageReadStatus(
    String otherUserId,
  ) async {
    return await _apiService.getLastMessageReadStatus(otherUserId);
  }

  Future<Map<String, dynamic>> getReadStatus(String otherUserId) async {
    try {
      return await _apiService.getLastMessageReadStatus(otherUserId);
    } catch (e) {
      dev.log('Error getting read status: $e', name: 'MessagingNotifier');
      throw Exception('Failed to get read status: $e');
    }
  }

  // Placeholder for startnewchat, implement if needed
  void startnewchat(String param0) {
    // Implement logic to start a new chat if required
  }
}

class FolderNotifier extends StateNotifier<List<Folder>> {
  final Ref _ref;

  FolderNotifier(this._ref) : super([]);

  void addFolder(String name) {
    final newFolder = Folder(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
    );
    state = [...state, newFolder];
  }

  Future<void> moveConversationToFolder(
    String connectionId,
    String folderId,
  ) async {
    final conversations =
        await _ref
            .read(messagingNotifierProvider.notifier)
            .fetchConversations();
    final updatedConversations =
        conversations.map((conversation) {
          if (conversation.connectionId == connectionId) {
            return Conversation(
              id: conversation.id,
              connectionId: conversation.connectionId,
              connectionName: conversation.connectionName,
              lastMessage: conversation.lastMessage,
              lastMessageTime: conversation.lastMessageTime,
              unreadCount: conversation.unreadCount,
              profilePictureUrl: conversation.profilePictureUrl,
              folderId: folderId,
            );
          }
          return conversation;
        }).toList();
    _ref.read(conversationsProviderState.notifier).state = updatedConversations;
  }

  void fetchFolders() {
    state = [Folder(id: '1', name: 'Work'), Folder(id: '2', name: 'Personal')];
  }
}

final messagingNotifierProvider =
    StateNotifierProvider<MessagingNotifier, List<Conversation>>((ref) {
      return MessagingNotifier(ref);
    });

final folderNotifierProvider =
    StateNotifierProvider<FolderNotifier, List<Folder>>((ref) {
      return FolderNotifier(ref);
    });

final conversationsProviderState = StateProvider<List<Conversation>>(
  (ref) => [],
);

final conversationsProvider = Provider.family<List<Conversation>, String?>((
  ref,
  folderId,
) {
  final conversations = ref.watch(conversationsProviderState);
  if (folderId == null) {
    return conversations.where((conv) => conv.folderId == null).toList();
  }
  return conversations.where((conv) => conv.folderId == folderId).toList();
});

final currentMessagesProvider = StateProvider.family<List<Message>, String>(
  (ref, connectionId) => [],
);

final messagesProvider = StreamProvider.family<List<Message>, String>((
  ref,
  connectionId,
) async* {
  final messagingNotifier = ref.watch(messagingNotifierProvider.notifier);
  final apiService = ref.watch(apiServiceProvider);

  // Get initial messages
  final initialMessages = await messagingNotifier.fetchMessages(connectionId);
  ref.read(currentMessagesProvider(connectionId).notifier).state =
      initialMessages;
  yield initialMessages;

  // Listen for new messages
  await for (final message in apiService.onNewMessage) {
    if (message.id != null && message.id!.isNotEmpty) {
      final currentMessages = ref.read(currentMessagesProvider(connectionId));

      // Check if this is an update to an existing message
      final existingMessageIndex = currentMessages.indexWhere(
        (m) => m.id == message.id,
      );

      if (existingMessageIndex != -1) {
        // Update existing message status
        final updatedMessages = List<Message>.from(currentMessages);
        updatedMessages[existingMessageIndex] = message;
        ref.read(currentMessagesProvider(connectionId).notifier).state =
            updatedMessages;
        yield updatedMessages;
      } else {
        // Add new message
        final updatedMessages = [...currentMessages, message];
        ref.read(currentMessagesProvider(connectionId).notifier).state =
            updatedMessages;
        yield updatedMessages;
      }
    }
  }
});

final messageRequestsProvider = FutureProvider<List<MessageRequest>>((
  ref,
) async {
  final apiService = ref.watch(apiServiceProvider);
  return await apiService.fetchMessageRequests();
});

final typingStatusProvider = StreamProvider.family<TypingStatus, String>((
  ref,
  connectionId,
) {
  final apiService = ref.watch(apiServiceProvider);

  return apiService.onTypingStatus.map((typingData) {
    if (typingData['senderId'] == connectionId &&
        typingData['receiverId'] == userSessionService.userId) {
      return TypingStatus(
        connectionId: connectionId,
        isTyping: typingData['isTyping'] as bool? ?? false,
      );
    }
    return TypingStatus(connectionId: connectionId, isTyping: false);
  }).distinct();
});

final blockedStatusProvider = FutureProvider.family<bool, String>((
  ref,
  userId,
) async {
  final messagingNotifier = ref.watch(messagingNotifierProvider.notifier);
  return await messagingNotifier.isUserBlocked(userId);
});

final messagingConnectionsProvider = FutureProvider<List<Map<String, dynamic>>>(
  (ref) async {
    final connectionState = ref.watch(connectionProvider);
    final currentUserId =
        await userSessionService.userId; // Ensure userId is fetched
    final messagingNotifier = ref.watch(messagingNotifierProvider.notifier);

    final connections =
        connectionState.accepted.map((conn) {
          return conn.from == currentUserId ? conn.to : conn.from;
        }).toList();

    final participants = await messagingNotifier.fetchConversationParticipants(
      connections,
    );
    return participants.where((participant) => participant['id'] != null).map((
      participant,
    ) {
      return {
        'id': participant['id'],
        'name': '${participant['firstName']} ${participant['lastName']}',
        'profilePictureUrl': participant['profilePictureUrl'],
      };
    }).toList();
  },
);
