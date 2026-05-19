import 'package:flutter_riverpod/flutter_riverpod.dart';

// Define a Connection model
class Connection {
  final String id;
  final String from; // Represents the requester
  final String to; // Represents the receiver
  final String status;
  final DateTime createdAt;

  Connection({
    required this.id,
    required this.from,
    required this.to,
    required this.status,
    required this.createdAt,
  });

  // Optional: Add fromJson and toJson methods if needed
  factory Connection.fromJson(Map<String, dynamic> json) {
    return Connection(
      id: json['id'] as String,
      from: json['from'] as String,
      to: json['to'] as String,
      status: json['status'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'from': from,
      'to': to,
      'status': status,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class ConnectionState {
  final List<Connection> pending;
  final List<Connection> sent;
  final List<Connection> accepted;
  final bool isLoading;
  final String? error;

  ConnectionState({
    this.pending = const [],
    this.sent = const [],
    this.accepted = const [],
    this.isLoading = false,
    this.error,
  });

  ConnectionState copyWith({
    List<Connection>? pending,
    List<Connection>? sent,
    List<Connection>? accepted,
    bool? isLoading,
    String? error,
  }) {
    return ConnectionState(
      pending: pending ?? this.pending,
      sent: sent ?? this.sent,
      accepted: accepted ?? this.accepted,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class ConnectionNotifier extends StateNotifier<ConnectionState> {
  ConnectionNotifier() : super(ConnectionState());

  Future<void> loadConnections() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      // Simulate fetching connections with meaningful data
      await Future.delayed(const Duration(seconds: 1));
      final pending = [
        Connection(
          id: '1',
          from: 'user1',
          to: 'user2',
          status: 'pending',
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
        ),
      ];
      final sent = [
        Connection(
          id: '2',
          from: 'user2',
          to: 'user3',
          status: 'pending',
          createdAt: DateTime.now().subtract(const Duration(days: 2)),
        ),
      ];
      final accepted = [
        Connection(
          id: '3',
          from: 'user1',
          to: 'user3',
          status: 'accepted',
          createdAt: DateTime.now().subtract(const Duration(days: 3)),
        ),
      ];

      state = state.copyWith(
        pending: pending,
        sent: sent,
        accepted: accepted,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> acceptRequest(
    String fromUserId,
    String toUserId,
    String requestId,
  ) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await Future.delayed(const Duration(seconds: 1));
      final updatedPending =
          state.pending
              .where(
                (req) =>
                    !(req.from == fromUserId &&
                        req.to == toUserId &&
                        req.id == requestId),
              )
              .toList();
      final newAccepted = Connection(
        id: DateTime.now().toString(),
        from: fromUserId,
        to: toUserId,
        status: 'accepted',
        createdAt: DateTime.now(),
      );
      state = state.copyWith(
        pending: updatedPending,
        accepted: [...state.accepted, newAccepted],
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> declineRequest(String fromUserId, String toUserId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await Future.delayed(const Duration(seconds: 1));
      final updatedPending =
          state.pending
              .where((req) => !(req.from == fromUserId && req.to == toUserId))
              .toList();
      state = state.copyWith(pending: updatedPending, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> removeConnection(
    String fromUserId,
    String toUserId,
    String connectionId,
  ) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await Future.delayed(const Duration(seconds: 1));
      final updatedAccepted =
          state.accepted.where((conn) => conn.id != connectionId).toList();
      state = state.copyWith(accepted: updatedAccepted, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

final connectionProvider =
    StateNotifierProvider<ConnectionNotifier, ConnectionState>((ref) {
      return ConnectionNotifier();
    });

final pendingConnectionsProvider = Provider.family<List<Connection>, String>((
  ref,
  userId,
) {
  final state = ref.watch(connectionProvider);
  return state.pending.where((req) => req.to == userId).toList();
});
