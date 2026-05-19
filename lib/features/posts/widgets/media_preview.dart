import 'package:flutter/material.dart';
import 'package:logger/logger.dart';
import 'package:project/features/posts/models/post.dart';

class MediaPreview extends StatelessWidget {
  final Post post;
  final Logger logger = Logger();

  MediaPreview({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    if (post.mediaUrls.isEmpty) {
      logger.i('MediaPreview: No media URLs found for post ID: ${post.id}');
      return const SizedBox.shrink();
    }

    logger.i(
      'MediaPreview: Attempting to load media URL: ${post.mediaUrls[0]}',
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.network(
        post.mediaUrls[0],
        fit: BoxFit.cover,
        width: double.infinity,
        height: 200,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return const Center(child: CircularProgressIndicator());
        },
        errorBuilder: (context, error, stackTrace) {
          logger.e(
            'MediaPreview: Failed to load media URL: ${post.mediaUrls[0]}, Error: $error',
          );
          return Container(
            width: double.infinity,
            height: 200,
            color: Colors.grey[200],
            child: const Center(
              child: Text(
                'Failed to load image',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          );
        },
      ),
    );
  }
}
