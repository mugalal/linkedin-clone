import 'package:equatable/equatable.dart';

class TypingStatus extends Equatable {
  final String connectionId;
  final bool isTyping;

  const TypingStatus({required this.connectionId, required this.isTyping});

  factory TypingStatus.fromJson(Map<String, dynamic> json) {
    return TypingStatus(
      connectionId: json['connectionId'] as String,
      isTyping: json['isTyping'] as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {'connectionId': connectionId, 'isTyping': isTyping};
  }

  @override
  List<Object?> get props => [connectionId, isTyping];
}
