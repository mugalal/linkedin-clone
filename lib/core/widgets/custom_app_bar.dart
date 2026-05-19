import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../constants/sizes.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CustomAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.cardBackground,
      elevation: 0,
      title: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingSmall),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const TextField(
          decoration: InputDecoration(
            hintText: 'Search',
            border: InputBorder.none,
            icon: Icon(Icons.search, color: AppColors.textSecondary),
          ),
        ),
      ),
      actions: [
        CircleAvatar(
          radius: 16,
          backgroundImage: const NetworkImage(
            'https://via.placeholder.com/150',
          ),
          backgroundColor: AppColors.divider,
        ),
        const SizedBox(width: AppSizes.paddingMedium),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
