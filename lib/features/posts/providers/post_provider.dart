import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:project/core/services/auth_service.dart';
import 'package:project/features/posts/models/post.dart';
import 'package:project/features/posts/models/comment.dart';
import 'package:project/features/posts/services/post_service.dart';

class PostState {
  final List<Post> posts;
  final List<String> savedPostIds;
  final List<CompanyUpdate> updates;
  final bool isLoading;
  final String? error;

  PostState({
    this.posts = const [],
    this.savedPostIds = const [],
    this.updates = const [],
    this.isLoading = false,
    this.error,
  });

  PostState copyWith({
    List<Post>? posts,
    List<String>? savedPostIds,
    bool? isLoading,
    String? error,
    List<CompanyUpdate>? updates,
  }) {
    return PostState(
      posts: posts ?? this.posts,
      savedPostIds: savedPostIds ?? this.savedPostIds,
      updates: updates ?? this.updates,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class PostNotifier extends StateNotifier<PostState> {
  final PostService _postService;

  PostNotifier(this._postService) : super(PostState());

  Future<void> fetchAllPosts() async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      final posts = await _postService.fetchAllPosts();
      final savedPostIds = await _postService.getSavedPostsForUser();

      // Create a map of existing posts to preserve liked and saved states
      final existingPostsMap = {for (var post in state.posts) post.id: post};

      final updatedPosts =
          posts.map((post) {
            final existingPost = existingPostsMap[post.id];
            return post.copyWith(
              saved: savedPostIds.contains(post.id),
              liked: existingPost?.liked ?? post.liked,
            );
          }).toList();

      state = state.copyWith(
        posts: updatedPosts,
        savedPostIds: savedPostIds,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }

  Future<void> fetchPosts() async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      final posts = await _postService.fetchPosts();
      final savedPostIds = await _postService.getSavedPostsForUser();

      // Create a map of existing posts to preserve liked and saved states
      final existingPostsMap = {for (var post in state.posts) post.id: post};

      final updatedPosts =
          posts.map((post) {
            final existingPost = existingPostsMap[post.id];
            return post.copyWith(
              saved: savedPostIds.contains(post.id),
              liked: existingPost?.liked ?? post.liked,
            );
          }).toList();

      state = state.copyWith(
        posts: updatedPosts,
        savedPostIds: savedPostIds,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }

  Future<void> fetchUserPosts() async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      final posts = await _postService.fetchUserPosts();
      final savedPostIds = await _postService.getSavedPostsForUser();

      // Create a map of existing posts to preserve liked and saved states
      final existingPostsMap = {for (var post in state.posts) post.id: post};

      final updatedPosts =
          posts.map((post) {
            final existingPost = existingPostsMap[post.id];
            return post.copyWith(
              saved: savedPostIds.contains(post.id),
              liked: existingPost?.liked ?? post.liked,
              myPost: true, // Since these are the user's posts
            );
          }).toList();

      state = state.copyWith(
        posts: updatedPosts,
        savedPostIds: savedPostIds,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }

  Future<void> searchPosts(String keyword) async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      final posts = await _postService.searchPosts(keyword);
      final savedPostIds = await _postService.getSavedPostsForUser();

      // Create a map of existing posts to preserve liked and saved states
      final existingPostsMap = {for (var post in state.posts) post.id: post};

      final updatedPosts =
          posts.map((post) {
            final existingPost = existingPostsMap[post.id];
            return post.copyWith(
              saved: savedPostIds.contains(post.id),
              liked: existingPost?.liked ?? post.liked,
            );
          }).toList();

      state = state.copyWith(
        posts: updatedPosts,
        savedPostIds: savedPostIds,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }

  Future getSavedPosts() async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      // Fetch saved post IDs
      final savedPostIds = await _postService.getSavedPostsForUser();

      // If there are no saved posts, clear the posts list and return
      if (savedPostIds.isEmpty) {
        state = state.copyWith(
          posts: [],
          savedPostIds: savedPostIds,
          isLoading: false,
        );
        return;
      }

      // Fetch posts from both the feed and the user's own posts
      final feedPosts = await _postService.fetchPosts(); // /api/posts/me/feed
      final userPosts = await _postService.fetchUserPosts(); // /api/posts/me

      // Combine the two lists, removing duplicates based on post.id
      final allPostsMap = <String, Post>{};
      for (var post in feedPosts) {
        allPostsMap[post.id] = post;
      }
      for (var post in userPosts) {
        allPostsMap[post.id] = post.copyWith(myPost: true);
      }
      final allPosts = allPostsMap.values.toList();

      // Filter to only include saved posts
      final updatedSavedPosts =
          allPosts
              .where((post) => savedPostIds.contains(post.id))
              .map((post) => post.copyWith(saved: true))
              .toList();

      state = state.copyWith(
        posts: updatedSavedPosts,
        savedPostIds: savedPostIds,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load saved posts: $e',
      );
      rethrow;
    }
  }

  Future<Post> createPost(Post post) async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      final newPost = await _postService.createPost(post);
      final savedPostIds = await _postService.getSavedPostsForUser();
      final updatedPost = newPost.copyWith(
        saved: savedPostIds.contains(newPost.id),
      );
      final updatedPosts = [updatedPost, ...state.posts];
      state = state.copyWith(
        posts: updatedPosts,
        savedPostIds: savedPostIds,
        isLoading: false,
      );
      return newPost;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }

