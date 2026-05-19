// In lib/core/services/notifications/models/connection_request_notification_model.dart
class ConnectionRequestNotificationModel {
  final String connectionId;
  final String requesterId;
  final String? firstName;
  final String? lastName;
  final String requestedAt;
  bool isRead;

  ConnectionRequestNotificationModel({
    required this.connectionId,
    required this.requesterId,
    this.firstName,
    this.lastName,
    required this.requestedAt,
    this.isRead = false,
  });

  factory ConnectionRequestNotificationModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return ConnectionRequestNotificationModel(
      connectionId: json['connection_id'] ?? json['id'],
      requesterId: json['requester_id'] ?? '',
      firstName: json['first_name'],
      lastName: json['last_name'],
      requestedAt: json['requested_at'] ?? DateTime.now().toIso8601String(),
      isRead: json['isRead'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'connection_id': connectionId,
      'requester_id': requesterId,
      'first_name': firstName,
      'last_name': lastName,
      'requested_at': requestedAt,
      'isRead': isRead,
    };
  }
}
