import 'package:equatable/equatable.dart';

class MessageRequest extends Equatable {
  final String requestId;
  final String senderId;
  final String receiverId;
  final String content;
  final DateTime timestamp;

  const MessageRequest({
    required this.requestId,
    required this.senderId,
    required this.receiverId,
    required this.content,
    required this.timestamp,
  });

  factory MessageRequest.fromJson(Map<String, dynamic> json) {
    return MessageRequest(
      requestId: json['id'] as String,
      senderId: json['senderId'] as String,
      receiverId: json['receiverId'] as String,
      content: json['content'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': requestId,
      'senderId': senderId,
      'receiverId': receiverId,
      'content': content,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [
    requestId,
    senderId,
    receiverId,
    content,
    timestamp,
  ];
}
