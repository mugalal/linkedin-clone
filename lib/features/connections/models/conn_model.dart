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
class Follow {
  final String followerId;
  final String followedId;
  final String? createdAt;

  Follow({required this.followerId, required this.followedId, this.createdAt});

  factory Follow.fromJson(Map<String, dynamic> json) {
    return Follow(
      followerId: json['follower_id'] as String,
      followedId: json['followed_id'] as String,
      createdAt: json['created_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'follower_id': followerId,
      'followed_id': followedId,
      'created_at': createdAt,
    };
  }
  // features/auth/data/models/connection.dart
}

class PendingRequest {
  final String connectionId;
  final String userId;
  final String firstName;
  final String lastName;
  final String? headline;
  final String? profilePictureUrl;
  final DateTime requestedAt;

  PendingRequest({
    required this.connectionId,
    required this.userId,
    required this.firstName,
    required this.lastName,
    this.headline,
    this.profilePictureUrl,
    required this.requestedAt,
  });
}

class SentRequest {
  final String userId;
  final String firstName;
  final String lastName;
  final String? headline;
  final String? profilePictureUrl;
  final DateTime requestedAt;

  SentRequest({
    required this.userId,
    required this.firstName,
    required this.lastName,
    this.headline,
    this.profilePictureUrl,
    required this.requestedAt,
  });
}

class Following {
  final String userId;
  final String? firstName;
  final String? lastName;
  final String? profileImageUrl;

  Following({
    required this.userId,
    this.firstName,
    this.lastName,
    this.profileImageUrl,
  });

  factory Following.fromJson(Map<String, dynamic> json) {
    return Following(
      userId: json['userId'] as String,
      firstName: json['firstName'] as String?,
      lastName: json['lastName'] as String?,
      profileImageUrl: json['profilePictureUrl'] as String?,
    );
  }
}
