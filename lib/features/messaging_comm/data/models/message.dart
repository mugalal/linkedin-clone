import 'package:equatable/equatable.dart';

class Message extends Equatable {
  final String id;
  final String content;
  final String? mediaUrl;
  final String? mediaType;
  final String? fileName;
  final DateTime timestamp;
  final String status; // 'sending', 'sent', 'delivered', 'read', 'error'
  final bool isSender;

  const Message({
    required this.id,
    required this.content,
    this.mediaUrl,
    this.mediaType,
    this.fileName,
    required this.timestamp,
    this.status = 'sent',
    this.isSender = false,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    final media = json['media'] as Map<String, dynamic>?;
    return Message(
      id: json['id'] as String? ?? '',
      content: json['content'] as String? ?? '',
      mediaUrl: media != null ? media['url'] as String? : null,
      mediaType: media != null ? media['type'] as String? : null,
      fileName: media != null ? media['fileName'] as String? : null,
      timestamp: DateTime.parse(json['timestamp'] as String),
      status: json['status'] as String? ?? 'sent',
      isSender: json['isSender'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      if (mediaUrl != null && mediaType != null)
        'media': {'url': mediaUrl, 'type': mediaType, 'fileName': fileName},
      'timestamp': timestamp.toIso8601String(),
      'status': status,
      'isSender': isSender,
    };
  }

  @override
  List<Object?> get props => [
    id,
    content,
    mediaUrl,
    mediaType,
    fileName,
    timestamp,
    status,
    isSender,
  ];

  Message copyWith({
    String? id,
    String? content,
    String? mediaUrl,
    String? mediaType,
    String? fileName,
    DateTime? timestamp,
    String? status,
    bool? isSender,
  }) {
    return Message(
      id: id ?? this.id,
      content: content ?? this.content,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      mediaType: mediaType ?? this.mediaType,
      fileName: fileName ?? this.fileName,
      timestamp: timestamp ?? this.timestamp,
      status: status ?? this.status,
      isSender: isSender ?? this.isSender,
    );
  }
}
