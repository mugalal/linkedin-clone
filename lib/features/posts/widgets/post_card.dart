import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:logger/logger.dart';
import 'package:project/features/auth/domain/auth_provider.dart';
import 'package:project/features/posts/models/post.dart';
import 'package:project/features/posts/models/comment.dart';
import 'package:project/features/posts/providers/post_provider.dart';
import 'package:project/routes/app_routes.dart';
import 'package:project/features/posts/widgets/media_preview.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:project/config/app_config.dart';
import 'package:project/core/services/notifications/notification_helper.dart';

class PostCard extends ConsumerStatefulWidget {
  final Post post;
  final String currentUserId;
  final List<Comment> previewComments;

  const PostCard({
    super.key,
    required this.post,
    required this.currentUserId,
    required this.previewComments,
  });

  @override
  ConsumerState<PostCard> createState() => _PostCardState();
}

class _PostCardState extends ConsumerState<PostCard> {
  final Logger logger = Logger();
  bool _isExpanded = false;
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  String? _userName;
  final Map<String, String> _taggedUserNames = {};
  final String baseUrl = AppConfig.apiUrl;

  @override
  void initState() {
    super.initState();
    _fetchUserName();
    _fetchTaggedUserNames();
    _fetchPreviewComments();
  }

  Future<void> _fetchUserName() async {
    try {
      final token = await _secureStorage.read(key: 'auth_token');
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/api/profiles/${widget.post.userId}'),
        headers: {'Authorization': 'Bearer $token'},
      );

      logger.i('PostCard: Response status: ${response.statusCode}');
      logger.i('PostCard: Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final profile = data['profile'];
        final userName =
            profile['userName'] ??
            profile['username'] ??
            '${profile['firstName'] ?? ''} ${profile['lastName'] ?? ''}'.trim();
        if (mounted) {
          setState(() {
            _userName = userName.isNotEmpty ? userName : widget.post.userId;
          });
        }
      } else {
        throw Exception(
          'Failed to fetch user profile: ${response.statusCode}, ${response.body}',
        );
      }
    } catch (e) {
      logger.e(
        'PostCard: Error fetching user profile for ${widget.post.userId}: $e',
      );
      if (mounted) {
        setState(() {
          _userName = widget.post.userId;
        });
      }
      if (e.toString().contains('401') ||
          e.toString().contains('Invalid token')) {
        ref.read(authProvider.notifier).logout();
        Navigator.of(context).pushReplacementNamed(AppRoutes.login);
      }
    }
  }

  Future<void> _fetchTaggedUserNames() async {
    for (String userId in widget.post.taggedUserIds) {
      final name = await _fetchUserNameById(userId);
      if (mounted) {
        setState(() {
          _taggedUserNames[userId] = name;
        });
      }
    }
  }

  Future<void> _fetchPreviewComments() async {
    try {
      final comments = await ref
          .read(postProvider.notifier)
          .fetchComments(widget.post.id);
      if (mounted) {
        setState(() {
          // Update with the provided previewComments or fetch the first comment
          widget.previewComments.clear();
          widget.previewComments.addAll(comments.take(1).toList());
        });
      }
    } catch (e) {
      logger.e('PostCard: Error fetching preview comments: $e');
      if (e.toString().contains('401') ||
          e.toString().contains('Invalid token')) {
        ref.read(authProvider.notifier).logout();
        Navigator.of(context).pushReplacementNamed(AppRoutes.login);
      }
    }
  }

  Future<String> _fetchUserNameById(String userId) async {
    try {
      final token = await _secureStorage.read(key: 'auth_token');
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/api/profiles/$userId'),
        headers: {'Authorization': 'Bearer $token'},
      );

      logger.i(
        'PostCard: Response status for userId $userId: ${response.statusCode}',
      );
      logger.i('PostCard: Response body for userId $userId: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final profile = data['profile'];
        return profile['userName'] ??
            profile['username'] ??
            '${profile['firstName'] ?? ''} ${profile['lastName'] ?? ''}'
                .trim() ??
            userId;
      } else {
        logger.w('PostCard: 404 for userId $userId - Resource not found');
        return userId;
      }
    } catch (e) {
      logger.e('PostCard: Error fetching tagged user profile for $userId: $e');
      return userId;
    }
  }

  Future<String> _fetchCommentUserName(String userId) async {
    return _fetchUserNameById(userId);
  }

  Future<void> _toggleLike() async {
    try {
      logger.e('choosing like or unlike:');
      if (widget.post.liked) {
        await ref.read(postProvider.notifier).unlikePost(widget.post.id);
      } else {
        await ref.read(postProvider.notifier).likePost(widget.post.id);
        NotificationHelper().mockLikeNotifications();
      }
    } catch (e) {
      logger.e('PostCard: Error toggling like: $e');
      if (e.toString().contains('401') ||
          e.toString().contains('Invalid token')) {
        ref.read(authProvider.notifier).logout();
        Navigator.of(context).pushReplacementNamed(AppRoutes.login);
      }
    }
  }

  Future<void> _toggleSave() async {
    try {
      if (widget.post.saved) {
        await ref.read(postProvider.notifier).unsavePost(widget.post.id);
      } else {
        await ref.read(postProvider.notifier).savePost(widget.post.id);
      }
    } catch (e) {
      logger.e('PostCard: Error toggling save: $e');
      if (e.toString().contains('401') ||
          e.toString().contains('Invalid token')) {
        ref.read(authProvider.notifier).logout();
        Navigator.of(context).pushReplacementNamed(AppRoutes.login);
      }
    }
  }

  Future<void> _showShareDialog() async {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Share Post'),
          content: const Text('Where would you like to share this post?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                await _sharePost();
              },
              child: const Text('Share on Feed'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                await _sharePost();
              },
              child: const Text('Share via Message'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _sharePost() async {
    try {
      await ref.read(postProvider.notifier).sharePost(widget.post.id);
    } catch (e) {
      logger.e('PostCard: Error sharing post: $e');
      if (e.toString().contains('401') ||
          e.toString().contains('Invalid token')) {
        ref.read(authProvider.notifier).logout();
        Navigator.of(context).pushReplacementNamed(AppRoutes.login);
      }
    }
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays > 0) {
      return '${difference.inDays}d';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m';
    } else {
      return 'Just now';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(horizontal: 0),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CircleAvatar(
                  radius: 20,
                  backgroundColor: Colors.grey,
                  child: Icon(Icons.person, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              _userName ?? 'Loading...',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          if (widget.post.myPost)
                            PopupMenuButton<String>(
                              onSelected: (value) async {
                                if (value == 'edit') {
                                  Navigator.pushNamed(
                                    context,
                                    AppRoutes.editPost,
                                    arguments: widget.post,
                                  );
                                } else if (value == 'delete') {
                                  try {
                                    await ref
                                        .read(postProvider.notifier)
                                        .deletePost(widget.post.id);
                                  } catch (e) {
                                    logger.e(
                                      'PostCard: Error deleting post: $e',
                                    );
                                    if (e.toString().contains('401') ||
                                        e.toString().contains(
                                          'Invalid token',
                                        )) {
                                      ref.read(authProvider.notifier).logout();
                                      Navigator.of(
                                        context,
                                      ).pushReplacementNamed(AppRoutes.login);
                                    }
                                  }
                                }
                              },
                              itemBuilder:
                                  (context) => [
                                    const PopupMenuItem(
                                      value: 'edit',
                                      child: Text('Edit'),
                                    ),
                                    const PopupMenuItem(
                                      value: 'delete',
                                      child: Text('Delete'),
                                    ),
                                  ],
                              icon: const Icon(Icons.more_horiz),
                            ),
                        ],
                      ),
                      const Text(
                        'CEO at LinkedIn',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      Row(
                        children: [
                          Text(
                            _formatTimestamp(widget.post.timestamp),
                            style: const TextStyle(
                              fontSize: 10,
                              color: Colors.grey,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.public,
                            size: 10,
                            color: Colors.grey,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () {
                setState(() {
                  _isExpanded = !_isExpanded;
                });
              },
              child: Text(
                widget.post.content,
                maxLines: _isExpanded ? null : 3,
                overflow: _isExpanded ? null : TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 14),
              ),
            ),
            if (!_isExpanded && widget.post.content.length > 100)
              GestureDetector(
                onTap: () {
                  setState(() {
                    _isExpanded = true;
                  });
                },
                child: const Text(
                  '...see more',
                  style: TextStyle(color: Colors.grey, fontSize: 14),
                ),
              ),
            if (widget.post.taggedUserIds.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8.0,
                children:
                    widget.post.taggedUserIds.map((userId) {
                      return Chip(
                        label: Text(
                          _taggedUserNames[userId] ?? userId,
                          style: const TextStyle(fontSize: 12),
                        ),
                        backgroundColor: Colors.blue[50],
                        labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                        padding: const EdgeInsets.all(2),
                      );
                    }).toList(),
              ),
            ],
            const SizedBox(height: 12),
            MediaPreview(post: widget.post),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.favorite_border, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  '${widget.post.likes} likes',
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
                const Spacer(),
                Text(
                  '${widget.post.comments} comments • ${widget.post.shares} shares',
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ],
            ),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildActionButton(
                  icon:
                      widget.post.liked
                          ? Icons.favorite
                          : Icons.favorite_border,
                  label: 'Like',
                  color: widget.post.liked ? Colors.red : Colors.grey,
                  onTap: _toggleLike,
                ),
                _buildActionButton(
                  icon: Icons.comment,
                  label: 'Comment',
                  color: Colors.grey,
                  onTap: () {
                    NotificationHelper().mockCommentNotifications();
                    Navigator.pushNamed(
                      context,
                      AppRoutes.postDetail,
                      arguments: {
                        'postId': widget.post.id,
                        'post': widget.post,
                      },
                    );
                  },
                ),
                _buildActionButton(
                  icon: Icons.share,
                  label: 'Share',
                  color: Colors.grey,
                  onTap: _showShareDialog,
                ),
                _buildActionButton(
                  icon:
                      widget.post.saved
                          ? Icons.bookmark
                          : Icons.bookmark_border,
                  label: 'Save',
                  color: widget.post.saved ? Colors.blue : Colors.grey,
                  onTap: _toggleSave,
                ),
                _buildActionButton(
                  icon: Icons.send,
                  label: 'Send',
                  color: Colors.grey,
                  onTap: () {},
                ),
              ],
            ),
            if (widget.previewComments.isNotEmpty) ...[
              const Divider(),
              ...widget.previewComments
                  .take(1)
                  .map(
                    (comment) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const CircleAvatar(
                            radius: 16,
                            backgroundColor: Colors.grey,
                            child: Icon(
                              Icons.person,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.grey[100],
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.grey.withOpacity(0.2),
                                    spreadRadius: 1,
                                    blurRadius: 3,
                                    offset: const Offset(0, 1),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  FutureBuilder(
                                    future: _fetchCommentUserName(
                                      comment.userId,
                                    ),
                                    builder: (context, snapshot) {
                                      if (snapshot.connectionState ==
                                          ConnectionState.waiting) {
                                        return const Text(
                                          'Loading...',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey,
                                          ),
                                        );
                                      } else if (snapshot.hasError) {
                                        return Text(
                                          'User: ${comment.userId}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                          ),
                                        );
                                      } else {
                                        return Text(
                                          snapshot.data?.toString() ??
                                              comment.userId,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                          ),
                                        );
                                      }
                                    },
                                  ),
                                  Text(
                                    comment.content,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              if (widget.post.comments > 1)
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: GestureDetector(
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        AppRoutes.postDetail,
                        arguments: {
                          'postId': widget.post.id,
                          'post': widget.post,
                        },
                      );
                    },
                    child: Text(
                      'View all ${widget.post.comments} comments',
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(color: color, fontSize: 14)),
        ],
      ),
    );
  }
}
