import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:project/features/auth/domain/auth_provider.dart';
import 'package:project/features/posts/providers/post_provider.dart';
import 'package:project/features/search/utils/post_search_delegate.dart';
import 'package:project/features/posts/widgets/post_card.dart';
import 'package:project/features/posts/models/comment.dart';
import 'package:project/core/services/auth_service.dart';
import 'package:project/routes/app_routes.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => SearchScreenState();
}

class SearchScreenState extends ConsumerState<SearchScreen> {
  final List<String> recentSearches = [];
  Map<String, List<Comment>> _postComments = {}; // Store comments for each post

  @override
  void initState() {
    super.initState();
    _loadRecentSearches();
    _fetchSuggestedPostsAndComments();
  }

  Future<void> _loadRecentSearches() async {
    // Recent searches can be wired to local persistence later. Avoid hardcoded
    // demo terms in the portfolio build.
  }

  void _openPostSearch() {
    showSearch(context: context, delegate: PostSearchDelegate());
  }

  Future<void> _openJobs() async {
    final token = await userSessionService.token;
    if (!mounted) return;
    if (token == null || token.isEmpty) {
      Navigator.pushNamed(context, AppRoutes.login);
      return;
    }
    Navigator.pushNamed(context, AppRoutes.jobs, arguments: {'token': token});
  }

  void _openPeople(String currentUserId) {
    Navigator.pushNamed(
      context,
      AppRoutes.connectionsList,
      arguments: {'userId': currentUserId},
    );
  }

  Future<void> _fetchSuggestedPostsAndComments() async {
    // Fetch suggested posts
    await ref.read(postProvider.notifier).fetchPosts();
    final postState = ref.read(postProvider);
    // Fetch comments for each post
    for (var post in postState.posts) {
      try {
        final comments = await ref
            .read(postProvider.notifier)
            .fetchComments(post.id);
        if (mounted) {
          setState(() {
            _postComments[post.id] = comments;
          });
        }
      } catch (e) {
        // Handle error silently; comments will be empty for this post
        if (mounted) {
          setState(() {
            _postComments[post.id] = [];
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = ref.watch(userIdProvider);

    if (currentUserId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Search')),
        body: const Center(child: Text('Please log in to search posts')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: _openPostSearch,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Search LinkedIn Clone',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _SearchFilterChip(
                  icon: Icons.article_outlined,
                  label: 'Posts',
                  onTap: _openPostSearch,
                ),
                _SearchFilterChip(
                  icon: Icons.people_outline,
                  label: 'People',
                  onTap: () => _openPeople(currentUserId),
                ),
                _SearchFilterChip(
                  icon: Icons.work_outline,
                  label: 'Jobs',
                  onTap: _openJobs,
                ),
                _SearchFilterChip(
                  icon: Icons.business_outlined,
                  label: 'Companies',
                  onTap: _openPostSearch,
                ),
              ],
            ),
            if (recentSearches.isEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'Use the filters above to search posts, people, jobs, and company updates.',
                style: TextStyle(color: Colors.grey[700]),
              ),
            ],
            const SizedBox(height: 16),
            const Text(
              'Suggested Posts',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Consumer(
                builder: (context, ref, child) {
                  final postState = ref.watch(postProvider);
                  if (postState.isLoading && postState.posts.isEmpty) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (postState.posts.isEmpty) {
                    return const Center(child: Text('No posts available'));
                  }
                  return ListView.builder(
                    itemCount: postState.posts.length,
                    itemBuilder: (context, index) {
                      final post = postState.posts[index];
                      return PostCard(
                        post: post,
                        currentUserId: currentUserId,
                        previewComments: _postComments[post.id] ?? [],
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchFilterChip extends StatelessWidget {
  const _SearchFilterChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: Icon(icon, size: 18),
      label: Text(label),
      onPressed: onTap,
    );
  }
}
