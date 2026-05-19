import 'dart:developer' as dev;
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:project/core/services/profuser.dart';
import 'package:project/features/connections/conn_repo.dart';
import 'package:project/features/connections/conn_repo_interface.dart';
import 'package:project/features/auth/domain/auth_provider.dart' as auth;
import 'package:project/features/connections/models/conn_model.dart';
import 'package:project/provider/blockedprov.dart' as blocked;
import 'package:project/provider/profile_provider.dart';
import 'package:project/provider/user_profile_prov.dart' as prof;

// Define the Connection model
// In connection_prov.dart
class Follow {
  final String followerId;
  final String followedId;
  final String? firstName;
  final String? lastName;
  final String? headline;
  final String? profilePictureUrl;
  final String? createdAt;

  Follow({
    required this.followerId,
    required this.followedId,
    this.firstName,
    this.lastName,
    this.headline,
    this.profilePictureUrl,
    this.createdAt,
  });

  factory Follow.fromJson(Map<String, dynamic> json) {
    return Follow(
      followerId: json['follower_id'] as String? ?? '',
      followedId: json['followed_id'] as String? ?? '',
      firstName: json['firstName'] as String?,
      lastName: json['lastName'] as String?,
      headline: json['headline'] as String?,
      profilePictureUrl: json['profilePictureUrl'] as String?,
      createdAt: json['created_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'follower_id': followerId,
      'followed_id': followedId,
      'firstName': firstName,
      'lastName': lastName,
      'headline': headline,
      'profilePictureUrl': profilePictureUrl,
      'created_at': createdAt,
    };
  }
}

class Connection {
  final String id;
  final String from;
  final String to;
  final String status;
  final String? message;
  final String? createdAt;
  final String? removedAt;

  Connection({
    required this.id,
    required this.from,
    required this.to,
    required this.status,
    this.message,
    this.createdAt,
    this.removedAt,
  });

  factory Connection.fromJson(Map<String, dynamic> json) {
    return Connection(
      id: json['id'] as String,
      from: json['requester_id'] as String,
      to: json['receiver_id'] as String,
      status: json['status'] as String,
      message: json['message'] as String?,
      createdAt: json['created_at'] as String?,
      removedAt: json['removed_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'requester_id': from,
      'receiver_id': to,
      'status': status,
      'message': message,
      'created_at': createdAt,
      'removed_at': removedAt,
    };
  }
}

// Define the Follow model
// class Followconn {
//   final String followerId;
//   final String followedId;
//   final String? createdAt;

//   Followconn({
//     required this.followerId,
//     required this.followedId,
//     this.createdAt,
//   });

//   factory Followconn.fromJson(Map<String, dynamic> json) {
//     return Followconn(
//       followerId: json['follower_id'] as String,
//       followedId: json['followed_id'] as String,
//       createdAt: json['created_at'] as String?,
//     );
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'follower_id': followerId,
//       'followed_id': followedId,
//       'created_at': createdAt,
//     };
//   }
// }

class ConnectionState {
  final List<Connection> pending;
  final List<Connection> accepted;
  final List<Connection> sent;
  final List<Map<String, dynamic>> sentConnections;
  final List<Map<String, dynamic>> blocked;
  final List<Connection> removed;
  final String currentUserId;
  final List<Map<String, dynamic>> searchResults;
  final List<Follow> follows;
  final List<Follow> followings; // Users the current user is following
  final bool isLoading;
  final String? error;

  ConnectionState({
    this.pending = const [],
    this.accepted = const [],
    this.sentConnections = const [],
    this.blocked = const [],
    this.removed = const [],
    required this.currentUserId,
    this.searchResults = const [],
    this.sent = const [],
    this.follows = const [],
    this.isLoading = false,
    this.error,
    this.followings = const [],
  });

