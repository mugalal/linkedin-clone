class Comment {
  final String id;
  final String? postId; // Made optional
  final String userId;
  final String content;
  final DateTime createdAt;
  final DateTime? editedAt; // Made optional
  final int likeCount; // Default to 0
  final int replyCount; // Default to 0
  final String? parentCommentId;

  Comment({
    required this.id,
    this.postId,
    required this.userId,
    required this.content,
    required this.createdAt,
    this.editedAt,
    this.likeCount = 0,
    this.replyCount = 0,
    this.parentCommentId,
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    print('Comment JSON: $json'); // Debug log
    return Comment(
      id: json['comment_id']?.toString() ?? json['id']?.toString() ?? '',
      postId: json['post_id']?.toString(),
      userId: json['user_id']?.toString() ?? '',
      content: json['content']?.toString() ?? '',
      createdAt: DateTime.parse(
        json['created_at']?.toString() ?? DateTime.now().toIso8601String(),
      ),
      editedAt:
          json['edited_at'] != null
              ? DateTime.parse(json['edited_at'].toString())
              : null,
      likeCount: (json['like_count'] as num?)?.toInt() ?? 0,
      replyCount: (json['reply_count'] as num?)?.toInt() ?? 0,
      parentCommentId: json['parent_comment_id']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'comment_id': id, // Use comment_id to match GET response
    if (postId != null) 'post_id': postId,
    'user_id': userId,
    'content': content,
    'created_at': createdAt.toIso8601String(),
    if (editedAt != null) 'edited_at': editedAt!.toIso8601String(),
    'like_count': likeCount,
    'reply_count': replyCount,
    if (parentCommentId != null) 'parent_comment_id': parentCommentId,
  };
}
