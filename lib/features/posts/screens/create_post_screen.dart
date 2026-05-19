import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:logger/logger.dart';
import 'package:project/features/auth/domain/auth_provider.dart';
import 'package:project/features/posts/models/post.dart';
import 'package:project/features/posts/providers/post_provider.dart';
import 'package:project/routes/app_routes.dart';

class CreatePostScreen extends ConsumerStatefulWidget {
  const CreatePostScreen({
    super.key,
    ScaffoldMessengerState? scaffoldMessengerState,
  });

  @override
  ConsumerState<CreatePostScreen> createState() => CreatePostScreenState();
}

class CreatePostScreenState extends ConsumerState<CreatePostScreen> {
  final TextEditingController _contentController = TextEditingController();
  final TextEditingController _companyIdController = TextEditingController();
  final Logger logger = Logger();
  String _visibility = 'public';
  String? _mediaUrl;
  String? _mediaType;
  String? _companyId;
  File? _selectedFile;
  List<String> _taggedUserIds = [];

  void _updatePostType(String? mediaType) {
    _mediaType = mediaType;
    setState(() {});
  }

  Future<void> _pickImage() async {
    try {
      final pickedFile = await ImagePicker().pickImage(
        source: ImageSource.gallery,
      );
      if (pickedFile != null) {
        setState(() {
          _selectedFile = File(pickedFile.path);
          _mediaUrl = null;
          _updatePostType('image/jpeg');
        });
        logger.i('CreatePostScreen: Image selected: ${pickedFile.path}');
      }
    } catch (e) {
      logger.e('CreatePostScreen: Error picking image: $e');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error picking image: $e')));
      }
    }
  }

  Future<void> _pickDocument() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx'],
      );
      if (result != null && result.files.single.path != null) {
        setState(() {
          _selectedFile = File(result.files.single.path!);
          _mediaUrl = null;
          _updatePostType('application/pdf');
        });
        logger.i(
          'CreatePostScreen: Document selected: ${result.files.single.path}',
        );
      }
    } catch (e) {
      logger.e('CreatePostScreen: Error picking document: $e');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error picking document: $e')));
      }
    }
  }

  Future<String> _uploadFile(String postId, File file) async {
    try {
      final mediaUrl = await ref
          .read(postServiceProvider)
          .addMediaToPost(postId, file);
      return mediaUrl;
    } catch (e) {
      logger.e('CreatePostScreen: Error uploading file: $e');
      throw Exception('Failed to upload file: $e');
    }
  }

  Future<String?> _fetchUserIdByUsername(String username) async {
    return await ref.read(postServiceProvider).fetchUserIdByUsername(username);
  }

  Future<void> _createPost() async {
    final userId = ref.read(userIdProvider);
    if (userId == null) {
      logger.w('CreatePostScreen: No user found, redirecting to login');
      Navigator.of(context).pushReplacementNamed(AppRoutes.login);
      return;
    }

    final content = _contentController.text.trim();
    if (content.isEmpty && _selectedFile == null && _mediaUrl == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter content or add a file')),
      );
      return;
    }

    try {
      // Create the post
      final post = Post(
        id: '',
        userId: userId,
        companyId: _companyId?.trim().isEmpty ?? true ? null : _companyId,
        content: content,
        mediaUrls: [], // Initially empty, will update after upload
        mediaType: _mediaType,
        linkUrl: null,
        likes: 0,
        comments: 0,
        shares: 0,
        timestamp: DateTime.now(),
        editedAt: DateTime.now(),
        visibility: _visibility,
        type: _mediaType == 'image/jpeg' ? PostType.image : PostType.text,
        liked: false,
        saved: false,
      );

      final createdPost = await ref
          .read(postProvider.notifier)
          .createPost(post);
      if (createdPost.id.isEmpty) {
        logger.e('CreatePostScreen: Post ID is empty, cannot tag users');
        throw Exception('Post ID is empty');
      }

      // Upload media if selected
      if (_selectedFile != null) {
        _mediaUrl = await _uploadFile(createdPost.id, _selectedFile!);
        // Optionally update the post with the media URL via editPost
        await ref
            .read(postProvider.notifier)
            .editPost(createdPost.id, content, _visibility);
      }

      // Tag users
      final tagFutures = <Future<void>>[];
      for (var i = 0; i < _taggedUserIds.length; i++) {
        tagFutures.add(
          ref
              .read(postServiceProvider)
              .tagUser(_taggedUserIds[i], postId: createdPost.id),
        );
      }
      await Future.wait(tagFutures);

      if (mounted) {
        logger.i('CreatePostScreen: Post created successfully');
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        logger.e('CreatePostScreen: Error creating post: $e');
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to create post: $e')));
        if (e.toString().contains('401') ||
            e.toString().contains('Invalid token')) {
          ref.read(authProvider.notifier).logout();
          Navigator.of(context).pushReplacementNamed(AppRoutes.login);
        }
      }
    }
  }

  @override
  void dispose() {
    _contentController.dispose();
    _companyIdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userProvider);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Row(
          children: [
            if (user != null)
              CircleAvatar(
                backgroundColor: Colors.grey[300],
                radius: 16,
                child: Text(
                  user.email.isNotEmpty ? user.email[0].toUpperCase() : '?',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            const SizedBox(width: 8),
            const Text(
              'Create Post',
              style: TextStyle(color: Colors.black, fontSize: 16),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 8.0,
            ),
            child: ElevatedButton(
              onPressed: _createPost,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue[700],
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
              ),
              child: const Text(
                'Post',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _contentController,
                maxLines: null,
                decoration: const InputDecoration(
                  hintText: 'What do you want to share?',
                  border: InputBorder.none,
                ),
                style: const TextStyle(fontSize: 16),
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
              const SizedBox(height: 16),
              if (_selectedFile != null) ...[
                Stack(
                  children: [
                    _mediaType == 'image/jpeg'
                        ? Image.file(
                          _selectedFile!,
                          height: 200,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        )
                        : Container(
                          padding: const EdgeInsets.all(8.0),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey[300]!),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.description, color: Colors.grey),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _selectedFile!.path.split('/').last,
                                  style: const TextStyle(color: Colors.grey),
                                ),
                              ),
                            ],
                          ),
                        ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: IconButton(
                        icon: const Icon(Icons.close, color: Colors.red),
                        onPressed: () {
                          setState(() {
                            _selectedFile = null;
                            _mediaType = null;
                            _mediaUrl = null;
                          });
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
              if (_mediaUrl != null && _selectedFile == null) ...[
                Stack(
                  children: [
                    _mediaType == 'image/jpeg'
                        ? Image.network(
                          _mediaUrl!,
                          height: 200,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder:
                              (context, error, stackTrace) =>
                                  const Icon(Icons.error),
                        )
                        : Container(
                          padding: const EdgeInsets.all(8.0),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey[300]!),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.description, color: Colors.grey),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _mediaUrl!.split('/').last,
                                  style: const TextStyle(color: Colors.grey),
                                ),
                              ),
                            ],
                          ),
                        ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: IconButton(
                        icon: const Icon(Icons.close, color: Colors.red),
                        onPressed: () {
                          setState(() {
                            _mediaUrl = null;
                            _mediaType = null;
                          });
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
              const Divider(),
              Row(
                children: [
                  _buildActionButton(
                    icon: Icons.image,
                    label: 'Add a photo',
                    onTap: _pickImage,
                  ),
                  const SizedBox(width: 16),
                  _buildActionButton(
                    icon: Icons.description,
                    label: 'Add a document',
                    onTap: _pickDocument,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _companyIdController,
                onChanged: (value) {
                  _companyId = value;
                },
                decoration: const InputDecoration(
                  labelText: 'Company ID (Optional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                onChanged: (value) {
                  setState(() {
                    _mediaUrl = value;
                    _selectedFile = null;
                    _updatePostType('image/jpeg');
                  });
                },
                decoration: const InputDecoration(
                  labelText: 'Media URL (Optional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Icon(Icons.visibility, color: Colors.grey, size: 20),
                  const SizedBox(width: 8),
                  DropdownButton<String>(
                    value: _visibility,
                    onChanged: (String? newValue) {
                      setState(() {
                        _visibility = newValue!;
                      });
                    },
                    items:
                        <String>[
                          'public',
                          'private',
                        ].map<DropdownMenuItem<String>>((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(
                              value[0].toUpperCase() + value.substring(1),
                            ),
                          );
                        }).toList(),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: Colors.blue[700], size: 20),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(color: Colors.blue[700], fontSize: 14)),
        ],
      ),
    );
  }
}
