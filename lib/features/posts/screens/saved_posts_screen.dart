import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:project/features/posts/widgets/post_card.dart';
import 'package:project/features/posts/providers/post_provider.dart';
import 'package:project/core/constants/sizes.dart';
import 'package:project/core/constants/colors.dart';
import 'package:project/features/auth/domain/auth_provider.dart';

class SavedPostsScreen extends ConsumerStatefulWidget {
  const SavedPostsScreen({super.key});

  @override
  ConsumerState<SavedPostsScreen> createState() => _SavedPostsScreenState();
}

class _SavedPostsScreenState extends ConsumerState<SavedPostsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchSavedPosts();
    });
  }

  Future<void> _fetchSavedPosts() async {
    try {
      await ref.read(postProvider.notifier).getSavedPosts();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error fetching saved posts: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final userId = ref.watch(userIdProvider);
    if (userId == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Saved Posts'),
          backgroundColor: AppColors.background,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: const Center(child: Text('Please log in to view saved posts')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved Posts'),
        backgroundColor: AppColors.background,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _fetchSavedPosts,
        child: Consumer(
          builder: (context, ref, child) {
            final postState = ref.watch(postProvider);
            if (postState.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (postState.error != null) {
              return Center(
                child: Text(
                  'Error loading saved posts: ${postState.error}',
                  style: TextStyle(color: AppColors.error),
                ),
              );
            }
            final savedPosts = postState.posts;
            if (savedPosts.isEmpty) {
              return Center(
                child: Text(
                  'No saved posts',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.only(top: AppSizes.paddingMedium),
              itemCount: savedPosts.length,
              itemBuilder: (context, index) {
                final post = savedPosts[index];
                return Column(
                  children: [
                    PostCard(
                      post: post,
                      currentUserId: userId,
                      previewComments:
                          [], // Comments will be fetched by CommentSection
                    ),
                    const SizedBox(height: AppSizes.paddingSmall),
                    Container(height: 8, color: Colors.grey[200]),
                    const SizedBox(height: AppSizes.paddingSmall),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}
