import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:project/features/auth/domain/auth_provider.dart';
import 'package:project/features/posts/models/post.dart';
import 'package:project/features/posts/models/comment.dart';
import 'package:project/features/posts/providers/post_provider.dart';
import 'package:project/features/posts/widgets/comment_section.dart';
import 'package:project/features/posts/widgets/post_card.dart';

class PostDetailScreen extends ConsumerStatefulWidget {
  final String postId;
  final Post post;

  const PostDetailScreen({super.key, required this.postId, required this.post});

  @override
  PostDetailScreenState createState() => PostDetailScreenState();
}

class PostDetailScreenState extends ConsumerState<PostDetailScreen> {
  List<Comment> comments = [];
  bool isLoadingComments = false;
  String? commentError;

  @override
  void initState() {
    super.initState();
    _loadComments();
  }

  Future<void> _loadComments() async {
    if (isLoadingComments) return;
    setState(() {
      isLoadingComments = true;
      commentError = null;
    });

    try {
      final fetchedComments = await ref
          .read(postProvider.notifier)
          .fetchComments(widget.postId);
      if (mounted) {
        setState(() {
          comments = fetchedComments;
          print(
            'PostDetailScreen: Loaded ${comments.length} comments for post ID: ${widget.postId}',
          );
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          commentError = e.toString();
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoadingComments = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = ref.watch(userProvider)?.id ?? '';

    return Scaffold(
      appBar: AppBar(title: const Text('Post Details')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Use PostCard to render the post
            PostCard(
              post: widget.post,
              currentUserId: currentUserId,
              previewComments: [], // Comments are handled by CommentSection
            ),
            const SizedBox(height: 16),
            if (isLoadingComments)
              const Center(child: CircularProgressIndicator()),
            if (commentError != null)
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  'Error loading comments: $commentError',
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            CommentSection(
              post: widget.post,
              onCommentAdded: _loadComments, // Refresh comments
            ),
          ],
        ),
      ),
    );
  }
}
