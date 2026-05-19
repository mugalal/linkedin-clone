import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart'; // For multipart requests
import 'package:logger/logger.dart';
import 'package:project/features/posts/models/post.dart';
import 'package:project/features/posts/models/comment.dart';
import 'dart:io';
import 'package:project/config/app_config.dart';

class PostService {
  final String baseUrl = AppConfig.apiUrl;
  final FlutterSecureStorage _secureStorage;
  final Logger logger = Logger();

  PostService({FlutterSecureStorage? secureStorage})
    : _secureStorage = secureStorage ?? const FlutterSecureStorage();

  Future<String?> _getToken() async {
    final token = await _secureStorage.read(key: 'auth_token');
    if (token == null) {
      logger.w('PostService: No authentication token found');
    }
    return token;
  }

  Future<Map<String, String>> _getHeaders() async {
    final token = await _getToken();
    if (token == null) {
      throw Exception('No authentication token found');
    }
    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
  }

  Future<List<Post>> fetchPosts() async {
    try {
      final headers = await _getHeaders();

      logger.i('PostService: Fetching posts from $baseUrl/api/posts/me/feed\n');
      final response = await http.get(
        Uri.parse('$baseUrl/api/posts/me/feed'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        final posts = data.map((json) => Post.fromJson(json)).toList();
        logger.i('PostService: Successfully fetched ${posts.length} posts');
        return posts;
      } else {
        logger.e(
          'PostService: Failed to fetch posts: ${response.statusCode} - ${response.body}',
        );
        throw Exception('Failed to fetch posts: ${response.statusCode}');
      }
    } catch (e) {
      logger.e('PostService: Error fetching posts: $e');
      rethrow;
    }
  }

  Future<List<Post>> fetchAllPosts() async {
    return fetchPosts(); // For consistency with the current version
  }

  Future<List<Post>> fetchUserPosts() async {
    try {
      final headers = await _getHeaders();
      logger.i('PostService: Fetching user posts from $baseUrl/api/posts/me');
      final response = await http.get(
        Uri.parse('$baseUrl/api/posts/me'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        final posts = data.map((json) => Post.fromJson(json)).toList();
        logger.i(
          'PostService: Successfully fetched ${posts.length} user posts',
        );
        return posts;
      } else {
        logger.e(
          'PostService: Failed to fetch user posts: ${response.statusCode} - ${response.body}',
        );
        throw Exception('Failed to fetch user posts: ${response.statusCode}');
      }
    } catch (e) {
      logger.e('PostService: Error fetching user posts: $e');
      rethrow;
    }
  }

  Future<List<Post>> searchPosts(String keyword) async {
    try {
      final headers = await _getHeaders();
      logger.i('PostService: Searching posts with keyword: $keyword');
      final response = await http.get(
        Uri.parse('$baseUrl/api/posts/search?keyword=$keyword'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        final posts = data.map((json) => Post.fromJson(json)).toList();
        logger.i(
          'PostService: Found ${posts.length} posts for keyword: $keyword',
        );
        return posts;
      } else {
        logger.e(
          'PostService: Failed to search posts: ${response.statusCode} - ${response.body}',
        );
        throw Exception('Failed to search posts: ${response.statusCode}');
      }
    } catch (e) {
      logger.e('PostService: Error searching posts: $e');
      rethrow;
    }
  }

  Future<List<String>> getSavedPostsForUser() async {
    try {
      final headers = await _getHeaders();
      logger.i(
        'PostService: Fetching saved posts from $baseUrl/api/posts/me/getallsavedposts',
      );
      final response = await http.get(
        Uri.parse('$baseUrl/api/posts/me/getallsavedposts'),
        headers: headers,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final List<dynamic> data = jsonDecode(response.body);
        final postIds = data.map((json) => json['post_id'] as String).toList();
        logger.i(
          'PostService: Successfully fetched ${postIds.length} saved post IDs',
        );
        return postIds;
      } else {
        logger.e(
          'PostService: Failed to fetch saved posts: ${response.statusCode} - ${response.body}',
        );
        throw Exception('Failed to fetch saved posts: ${response.statusCode}');
      }
    } catch (e) {
      logger.e('PostService: Error fetching saved posts: $e');
      rethrow;
    }
  }

  Future<Post> createPost(Post post) async {
    try {
      final headers = await _getHeaders();
      logger.i('PostService: Creating post with content: ${post.content}');
      final response = await http.post(
        Uri.parse('$baseUrl/api/posts/me/newpost'),
        headers: headers,
        body: jsonEncode({
          'content': post.content,
          'media_url': post.mediaUrls.isNotEmpty ? post.mediaUrls[0] : null,
          'media_type': post.mediaType,
          'visibility': post.visibility,
          'company_id': post.companyId,
        }),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        final createdPost = Post.fromJson(data);
        logger.i(
          'PostService: Successfully created post with ID: ${createdPost.id}',
        );
        return createdPost;
      } else {
        logger.e(
          'PostService: Failed to create post: ${response.statusCode} - ${response.body}',
        );
        throw Exception('Failed to create post: ${response.statusCode}');
      }
    } catch (e) {
      logger.e('PostService: Error creating post: $e');
      rethrow;
    }
  }

  Future<String> addMediaToPost(String postId, File file) async {
    try {
      final token = await _getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/api/posts/me/$postId/media'),
      );
      request.headers['Authorization'] = 'Bearer $token';
      request.files.add(
        await http.MultipartFile.fromPath(
          'media',
          file.path,
          contentType: MediaType('image', 'jpeg'), // Adjust based on file type
        ),
      );
      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        final data = jsonDecode(responseBody);
        final mediaUrl = data['mediaUrl'] as String;
        logger.i(
          'PostService: Successfully added media to post ID: $postId, URL: $mediaUrl',
        );
        return mediaUrl;
      } else {
        logger.e(
          'PostService: Failed to add media: ${response.statusCode} - $responseBody',
        );
        throw Exception('Failed to add media: ${response.statusCode}');
      }
    } catch (e) {
      logger.e('PostService: Error adding media: $e');
      rethrow;
    }
  }

  Future<void> tagUser(
    String mentionedUserId, {
    String? postId,
    String? commentId,
  }) async {
    try {
      if (postId == null && commentId == null) {
        throw Exception('Either post_id or comment_id must be provided');
      }
      final headers = await _getHeaders();
      final body =
          postId != null ? {'post_id': postId} : {'comment_id': commentId};
      logger.i(
        'PostService: Tagging user $mentionedUserId in ${postId ?? commentId}',
      );
      final response = await http.post(
        Uri.parse('$baseUrl/api/posts/me/$mentionedUserId/taguser'),
        headers: headers,
        body: jsonEncode(body),
      );
      if (response.statusCode == 200) {
        logger.i('PostService: Successfully tagged user $mentionedUserId');
      } else {
        logger.e(
          'PostService: Failed to tag user: ${response.statusCode} - ${response.body}',
        );
        throw Exception('Failed to tag user: ${response.statusCode}');
      }
    } catch (e) {
      logger.e('PostService: Error tagging user: $e');
      rethrow;
    }
  }

  Future<Post> editPost(
    String postId,
    String content,
    String visibility,
  ) async {
    try {
      final headers = await _getHeaders();
      logger.i('PostService: Editing post ID: $postId');
      final response = await http.patch(
        Uri.parse('$baseUrl/api/posts/me/editpost'),
        headers: headers,
        body: jsonEncode({
          'post_id': postId,
          'content': content,
          'visibility': visibility,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        final updatedPost = Post.fromJson(data);
        logger.i('PostService: Successfully edited post ID: $postId');
        return updatedPost;
      } else {
        logger.e(
          'PostService: Failed to edit post: ${response.statusCode} - ${response.body}',
        );
        throw Exception('Failed to edit post: ${response.statusCode}');
      }
    } catch (e) {
      logger.e('PostService: Error editing post: $e');
      rethrow;
    }
  }

  Future<void> deletePost(String postId) async {
    try {
      final headers = await _getHeaders();
      logger.i('PostService: Deleting post ID: $postId');
      final response = await http.delete(
        Uri.parse('$baseUrl/api/posts/me/delete'),
        headers: headers,
        body: jsonEncode({'post_id': postId}),
      );

      if (response.statusCode != 200) {
        logger.e(
          'PostService: Failed to delete post: ${response.statusCode} - ${response.body}',
        );
        throw Exception('Failed to delete post: ${response.statusCode}');
      }
      logger.i('PostService: Successfully deleted post ID: $postId');
    } catch (e) {
      logger.e('PostService: Error deleting post: $e');
      rethrow;
    }
  }

  Future<void> likePost(String postId) async {
    try {
      final headers = await _getHeaders();
      logger.i('PostService: Liking post ID: $postId');
      final response = await http.post(
        Uri.parse('$baseUrl/api/posts/me/like'),
        headers: headers,
        body: jsonEncode({'post_id': postId}),
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        logger.e(
          'PostService: Failed to like post: ${response.statusCode} - ${response.body}',
        );
        throw Exception('Failed to like post: ${response.statusCode}');
      }
      logger.i('PostService: Successfully liked post ID: $postId');
    } catch (e) {
      logger.e('PostService: Error liking post: $e');
      rethrow;
    }
  }

  Future<void> unlikePost(String postId) async {
    try {
      final headers = await _getHeaders();
      logger.i('PostService: Unliking post ID: $postId');
      final response = await http.delete(
        Uri.parse('$baseUrl/api/posts/me/unlike'),
        headers: headers,
        body: jsonEncode({'post_id': postId}),
      );

      if (response.statusCode != 200) {
        logger.e(
          'PostService: Failed to unlike post: ${response.statusCode} - ${response.body}',
        );
        throw Exception('Failed to unlike post: ${response.statusCode}');
      }
      logger.i('PostService: Successfully unliked post ID: $postId');
    } catch (e) {
      logger.e('PostService: Error unliking post: $e');
      rethrow;
    }
  }

  Future<Comment> commentOnPost(String postId, String content) async {
    try {
      final headers = await _getHeaders();
      logger.i(
        'PostService: Adding comment to post ID: $postId with content: $content',
      );
      final response = await http.post(
        Uri.parse('$baseUrl/api/posts/me/comment'),
        headers: headers,
        body: jsonEncode({'post_id': postId, 'content': content}),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        logger.i('PostService: Comment response data: $data');
        final createdComment = Comment.fromJson(data);
        if (createdComment.id.isEmpty) {
          logger.e('PostService: Comment ID is empty or missing in response');
          throw Exception('Comment ID is missing in response');
        }
        logger.i(
          'PostService: Successfully added comment to post ID: $postId, Comment ID: ${createdComment.id}',
        );
        return createdComment;
      } else {
        logger.e(
          'PostService: Failed to add comment: ${response.statusCode} - ${response.body}',
        );
        throw Exception('Failed to add comment: ${response.statusCode}');
      }
    } catch (e) {
      logger.e('PostService: Error adding comment: $e');
      rethrow;
    }
  }

  Future<List<Comment>> fetchComments(String postId) async {
    try {
      final headers = await _getHeaders();
      final uri = Uri.parse('$baseUrl/api/posts/me/$postId/comments');
      logger.i('PostService: Fetching comments for post ID: $postId from $uri');

      final response = await http.get(uri, headers: headers);

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        final List<Comment> comments = [];

        for (var json in data) {
          try {
            final comment = Comment.fromJson(json);
            comments.add(comment);
          } catch (e) {
            logger.e('PostService: Error parsing comment: $e, JSON: $json');
            continue;
          }
        }

        logger.i(
          'PostService: Successfully fetched ${comments.length} comments for post ID: $postId',
        );
        return comments;
      } else if (response.statusCode == 404) {
        logger.w('PostService: No comments found for post ID: $postId');
        return [];
      } else {
        logger.e(
          'PostService: Failed to fetch comments: ${response.statusCode} - ${response.body}',
        );
        throw Exception('Failed to fetch comments: ${response.statusCode}');
      }
    } catch (e) {
      logger.e('PostService: Error fetching comments: $e');
      rethrow;
    }
  }

  int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  String _parseDateTime(dynamic value) {
    if (value is String) {
      try {
        DateTime.parse(value);
        return value;
      } catch (e) {
        return DateTime.now().toIso8601String();
      }
    }
    return DateTime.now().toIso8601String();
  }

  Future<void> sharePost(String postId) async {
    try {
      final headers = await _getHeaders();
      logger.i('PostService: Sharing post ID: $postId');
      final response = await http.post(
        Uri.parse('$baseUrl/api/posts/me/share'),
        headers: headers,
        body: jsonEncode({'post_id': postId}),
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        logger.e(
          'PostService: Failed to share post: ${response.statusCode} - ${response.body}',
        );
        throw Exception('Failed to share post: ${response.statusCode}');
      }
      logger.i('PostService: Successfully shared post ID: $postId');
    } catch (e) {
      logger.e('PostService: Error sharing post: $e');
      rethrow;
    }
  }

  Future<void> savePost(String postId) async {
    try {
      final headers = await _getHeaders();
      logger.i('PostService: Saving post ID: $postId');
      final response = await http.post(
        Uri.parse('$baseUrl/api/posts/me/save'),
        headers: headers,
        body: jsonEncode({'post_id': postId}),
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        logger.e(
          'PostService: Failed to save post: ${response.statusCode} - ${response.body}',
        );
        throw Exception('Failed to save post: ${response.statusCode}');
      }
      logger.i('PostService: Successfully saved post ID: $postId');
    } catch (e) {
      logger.e('PostService: Error saving post: $e');
      rethrow;
    }
  }

  Future<void> unsavePost(String postId) async {
    try {
      final headers = await _getHeaders();
      logger.i('PostService: Unsaving post ID: $postId');
      final response = await http.delete(
        Uri.parse('$baseUrl/api/posts/me/unsavepost'),
        headers: headers,
        body: jsonEncode({'post_id': postId}),
      );

      if (response.statusCode != 200) {
        logger.e(
          'PostService: Failed to unsave post: ${response.statusCode} - ${response.body}',
        );
        throw Exception('Failed to unsave post: ${response.statusCode}');
      }
      logger.i('PostService: Successfully unsaved post ID: $postId');
    } catch (e) {
      logger.e('PostService: Error unsaving post: $e');
      rethrow;
    }
  }

  Future<String?> fetchUserIdByUsername(String username) async {
    try {
      final headers = await _getHeaders();
      logger.i('PostService: Fetching user profile for username: $username');
      final response = await http.get(
        Uri.parse('$baseUrl/api/profiles/'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final profile = data['profile'] as Map<String, dynamic>;
        final userName = profile['userName'] as String?;
        if (userName == username) {
          logger.w(
            'PostService: User search by username not fully implemented. Using authenticated user ID as a placeholder.',
          );
          return profile['user_id'] as String? ?? '';
        }
        logger.w(
          'PostService: Username $username not found. A proper user search endpoint is needed.',
        );
        return null;
      } else {
        logger.e(
          'PostService: Failed to fetch user profile: ${response.statusCode} - ${response.body}',
        );
        return null;
      }
    } catch (e) {
      logger.e('PostService: Error fetching user ID by username: $e');
      return null;
    }
  }
}
