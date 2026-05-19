import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:project/features/posts/providers/post_provider.dart';
import 'package:project/features/posts/screens/post_detail_screen.dart';

class PostSearchDelegate extends SearchDelegate {
  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return Consumer(
      builder: (context, ref, child) {
        // Trigger the search outside the build phase
        if (query.isNotEmpty) {
          Future.microtask(() {
            ref.read(postProvider.notifier).searchPosts(query);
          });
        } else {
          // If query is empty, fetch feed + user's posts to approximate all posts
          Future.microtask(() {
            ref.read(postProvider.notifier).fetchAllPosts(); // Fetch feed posts
            ref.read(postProvider.notifier).fetchPosts(); // Fetch user's posts
          });
        }

        final postState = ref.watch(postProvider);
        final posts = postState.posts;

        if (posts.isEmpty) {
          return const Center(child: Text('No posts found'));
        }

        return ListView.builder(
          itemCount: posts.length,
          itemBuilder: (context, index) {
            final post = posts[index];
            return ListTile(
              leading: const CircleAvatar(child: Icon(Icons.person)),
              title: Text(post.userId),
              subtitle: Text(post.content),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (context) =>
                            PostDetailScreen(postId: post.id, post: post),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return Consumer(
      builder: (context, ref, child) {
        // Trigger the search outside the build phase
        if (query.isNotEmpty) {
          Future.microtask(() {
            ref.read(postProvider.notifier).searchPosts(query);
          });
        } else {
          // If query is empty, fetch feed + user's posts to approximate all posts
          Future.microtask(() {
            ref.read(postProvider.notifier).fetchAllPosts(); // Fetch feed posts
            ref.read(postProvider.notifier).fetchPosts(); // Fetch user's posts
          });
        }

        final postState = ref.watch(postProvider);
        final posts = postState.posts;

        if (posts.isEmpty) {
          return const Center(child: Text('No suggestions'));
        }

        return ListView.builder(
          itemCount: posts.length,
          itemBuilder: (context, index) {
            final post = posts[index];
            return ListTile(
              leading: const CircleAvatar(child: Icon(Icons.person)),
              title: Text(post.userId),
              subtitle: Text(post.content),
              onTap: () {
                query = post.content;
                showResults(context);
              },
            );
          },
        );
      },
    );
  }
}
