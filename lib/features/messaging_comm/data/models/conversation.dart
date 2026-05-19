import 'package:equatable/equatable.dart';

class Conversation extends Equatable {
  final String id;
  final String connectionId;
  final String connectionName;
  final String? profilePictureUrl;
  final String lastMessage;
  final DateTime lastMessageTime;
  final int unreadCount;
  final String? folderId;

  const Conversation({
    required this.id,
    required this.connectionId,
    required this.connectionName,
    this.profilePictureUrl,
    required this.lastMessage,
    required this.lastMessageTime,
    required this.unreadCount,
    this.folderId,
  });

  Conversation copyWith({
    String? id,
    String? connectionId,
    String? connectionName,
    String? lastMessage,
    DateTime? lastMessageTime,
    String? profilePictureUrl,
    int? unreadCount,
    String? folderId,
  }) {
    return Conversation(
      id: id ?? this.id,
      connectionId: connectionId ?? this.connectionId,
      connectionName: connectionName ?? this.connectionName,
      profilePictureUrl: profilePictureUrl ?? this.profilePictureUrl,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageTime: lastMessageTime ?? this.lastMessageTime,
      unreadCount: unreadCount ?? this.unreadCount,
      folderId: folderId ?? this.folderId,
    );
  }

  factory Conversation.fromJson(Map<String, dynamic> json) {
    final participants = (json['participants'] as List<dynamic>).cast<String>();
    final currentUserId =
        '30480c04-381a-4669-a931-0b317b0d7af56'; // Replace with actual user ID from AuthService
    final connectionId = participants.firstWhere(
      (id) => id != currentUserId,
      orElse: () => participants[0],
    );
    final firstName = json['firstName'] as String? ?? '';
    final lastName = json['lastName'] as String? ?? '';
    final connectionName = '$firstName $lastName'.trim();

    return Conversation(
      id: json['id'] as String,
      connectionId: connectionId,
      connectionName:
          connectionName.isNotEmpty ? connectionName : 'Unknown User',
      profilePictureUrl: json['profilePictureUrl'] as String?,
      lastMessage: json['lastMessage'] as String? ?? '',
      lastMessageTime: DateTime.parse(
        json['timestamp'] as String? ?? DateTime.now().toIso8601String(),
      ),
      unreadCount: json['unreadCount'] as int? ?? 0,
      folderId: json['folderId'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'participants': [connectionId], // Simplified for server
      'connectionName': connectionName,
      'profilePictureUrl': profilePictureUrl,
      'lastMessage': lastMessage,
      'timestamp': lastMessageTime.toIso8601String(),
      'unreadCount': unreadCount,
      'folderId': folderId,
    };
  }

  @override
  List<Object?> get props => [
    id,
    connectionId,
    connectionName,
    profilePictureUrl,
    lastMessage,
    lastMessageTime,
    unreadCount,
    folderId,
  ];
}
