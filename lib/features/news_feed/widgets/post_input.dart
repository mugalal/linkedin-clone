import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/sizes.dart';
import '../../../core/constants/strings.dart';
import '../../posts/screens/create_post_screen.dart';

class PostInput extends StatelessWidget {
  const PostInput({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.cardBackground,
      padding: const EdgeInsets.all(AppSizes.paddingMedium),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: AppSizes.avatarSize / 2,
                backgroundImage: const NetworkImage(
                  'https://via.placeholder.com/150',
                ),
              ),
              const SizedBox(width: AppSizes.paddingSmall),
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => CreatePostScreen()),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.paddingMedium,
                      vertical: AppSizes.paddingSmall,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.divider),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      AppStrings.createPostHint,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: AppSizes.fontMedium,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.paddingSmall),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildMediaButton(
                icon: Icons.image,
                label: 'Photo',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => CreatePostScreen()),
                  );
                },
              ),
              _buildMediaButton(
                icon: Icons.videocam,
                label: 'Video',
                onTap: () {},
              ),
              _buildMediaButton(
                icon: Icons.description,
                label: 'Document',
                onTap: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMediaButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: AppColors.primaryBlue, size: AppSizes.iconSize),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: AppSizes.fontSmall,
            ),
          ),
        ],
      ),
    );
  }
}
