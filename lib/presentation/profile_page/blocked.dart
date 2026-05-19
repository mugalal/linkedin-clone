import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:project/features/auth/domain/auth_provider.dart' as auth;
import 'package:project/provider/blockedprov.dart' as blocked;
import 'package:project/provider/connection_prov.dart' as conn;
import 'package:project/core/services/compuser.dart';
import 'package:project/provider/profile_provider.dart';

class BlockedUsersScreen extends ConsumerWidget {
  const BlockedUsersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUserId = ref.watch(auth.currentUserIdProvider);
    if (currentUserId == null) {
      return const Center(child: Text('Please log in to view blocked users'));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Blocked Users')),
      body:
          currentUserId == null
              ? const Center(child: Text('Please log in to view blocked users'))
              : _buildBlockedUsersList(ref, currentUserId),
    );
  }

  Widget _buildBlockedUsersList(WidgetRef ref, String currentUserId) {
    final blockedUsersAsync = ref.watch(
      blocked.blockedUsersProvider(currentUserId),
    );

    return blockedUsersAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(child: Text('Error: $error')),
      data: (blockedUsers) {
        if (blockedUsers.isEmpty) {
          return const Center(child: Text('No blocked users'));
        }

        return ListView.builder(
          itemCount: blockedUsers.length,
          itemBuilder: (context, index) {
            final user = blockedUsers[index];
            return FutureBuilder<ProfileState?>(
              future: ref.read(otherProfileProvider(user.id).future),
              builder: (context, snapshot) {
                final profile = snapshot.data;
                final displayName = profile?.firstName ?? 'Unknown User';
                final displayImage = profile?.profileImagePath;

                return ListTile(
                  leading: CircleAvatar(
                    backgroundImage:
                        displayImage != null
                            ? NetworkImage(displayImage)
                            : null,
                    child:
                        displayImage == null
                            ? Text(
                              displayName.isNotEmpty ? displayName[0] : '?',
                            )
                            : null,
                  ),
                  title: Text(displayName),
                  subtitle: Text(user.email ?? 'No email available'),
                  trailing: IconButton(
                    icon: const Icon(Icons.block, color: Colors.red),
                    onPressed:
                        () => _unblockUser(
                          context,
                          ref,
                          currentUserId,
                          user.id ?? '',
                          displayName,
                        ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Future<void> _unblockUser(
    BuildContext context,
    WidgetRef ref,
    String currentUserId,
    String blockedUserId,
    String displayName,
  ) async {
    try {
      await ref
          .read(conn.connectionProvider.notifier)
          .unblockUser(blockerId: currentUserId, blockedId: blockedUserId);

      // Refresh the blocked users list
      ref.invalidate(blocked.blockedUsersProvider);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$displayName has been unblocked')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to unblock: $e')));
      }
    }
  }
}