  factory ConnectionState.fromJson(Map<String, dynamic> json) {
    return ConnectionState(
      pending:
          (json['pending'] as List<dynamic>?)
              ?.map((e) => Connection.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      accepted:
          (json['accepted'] as List<dynamic>?)
              ?.map((e) => Connection.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      sentConnections: List<Map<String, dynamic>>.from(
        json['sentConnections'] ?? [],
      ),
      blocked: List<Map<String, dynamic>>.from(json['blocked'] ?? []),
      removed:
          (json['removed'] as List<dynamic>?)
              ?.map((e) => Connection.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      currentUserId: json['currentUserId'] ?? '',
      searchResults: List<Map<String, dynamic>>.from(
        json['searchResults'] ?? [],
      ),
      follows:
          (json['follows'] as List<dynamic>?)
              ?.map((e) => Follow.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      followings:
          (json['followings'] as List<dynamic>?)
              ?.map((e) => Follow.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      isLoading: false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'pending': pending.map((e) => e.toJson()).toList(),
      'accepted': accepted.map((e) => e.toJson()).toList(),
      'sentConnections': sentConnections,
      'blocked': blocked,
      'removed': removed.map((e) => e.toJson()).toList(),
      'currentUserId': currentUserId,
      'searchResults': searchResults,
      'followings': followings.map((e) => e.toJson()).toList(),
      'follows': follows.map((e) => e.toJson()).toList(),
    };
  }

  ConnectionState copyWith({
    List<Connection>? pending,
    List<Connection>? accepted,
    List<Connection>? sent,
    List<Follow>? followings, // Make sure this matches the field name
    List<Map<String, dynamic>>? sentConnections,
    List<Map<String, dynamic>>? blocked,
    List<Connection>? removed,
    String? currentUserId,
    List<Map<String, dynamic>>? searchResults,
    List<Follow>? follows,
    bool? isLoading,
    String? error,
  }) {
    return ConnectionState(
      pending: pending ?? this.pending,
      accepted: accepted ?? this.accepted,
      sent: sent ?? this.sent,
      sentConnections: sentConnections ?? this.sentConnections,
      blocked: blocked ?? this.blocked,
      removed: removed ?? this.removed,
      currentUserId: currentUserId ?? this.currentUserId,
      searchResults: searchResults ?? this.searchResults,
      follows: follows ?? this.follows,
      error: error ?? this.error,
      isLoading: isLoading ?? this.isLoading,
      followings: followings ?? this.followings,
    );
  }
}

final connectionProvider =
    StateNotifierProvider<ConnectionNotifier, ConnectionState>((ref) {
      return ConnectionNotifier(ref);
    });

Future<List<prof.UserProfileProv>> getSentUserProfiles(
  WidgetRef ref,
  String? currentUserId,
  List<Map<String, dynamic>> sentConnections,
) async {
  final receiverIds =
      sentConnections
          .where((c) => c['from'] == currentUserId)
          .map((c) => c['to'] as String)
          .toSet()
          .toList();

  final futures = receiverIds.map((id) async {
    final profile = await ref.read(otherProfileProvider(id).future);
    return prof.UserProfileProv(id: id, name: profile?.firstName ?? 'Unknown');
  });
  return await Future.wait(futures);
}

final sentRequestsProvider =
    FutureProvider.family<List<Map<String, dynamic>>, String>((
      ref,
      userId,
    ) async {
      final state = ref.watch(connectionProvider);
      final token = ref.read(auth.authTokenProvider);

      if (token == null) {
        throw Exception('Authentication token not available');
      }

      final sentRequests = state.sent.where((r) => r.from == userId).toList();

      final enriched = await Future.wait(
        sentRequests.map((r) async {
          final to = r.to;
          String toName = 'Unknown';
          final profileAsync = await ref.read(otherProfileProvider(to).future);
          toName = profileAsync?.firstName ?? 'Unknown';

          return {
            ...r.toJson(),
            'toName': toName,
            'profileImagePath': profileAsync?.profileImagePath,
          };
        }),
      );

      return enriched;
    });

final pendingConnectionsProvider = FutureProvider.family<
  List<Map<String, dynamic>>,
  String
>((ref, userId) async {
  final state = ref.watch(connectionProvider);
  final token = ref.watch(auth.authTokenProvider);
  if (state.currentUserId != userId) {
    throw Exception(
      'User ID mismatch: Provider userId ($userId) does not match state userId (${state.currentUserId})',
    );
  }
  if (token == null) {
    throw Exception('Authentication token is not available');
  }
  final incoming = state.pending.where((r) => r.to == userId).toList();
  final enriched = await Future.wait(
    incoming.map((r) async {
      final from = r.from;
      String fromName = 'Unknown';
      final profileAsync = await ref.read(otherProfileProvider(from).future);
      fromName = profileAsync?.firstName ?? 'Unknown';
      return {
        ...r.toJson(),
        'fromName': fromName,
        'profileImagePath': profileAsync?.profileImagePath,
      };
    }),
  );
  return enriched;
});

class ConnectionNotifier extends StateNotifier<ConnectionState> {
  final Ref _ref;
  bool _isDisposed = false;
  final Set<String> _requestedUsers = {};
  ConnectionsRepository? _repository; // Store repository instance

  ConnectionNotifier(this._ref)
    : super(
        ConnectionState(
          currentUserId:
              _ref.read(auth.currentUserIdProvider) ?? 'current_user',
          isLoading: false,
        ),
      ) {
    _initializeRepository().then((_) => _loadConnectionsAndCleanup());
  }

  Future<void> _initializeRepository() async {
    _repository = await _ref.read(connectionRepositoryProvider.future);
  }

  bool isConnected(String userId1, String userId2) {
    return state.accepted.any(
      (connection) =>
          (connection.from == userId1 && connection.to == userId2) ||
          (connection.from == userId2 && connection.to == userId1),
    );
  }

  bool isRequested(String senderId, String receiverId) {
    bool inSent = state.sentConnections.any(
      (request) =>
          request['to'] == receiverId && request['status'] == 'pending',
    );

    bool inPending = state.pending.any(
      (request) =>
          request.from == senderId &&
          request.to == receiverId &&
          request.status == 'pending',
    );

    return inSent || inPending;
  }

  bool isRequestSent(String userId) {
    return _requestedUsers.contains(userId);
  }

  Future<void> _loadConnectionsAndCleanup() async {
    try {
      await loadConnections();
      dev.log("Connections loaded", name: "ConnectionNotifier");
    } catch (e) {
      dev.log("Error loading connections: $e", name: "ConnectionNotifier");
    }
  }

  // Update your loadConnections method to also load follows
  Future<void> loadConnections() async {
    try {
      if (_repository == null) await _initializeRepository();
      final currentUserId = _ref.read(auth.currentUserIdProvider) ?? '';

      final allConnections = await _repository!.getConnections();

      final accepted =
          allConnections.where((conn) => conn.status == 'accepted').toList();
      final pending =
          allConnections
              .where(
                (conn) => conn.status == 'pending' && conn.to == currentUserId,
              )
              .toList();
      final sent =
          allConnections
              .where(
                (conn) =>
                    conn.status == 'pending' && conn.from == currentUserId,
              )
              .toList();

      // Load user profiles for sent requests
      final sentWithProfiles = await Future.wait(
        sent.map((conn) async {
          final profile = await _ref.read(otherProfileProvider(conn.to).future);
          return {'connection': conn, 'profile': profile};
        }),
      );

      final blocked = await _repository!.getBlockedUsers();
      final follows = await _repository!.getFollows();

      state = state.copyWith(
        pending: pending,
        accepted: accepted,
        sent: sent,
        sentConnections:
            sentWithProfiles.map((data) {
              final conn = data['connection'] as Connection;
              final profile = data['profile'] as ProfileState?;
              return {
                'to': conn.to,
                'status': conn.status,
                'user_name': profile?.firstName ?? 'Unknown',
                'profile_image': profile?.profileImagePath,
              };
            }).toList(),
        blocked: blocked,
        removed: state.removed,
        currentUserId: currentUserId,
        searchResults: state.searchResults,
        follows: follows,
        isLoading: false,
      );
    } catch (e) {
      dev.log('Error loading connections: $e', name: 'ConnectionNotifier');
      state = state.copyWith(
        pending: [],
        accepted: [],
        sent: [],
        sentConnections: [],
        blocked: [],
        removed: [],
        currentUserId: state.currentUserId,
        searchResults: [],
        follows: [],
        isLoading: false,
      );
    }
  }

  Future<void> loadFollowing() async {
    state = state.copyWith(isLoading: true, error: null);
    final apiService = _ref.read(apiServiceProviderprof);

    try {
      final followingData = await apiService.getFollowing();

      if (followingData.isEmpty) {
        state = state.copyWith(followings: [], isLoading: false);
        return;
      }

      final followings =
          followingData.map((data) {
            return Follow(
              followerId: state.currentUserId,
              followedId: data['id'] ?? '',
              firstName: data['firstName'] ?? 'Unknown',
              lastName: data['lastName'] ?? '',
              headline: data['headline'] ?? '',
              profilePictureUrl: data['profilePictureUrl'],
            );
          }).toList();

      state = state.copyWith(followings: followings, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load following list: ${e.toString()}',
      );
      rethrow;
    }
  }

  // Future<void> loadFollowers(WidgetRef ref ) async {
  //   state = state.copyWith(isLoading: true, error: null);
  //   final apiService = ref.read(apiServiceProviderprof);

  //   try {
  //     final followersData = await apiService.getFollowers();
  //     final followers = followersData.map((data) => Follow.fromJson(data)).toList();
  //     state = state.copyWith(
  //       followers: followers,
  //       isLoading: false,
  //     );
  //   } catch (e) {
  //     state = state.copyWith(isLoading: false, error: e.toString());
  //     rethrow;
  //   }
  // }
  Future<void> getPendingRequests(String userId) async {
    try {
      state = state.copyWith(isLoading: true);

      final pending = await _repository?.getPendingConnections(userId) ?? [];
      final accepted = await _repository?.getAcceptedConnections(userId) ?? [];

      state = state.copyWith(
        pending: pending,
        accepted: accepted,
        isLoading: false,
        error: null,
      );
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
      rethrow;
    }
  }

  Future<void> loadFollows() async {
    try {
      if (_repository == null) await _initializeRepository();
      final following = await _repository!.getFollowingList();
      final followers = await _repository!.getFollowersList();

      // Update state with both following and followers
      state = state.copyWith(follows: [...following, ...followers]);
    } catch (e) {
      dev.log('Error loading follows: $e', name: 'ConnectionNotifier');
    }
  }

  // bool isFollowing(String followerId, String followedId) {
  //   return state.follows.any((follow) =>
  //       follow.followerId == followerId && follow.followedId == followedId);
  // }

  bool isBlocked(String blockerId, String blockedId) {
    return state.blocked.any(
      (b) => b['user_id'] == blockerId && b['blocked_user_id'] == blockedId,
    );
  }

  List<String> blockedUserIds = [];

  Future<void> blockUser({
    required String blockerId,
    required String blockedId,
  }) async {
    try {
      if (isBlocked(blockerId, blockedId)) {
        dev.log('User already blocked', name: 'blockUser');
        return;
      }

      if (_repository == null) await _initializeRepository();

      // Call repository to block user
      final response = await _repository!.blockUser(blockedId);
      dev.log('Block response: $response', name: 'blockUser');

      // Handle different response formats
      Map<String, dynamic> newBlockedEntry;
      if (response is Map<String, dynamic>) {
        newBlockedEntry = {
          'user_id': blockerId,
          'blocked_user_id': blockedId,
          'created_at': DateTime.now().toIso8601String(),
        };
      } else {
        // Fallback if response format is unexpected
        newBlockedEntry = {
          'user_id': blockerId,
          'blocked_user_id': blockedId,
          'created_at': DateTime.now().toIso8601String(),
        };
      }

      // Update state
      state = state.copyWith(blocked: [...state.blocked, newBlockedEntry]);

      // Invalidate provider to refresh UI
      _ref.invalidate(blockedUsersProvider);

      dev.log('User $blockedId blocked successfully', name: 'blockUser');
    } catch (e) {
      dev.log('Error blocking user: $e', name: 'blockUser');
      rethrow;
    }
  }

  Future<void> unblockUser({
    required String blockerId,
    required String blockedId,
  }) async {
    try {
      if (_repository == null) await _initializeRepository();
      await _repository!.unblockUser(blockedId);

      // Update state by removing the blocked entry
      state = state.copyWith(
        blocked:
            state.blocked
                .where(
                  (entry) =>
                      !(entry['user_id'] == blockerId &&
                          entry['blocked_user_id'] == blockedId),
                )
                .toList(),
      );

      // Invalidate provider to refresh UI
      _ref.invalidate(blockedUsersProvider);

      dev.log('User $blockedId unblocked successfully', name: 'unblockUser');
    } catch (e) {
      dev.log('Error unblocking user: $e', name: 'unblockUser');
      rethrow;
    }
  }

  bool isBlockedByCurrentUser(String userId) {
    return state.blocked.any(
      (entry) =>
          entry['user_id'] == state.currentUserId &&
          entry['blocked_user_id'] == userId,
    );
  }

  Future<void> sendConnectionRequest({
    required String from,
    required String to,
    required String message,
  }) async {
    if (_isDisposed) return;

    try {
      if (state.sentConnections.any((r) => r['to'] == to)) {
        return;
      }

      if (_repository == null) await _initializeRepository();
      final connections = await _repository!.sendConnectionRequest(to, message);

      if (connections.isEmpty) {
        throw Exception(
          'Failed to send connection request: No connection returned',
        );
      }

      final connectionRequest = connections.first;

      _requestedUsers.add(to);
      state = state.copyWith(
        pending: [...state.pending, connectionRequest],
        sentConnections: [...state.sentConnections, connectionRequest.toJson()],
      );
    } catch (e) {
      if (!_isDisposed) {
        dev.log(
          'Error sending connection request: $e',
          name: 'ConnectionNotifier',
        );
        rethrow;
      }
    }
  }

  Future<void> acceptRequest(String connectionId) async {
    try {
      state = state.copyWith(isLoading: true);
      final acceptedConnection = await _repository?.acceptConnectionRequest(
        connectionId,
      );

      if (acceptedConnection != null) {
        state = state.copyWith(
          accepted: [...state.accepted, acceptedConnection],
          pending:
              state.pending.where((req) => req.id != connectionId).toList(),
          isLoading: false,
          error: null,
        );
      }
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
      rethrow;
    }
  }

  Future<void> declineRequest(String connectionId) async {
    try {
      state = state.copyWith(isLoading: true);
      await _repository?.declineConnectionRequest(connectionId);

      state = state.copyWith(
        pending: state.pending.where((req) => req.id != connectionId).toList(),
        isLoading: false,
        error: null,
      );
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
      rethrow;
    }
  }

  Future<void> cancelRequest(
    String from,
    String to, {
    bool isConnection = false,
    String? requestId,
  }) async {
    try {
      final request = state.pending.firstWhere(
        (req) => req.from == from && req.to == to && req.status == 'pending',
        orElse: () => throw Exception('Request not found'),
      );

      final reqId = requestId ?? request.id;

      if (_repository == null) await _initializeRepository();
      final connectionRequest = await _repository!.declineConnectionRequest(
        reqId,
      );

      state = state.copyWith(
        pending: state.pending.where((r) => r.id != reqId).toList(),
        sentConnections:
            state.sentConnections.where((r) => r['to'] != to).toList(),
      );

      if (_requestedUsers.contains(to)) {
        _requestedUsers.remove(to);
      }
    } catch (e) {
      dev.log('Error canceling request: $e', name: 'ConnectionNotifier');
      throw 'Failed to cancel request: $e';
    }
  }

  Future<void> removeConnection(
    String from,
    String to,
    String connectionId,
  ) async {
    try {
      // Find the connection in the accepted list
      final connectionIndex = state.accepted.indexWhere(
        (c) =>
            c.id == connectionId &&
            ((c.from == from && c.to == to) || (c.from == to && c.to == from)),
      );

      if (connectionIndex == -1) {
        throw Exception('Connection not found in accepted list');
      }

      // Ensure repository is initialized
      if (_repository == null) await _initializeRepository();

      // Call the DELETE endpoint via the repository
      await _repository!.removeConnection(connectionId);

      // Remove the connection from the accepted list
      state = state.copyWith(
        accepted: [...state.accepted]..removeAt(connectionIndex),
        // Optionally, remove from removed list if it exists
        // removed: state.removed.where((c) => c.id != connectionId).toList(),
      );

      dev.log(
        "✅ Connection removed successfully: $connectionId",
        name: 'ConnectionNotifier',
      );
    } catch (e) {
      dev.log(
        "❌ Error removing connection $connectionId: $e",
        name: 'ConnectionNotifier',
      );
      rethrow;
    }
  }

  Future<void> followUser(String userId) async {
    try {
      if (_repository == null) await _initializeRepository();
      await _repository!.followUser(userId);

      // Update state
      state = state.copyWith(
        follows: [
          ...state.follows,
          Follow(
            followerId: state.currentUserId,
            followedId: userId,
            createdAt: DateTime.now().toIso8601String(),
          ),
        ],
      );
      dev.log("✅ User followed: $userId", name: "ConnectionNotifier");
    } catch (e) {
      dev.log("❌ Error following user: $e", name: "ConnectionNotifier");
      rethrow;
    }
  }

  Future<void> unfollowUser(String userId) async {
    try {
      // Check if not following
      if (!isFollowing(userId)) {
        dev.log("Not following user: $userId", name: "ConnectionNotifier");
        return;
      }

      if (_repository == null) await _initializeRepository();
      await _repository!.unfollowUser(userId);

      // Update state optimistically
      state = state.copyWith(
        follows: state.follows.where((f) => f.followedId != userId).toList(),
      );
      dev.log("✅ User unfollowed: $userId", name: "ConnectionNotifier");
    } catch (e) {
      // Handle "not following" error specifically
      if (e.toString().contains('not following')) {
        dev.log("User not followed: $userId", name: "ConnectionNotifier");
        return;
      }
      dev.log("❌ Error unfollowing user: $e", name: "ConnectionNotifier");
      rethrow;
    }
  }

  bool isFollowing(String userId) {
    return state.follows.any(
      (f) => f.followerId == state.currentUserId && f.followedId == userId,
    );
  }

  Future<void> searchUsers({
    String? query,
    String? company,
    String? industry,
  }) async {
    try {
      if (_repository == null) await _initializeRepository();
      final users = await _repository!.searchUsers(
        query: query,
        company: company,
        industry: industry,
      );

      state = state.copyWith(
        searchResults:
            users
                .map((user) => {'userId': user.id, 'user_name': user.name})
                .toList(),
      );
    } catch (e) {
      dev.log('Error searching users: $e', name: 'ConnectionNotifier');
      rethrow;
    }
  }

  Future<void> initializeConnectionRequests(String currentUserId) async {
    await loadConnections();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  Future<void> sendRequest(
    currentUserId, {
    required String from,
    required String to,
    required String message,
  }) async {
    await sendConnectionRequest(from: from, to: to, message: message);
  }
}

// Add to connection_prov.dart
final blockedUsersProvider =
    StateNotifierProvider<BlockedUsersNotifier, AsyncValue<List<ProfileState>>>(
      (ref) {
        return BlockedUsersNotifier(ref);
      },
    );

final apiServiceProviderprof = Provider<ApiService>((ref) {
  return ApiService(ref); // Ensure ApiService is properly initialized
});

class BlockedUsersNotifier
    extends StateNotifier<AsyncValue<List<ProfileState>>> {
  final Ref ref;
  BlockedUsersNotifier(this.ref) : super(const AsyncValue.loading()) {
    loadBlockedUsers();
  }

  Future<void> loadBlockedUsers() async {
    state = const AsyncValue.loading();
    try {
      final currentUserId = ref.read(auth.currentUserIdProvider)!;
      final apiService = ref.read(apiServiceProviderprof);
      final blockedUsers = await apiService.getBlockedUsers(currentUserId);
      state = AsyncValue.data(blockedUsers);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> unblockUser(String blockedUserId, BuildContext context) async {
    try {
      final currentUserId = ref.read(auth.currentUserIdProvider)!;
      final apiService = ref.read(apiServiceProviderprof);
      await apiService.unblockUser(currentUserId);

      state = state.whenData(
        (users) => users.where((u) => u.userId != blockedUserId).toList(),
      );

      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('User unblocked')));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to unblock: $e')));
      }
    }
  }
}
