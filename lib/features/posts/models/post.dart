enum PostType { text, image, video, document, link }

class Post {
  final String id;
  final String userId;
  final String? companyId;
  final String content;
  final List<String> mediaUrls;
  final String? mediaType;
  final String? linkUrl;
  final int likes;
  final int comments;
  final int shares;
  final DateTime timestamp;
  final DateTime editedAt;
  final String visibility;
  final PostType type;
  final bool liked;
  final bool saved;
  final bool myPost;
  final List<String> taggedUserIds;

  Post({
    required this.id,
    required this.userId,
    this.companyId,
    required this.content,
    required this.mediaUrls,
    this.mediaType,
    this.linkUrl,
    required this.likes,
    required this.comments,
    required this.shares,
    required this.timestamp,
    required this.editedAt,
    required this.visibility,
    required this.type,
    this.liked = false,
    this.saved = false,
    this.myPost = false,
    this.taggedUserIds = const [],
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    print('Post JSON: $json');
    final mediaUrl = json['media_url'] as String?;
    final mediaUrlsList =
        (json['media_urls'] as List<dynamic>?)
            ?.map((url) => url as String)
            .toList();
    final mappedMediaUrls =
        mediaUrlsList ??
        (mediaUrl != null && mediaUrl.trim().isNotEmpty ? [mediaUrl] : []);
    print(
      'Post.fromJson: media_url=$mediaUrl, media_urls=$mediaUrlsList, mappedMediaUrls=$mappedMediaUrls',
    );

    return Post(
      id: json['id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? json['user id']?.toString() ?? '',
      companyId: json['company_id']?.toString(),
      content: json['content']?.toString() ?? '',
      mediaUrls: mappedMediaUrls,
      mediaType: json['media_type'] as String?,
      linkUrl: json['link_url'] as String?,
      likes: json['likes'] as int? ?? json['like_count'] as int? ?? 0,
      comments: json['comments'] as int? ?? json['comment_count'] as int? ?? 0,
      shares:
          json['shares'] as int? ??
          json['share_count'] as int? ??
          json['repost_count'] as int? ??
          0,
      timestamp: DateTime.parse(
        json['timestamp'] as String? ??
            json['created_at'] as String? ??
            DateTime.now().toIso8601String(),
      ),
      editedAt: DateTime.parse(
        json['edited_at'] as String? ?? DateTime.now().toIso8601String(),
      ),
      visibility: json['visibility'] as String? ?? 'public',
      type: PostType.values.firstWhere(
        (e) => e.toString() == 'PostType.${json['type'] as String? ?? 'text'}',
        orElse: () => PostType.text,
      ),
      liked: json['liked'] as bool? ?? false,
      saved: json['saved'] as bool? ?? false,
      myPost: json['mypost'] as bool? ?? false,
      taggedUserIds: List<String>.from(json['tagged_user_ids'] ?? []),
    );
  }

  Post copyWith({
    String? id,
    String? userId,
    String? companyId,
    String? content,
    List<String>? mediaUrls,
    String? mediaType,
    String? linkUrl,
    int? likes,
    int? comments,
    int? shares,
    DateTime? timestamp,
    DateTime? editedAt,
    String? visibility,
    PostType? type,
    bool? liked,
    bool? saved,
    bool? myPost,
    List<String>? taggedUserIds,
  }) {
    return Post(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      companyId: companyId ?? this.companyId,
      content: content ?? this.content,
      mediaUrls: mediaUrls ?? this.mediaUrls,
      mediaType: mediaType ?? this.mediaType,
      linkUrl: linkUrl ?? this.linkUrl,
      likes: likes ?? this.likes,
      comments: comments ?? this.comments,
      shares: shares ?? this.shares,
      timestamp: timestamp ?? this.timestamp,
      editedAt: editedAt ?? this.editedAt,
      visibility: visibility ?? this.visibility,
      type: type ?? this.type,
      liked: liked ?? this.liked,
      saved: saved ?? this.saved,
      myPost: myPost ?? this.myPost,
      taggedUserIds: taggedUserIds ?? this.taggedUserIds,
    );
  }
}
