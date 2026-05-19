import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import 'dart:convert';
import 'package:project/features/posts/models/comment.dart';
import 'package:project/features/posts/models/post.dart';
import 'package:project/features/posts/providers/post_provider.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:project/config/app_config.dart';

class CommentSection extends ConsumerStatefulWidget {
  final Post post;
  final VoidCallback? onCommentAdded;

  const CommentSection({required this.post, this.onCommentAdded, super.key});

  @override
  ConsumerState<CommentSection> createState() => CommentSectionState();
}

class CommentSectionState extends ConsumerState<CommentSection> {
  final TextEditingController _commentController = TextEditingController();
  final Logger logger = Logger();
  List<String> _taggedUserIds = [];
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  final String baseUrl = AppConfig.apiUrl;

  Future<String?> _fetchUserIdByUsername(String username) async {
    return await ref.read(postServiceProvider).fetchUserIdByUsername(username);
  }

  Future<String> _fetchUserNameById(String userId) async {
    try {
      final token = await _secureStorage.read(key: 'auth_token');
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final headers = {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      };

      final response = await http.get(
        Uri.parse('$baseUrl/api/profiles/$userId'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final profile = data['profile'];
        return profile['userName'] ??
            profile['username'] ??
            '${profile['firstName'] ?? ''} ${profile['lastName'] ?? ''}'
                .trim() ??
            userId;
      } else {
        logger.e(
          'CommentSection: Failed to fetch user profile: ${response.statusCode} - ${response.body}',
        );
        return userId;
      }
    } catch (e) {
      logger.e('CommentSection: Error fetching user profile: $e');
      return userId;
    }
  }

  Future<void> _addComment() async {
    final content = _commentController.text.trim();
    if (content.isEmpty) return;

    try {
      final comment = await ref
          .read(postProvider.notifier)
          .commentOnPost(widget.post.id, content);
      if (comment.id.isEmpty) {
        logger.e('CommentSection: Comment ID is empty, cannot tag users');
        throw Exception('Comment ID is empty');
      }
      // Collect all tagUser futures
      final tagFutures = <Future<void>>[];
      for (var i = 0; i < _taggedUserIds.length; i++) {
        tagFutures.add(
          ref
              .read(postServiceProvider)
              .tagUser(_taggedUserIds[i], commentId: comment.id),
        );
      }
      await Future.wait(tagFutures);
      _commentController.clear();
      setState(() {
        _taggedUserIds = [];
      });
      if (widget.onCommentAdded != null) {
        widget.onCommentAdded!();
      }
      // Force a rebuild to re-fetch comments
      setState(() {});
    } catch (e) {
      logger.e('CommentSection: Error adding comment: $e');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error adding comment: $e')));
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
    return Column(
      children: [
        // Comment input field
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _commentController,
                      decoration: const InputDecoration(
                        hintText: 'Add a comment...',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) {
                        // Detect @mentions and extract user IDs
                        final matches = RegExp(r'@(\w+)').allMatches(value);
                        final newTaggedUserIds = <String>{};
                        for (var match in matches) {
                          final username = match.group(1)!;
                          _fetchUserIdByUsername(username).then((userId) {
                            if (userId != null) {
                              setState(() {
                                newTaggedUserIds.add(userId);
                                _taggedUserIds = newTaggedUserIds.toList();
                              });
                            }
                          });
                        }
                      },
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.send),
                    onPressed: _addComment,
                  ),
                ],
              ),
              if (_taggedUserIds.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8.0,
                  children:
                      _taggedUserIds.map((userId) {
                        return Chip(
                          label: Text(
                            userId, // Replace with username if available
                            style: const TextStyle(fontSize: 12),
                          ),
                          backgroundColor: Colors.blue[50],
                          labelPadding: const EdgeInsets.symmetric(
                            horizontal: 4,
                          ),
                          padding: const EdgeInsets.all(2),
                          onDeleted: () {
                            setState(() {
                              _taggedUserIds.remove(userId);
                            });
                          },
                        );
                      }).toList(),
                ),
              ],
            ],
          ),
        ),
        // Comments list with FutureBuilder
        FutureBuilder<List<Comment>>(
          future: ref.read(postProvider.notifier).fetchComments(widget.post.id),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(child: Text('No comments yet.'));
            } else {
              final comments = snapshot.data!;
              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: comments.length,
                itemBuilder: (context, index) {
                  final comment = comments[index];
                  return Padding(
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
                                FutureBuilder<String>(
                                  future: _fetchUserNameById(comment.userId),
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
                                        snapshot.data ?? comment.userId,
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
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Text(
                                      _formatTimestamp(comment.createdAt),
                                      style: const TextStyle(
                                        fontSize: 10,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            }
          },
        ),
      ],
    );
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }
}
