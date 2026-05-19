import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/scheduler.dart';
import 'package:project/presentation/profile_page/user_profile.dart';
import 'package:project/provider/connection_prov.dart' as conn;
import 'package:project/provider/user_profile_prov.dart' as prof;

class FollowingListScreen extends ConsumerStatefulWidget {
  const FollowingListScreen({super.key});

  @override
  ConsumerState<FollowingListScreen> createState() =>
      _FollowingListScreenState();
}

class _FollowingListScreenState extends ConsumerState<FollowingListScreen> {
  bool _isLoading = false;
  conn.Follow? _lastUnfollowedUser;

  @override
  void initState() {
    super.initState();
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _loadFollowingList();
    });
  }

  Future<void> _loadFollowingList() async {
    setState(() => _isLoading = true);
    try {
      print('Starting to load following list...');
      await ref.read(conn.connectionProvider.notifier).loadFollowing();

      print('Successfully loaded following list');
    } catch (e) {
      print('Error in _loadFollowingList: $e');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load following list: $e'),
            action: SnackBarAction(
              label: 'Retry',
              onPressed: _loadFollowingList,
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _unfollowUser(String followedId) async {
    try {
      setState(() => _isLoading = true);
      final followingList = ref.read(conn.connectionProvider).followings;
      print('Following list before unfollow: $followingList');
      _lastUnfollowedUser = followingList.firstWhere(
        (f) => f.followedId == followedId,
        orElse: () => throw Exception('User not found in following list'),
      );

      print('Unfollowing user with ID: $followedId');
      // The unfollowUser method in your provider will handle removing the user from the state
      await ref.read(conn.connectionProvider.notifier).unfollowUser(followedId);
      print('Successfully unfollowed user');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Unfollowed successfully'),
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () async {
                if (_lastUnfollowedUser != null) {
                  print(
                    'Undoing unfollow for user: ${_lastUnfollowedUser!.followedId}',
                  );
                  try {
                    await ref
                        .read(conn.connectionProvider.notifier)
                        .followUser(_lastUnfollowedUser!.followedId);
                    print('Undo successful');
                  } catch (e) {
                    print('Error during undo: $e');
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Failed to undo: $e')),
                      );
                    }
                  }
                }
              },
            ),
          ),
        );
      }
    } catch (e) {
      print('Error in _unfollowUser: $e');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to unfollow: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Using watch to listen for changes in the connectionProvider state
    final connectionState = ref.watch(conn.connectionProvider);
    final followingList = connectionState.followings;

    print(
      'Building FollowingListScreen - isLoading: $_isLoading, connectionState.isLoading: ${connectionState.isLoading}',
    );
    print('Connection state error: ${connectionState.error}');
    print('Following list: $followingList');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Following'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isLoading ? null : _loadFollowingList,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadFollowingList,
        child:
            _isLoading || connectionState.isLoading
                ? const Center(child: CircularProgressIndicator())
                : connectionState.error != null
                ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Unable to load following list: ${connectionState.error}',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: _loadFollowingList,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
                : followingList.isEmpty
                ? const Center(child: Text('You are not following anyone yet'))
                : ListView.builder(
                  itemCount: followingList.length,
                  itemBuilder: (context, index) {
                    final following = followingList[index];
                    final displayName =
                        '${following.firstName ?? ''} ${following.lastName ?? ''}'
                            .trim();
                    return Card(
                      elevation: 2,
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          radius: 24,
                          backgroundImage:
                              following.profilePictureUrl != null
                                  ? NetworkImage(following.profilePictureUrl!)
                                  : null,
                          child:
                              following.profilePictureUrl == null
                                  ? CircleAvatar(
                                    radius: 24,
                                    backgroundColor: Colors.grey[300],
                                    child: Text(
                                      displayName.isNotEmpty
                                          ? displayName[0].toUpperCase()
                                          : '?',
                                      style: const TextStyle(
                                        fontSize: 20,
                                        color: Colors.black54,
                                      ),
                                    ),
                                  )
                                  : null,
                        ),
                        title: Text(
                          displayName.isEmpty ? 'Unknown User' : displayName,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle:
                            following.headline != null
                                ? Text(
                                  following.headline!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(color: Colors.grey[600]),
                                )
                                : null,
                        trailing: IconButton(
                          icon: const Icon(
                            Icons.person_remove,
                            color: Colors.red,
                          ),
                          onPressed:
                              _isLoading
                                  ? null
                                  : () => _showUnfollowDialog(
                                    context,
                                    following.followedId,
                                    displayName,
                                  ),
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (context) => UserProfile(
                                    userProfile: prof.UserProfileProv(
                                      id: following.followedId,
                                      name:
                                          displayName.isEmpty
                                              ? 'Unknown User'
                                              : displayName,
                                      bio: following.headline,
                                      profileImagePath:
                                          following.profilePictureUrl,
                                    ),
                                  ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
      ),
    );
  }

  void _showUnfollowDialog(
    BuildContext context,
    String followedId,
    String userName,
  ) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Unfollow User'),
            content: Text(
              'Are you sure you want to unfollow ${userName.isEmpty ? 'this user' : userName}?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  _unfollowUser(followedId);
                },
                child: const Text(
                  'Unfollow',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
    );
  }
}
