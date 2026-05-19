class MessageNotificationModel {
  final String id;
  final String user_id;
  final String? content;

  final String? action_userid;
  final String? postId;
  final bool is_read;
  final String? createdAt;
  final String? commentId;
  final String? type;

  MessageNotificationModel({
    this.content,
    this.action_userid,
    this.postId,
    required this.is_read,
    this.createdAt,
    this.commentId,
    this.type,
    required this.id,
    required this.user_id,
  });

  factory MessageNotificationModel.fromMap(Map<String, dynamic> json) =>
      MessageNotificationModel(
        id: json["id"],
        user_id: json["user_id"],
        content: json["content"],
        action_userid: json["action_userid"],
        postId: json["postId"],
        is_read: json["is_read"] ?? false,
        createdAt: json["created_at"],
        commentId: json["comment_id"],
        type: json["type"],
      );

  Map<String, String> toMap() => {
    "id": id,
    "user_id": user_id,
    "message": content ?? "",
    "sender_id": action_userid ?? '',
    "chat_id": postId ?? "",
    "is_read": is_read.toString(),
    "created_at": createdAt ?? "",
    "comment_id": commentId ?? "",
    "type": type ?? "",
  };

  MessageNotificationModel copyWith({
    String? content,
    bool? isRead,
    String? createdAt,
    String? commentId,
    String? type,
  }) {
    return MessageNotificationModel(
      id: id,
      user_id: user_id,
      content: content ?? this.content,
      action_userid: action_userid,
      postId: postId,
      is_read: isRead ?? this.is_read,
      createdAt: createdAt ?? this.createdAt,
      commentId: commentId ?? this.commentId,
      type: type ?? this.type,
    );
  }

  @override
  String toString() {
    return 'MessageNotificationModel(id: $id, userId: $user_id, type: $type, content: $content, is_read: $is_read, createdAt: $createdAt, postId: $postId, commentId: $commentId, actionUserId: $action_userid)';
  }
}
