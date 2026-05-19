import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:project/core/services/profuser.dart';
import 'package:project/features/connections/conn_repo.dart';
import 'package:project/features/auth/domain/auth_provider.dart' as auth;
import 'package:project/provider/connection_prov.dart';
import 'package:project/provider/profile_provider.dart';
import 'dart:developer' as dev;

final blockedUsersProvider = FutureProvider.family<List<auth.User>, String>((
  ref,
  currentUserId,
) async {
  try {
    final connectionState = ref.watch(connectionProvider);

    // Get all blocked entries where current user is the blocker
    final blockedEntries =
        connectionState.blocked
            .where((entry) => entry['user_id'] == currentUserId)
            .toList();

    // Extract blocked user IDs
    final blockedUserIds =
        blockedEntries
            .map((entry) => entry['blocked_user_id'] as String)
            .toList();

    // Fetch user profiles in parallel
    final users = await Future.wait(
      blockedUserIds.map((userId) async {
        final profile = await ref.read(otherProfileProvider(userId).future);
        return auth.User(
          id: userId,
          email: profile?.email ?? '',
          userName:
              '${profile?.firstName ?? ''} ${profile?.lastName ?? ''}'.trim(),
        );
      }),
    );

    return users;
  } catch (e) {
    dev.log('Error in blockedUsersProvider: $e', name: 'blockedUsersProvider');
    return [];
  }
});
