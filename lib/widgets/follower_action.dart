import 'package:flutter/material.dart';
import 'package:project/model/follower.dart';

class FollowerActionWidget extends StatelessWidget {
  final Follower follower;
  final VoidCallback onDelete;
  final VoidCallback onBlock;

  const FollowerActionWidget({
    required this.follower,
    required this.onDelete,
    required this.onBlock,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      onSelected: (value) {
        if (value == 'delete') onDelete();
        if (value == 'block') onBlock();
      },
      itemBuilder:
          (context) => [
            const PopupMenuItem(
              value: 'delete',
              child: Text('Remove Follower'),
            ),
            const PopupMenuItem(value: 'block', child: Text('Block Follower')),
          ],
      child: CircleAvatar(
        backgroundImage:
            follower.avatarUrl.isNotEmpty
                ? NetworkImage(follower.avatarUrl)
                : null,
        child: follower.avatarUrl.isEmpty ? Text(follower.name[0]) : null,
      ),
    );
  }
}