  Future<void> editPost(
    String postId,
    String content,
    String visibility,
  ) async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      final updatedPost = await _postService.editPost(
        postId,
        content,
        visibility,
      );
      final updatedPosts =
          state.posts.map((post) {
            if (post.id == postId) {
              return updatedPost.copyWith(saved: post.saved, liked: post.liked);
            }
            return post;
          }).toList();
      state = state.copyWith(posts: updatedPosts, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }

  Future<void> deletePost(String postId) async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      await _postService.deletePost(postId);
      final updatedPosts =
          state.posts.where((post) => post.id != postId).toList();
      final updatedSavedPostIds =
          state.savedPostIds.where((id) => id != postId).toList();
      state = state.copyWith(
        posts: updatedPosts,
        savedPostIds: updatedSavedPostIds,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }

  Future<void> likePost(String postId) async {
    // Optimistically update the UI
    final updatedPosts =
        state.posts.map((post) {
          if (post.id == postId) {
            return post.copyWith(likes: post.likes + 1, liked: true);
          }
          return post;
        }).toList();
    state = state.copyWith(posts: updatedPosts);

    try {
      await _postService.likePost(postId);
    } catch (e) {
      // Revert on failure
      final revertedPosts =
          state.posts.map((post) {
            if (post.id == postId) {
              return post.copyWith(likes: post.likes - 1, liked: false);
            }
            return post;
          }).toList();
      state = state.copyWith(posts: revertedPosts);
      rethrow;
    }
  }

  Future<void> unlikePost(String postId) async {
    // Optimistically update the UI
    final updatedPosts =
        state.posts.map((post) {
          if (post.id == postId) {
            return post.copyWith(likes: post.likes - 1, liked: false);
          }
          return post;
        }).toList();
    state = state.copyWith(posts: updatedPosts);

    try {
      await _postService.unlikePost(postId);
    } catch (e) {
      // Revert on failure
      final revertedPosts =
          state.posts.map((post) {
            if (post.id == postId) {
              return post.copyWith(likes: post.likes + 1, liked: true);
            }
            return post;
          }).toList();
      state = state.copyWith(posts: revertedPosts);
      rethrow;
    }
  }

  Future<Comment> commentOnPost(String postId, String content) async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      final comment = await _postService.commentOnPost(postId, content);
      final updatedPosts =
          state.posts.map((post) {
            if (post.id == postId) {
              return post.copyWith(comments: post.comments + 1);
            }
            return post;
          }).toList();
      state = state.copyWith(posts: updatedPosts, isLoading: false);
      return comment;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }

  Future<List<Comment>> fetchComments(String postId) async {
    try {
      final comments = await _postService.fetchComments(postId);
      return comments;
    } catch (e) {
      state = state.copyWith(error: 'Failed to fetch comments: $e');
      throw Exception('Failed to fetch comments: $e');
    }
  }

  Future<void> sharePost(String postId) async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      await _postService.sharePost(postId);
      final updatedPosts =
          state.posts.map((post) {
            if (post.id == postId) {
              return post.copyWith(shares: post.shares + 1);
            }
            return post;
          }).toList();
      state = state.copyWith(posts: updatedPosts, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }

  Future<void> savePost(String postId) async {
    try {
      await _postService.savePost(postId);
      final updatedSavedPostIds = [...state.savedPostIds, postId];
      final updatedPosts =
          state.posts.map((post) {
            if (post.id == postId) {
              return post.copyWith(saved: true);
            }
            return post;
          }).toList();
      state = state.copyWith(
        posts: updatedPosts,
        savedPostIds: updatedSavedPostIds,
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<void> unsavePost(String postId) async {
    try {
      await _postService.unsavePost(postId);
      final updatedSavedPostIds =
          state.savedPostIds.where((id) => id != postId).toList();
      final updatedPosts =
          state.posts.map((post) {
            if (post.id == postId) {
              return post.copyWith(saved: false);
            }
            return post;
          }).toList();
      state = state.copyWith(
        posts: updatedPosts,
        savedPostIds: updatedSavedPostIds,
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<void> fetchCompanyUpdates() async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      final updates =
          await getAllCompanyUpdates(); // Assuming token is managed by PostService
      state = state.copyWith(updates: updates, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }
}

final postServiceProvider = Provider<PostService>((ref) {
  return PostService();
});

final postProvider = StateNotifierProvider<PostNotifier, PostState>((ref) {
  final postService = ref.watch(postServiceProvider);
  return PostNotifier(postService);
});

class CompanyUpdate {
  final String id;
  final String adminUserId;
  final String companyId;
  final String title;
  final String content;
  final String createdAt;

  CompanyUpdate({
    required this.id,
    required this.adminUserId,
    required this.companyId,
    required this.title,
    required this.content,
    required this.createdAt,
  });

  factory CompanyUpdate.fromJson(Map<String, dynamic> json) {
    return CompanyUpdate(
      id: json['id'],
      adminUserId: json['admin_user_id'],
      companyId: json['company_id'],
      title: json['title'],
      content: json['content'],
      createdAt: json['created_at'],
    );
  }
}

// Function to fetch company updates (assumed to be in PostService or here)
Future<List<CompanyUpdate>> getAllCompanyUpdates() async {
  final url = Uri.parse('${dotenv.env['API_URL']}/api/company/updates');
  final token = await userSessionService.token; // Assuming this is available
  final response = await http.get(
    url,
    headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    },
  );
  if (response.statusCode == 200) {
    final data = jsonDecode(response.body) as List<dynamic>;
    return data.map((json) => CompanyUpdate.fromJson(json)).toList();
  } else {
    final errorJson = jsonDecode(response.body);
    throw Exception(
      'Failed to fetch all company updates: ${errorJson['message'] ?? response.statusCode}',
    );
  }
}
