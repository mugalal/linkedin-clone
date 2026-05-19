import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:project/core/services/compuser.dart';
import 'package:project/core/services/connection_api.dart';
import 'package:project/features/auth/domain/auth_provider.dart';
import 'package:project/features/auth/domain/auth_provider.dart' as auth;
import 'package:project/features/connections/models/blocked_model.dart';
import 'package:project/features/messaging_comm/presentation/screens/chat_screen.dart';
import 'package:project/presentation/connections/all_conn_screen.dart';
import 'package:project/presentation/profile_page/blocked.dart';
import 'package:project/presentation/profile_page/followings.dart';
import 'package:project/presentation/profile_page/user_profile.dart';
import 'package:project/provider/connection_prov.dart' as conn;
import 'package:project/provider/profile_provider.dart';
import 'package:project/provider/user_profile_prov.dart' as prof;

class ConnectionListItem extends ConsumerWidget {
  final conn.Connection connection;
  final bool useLinkedInStyle;
  final bool compact;
  final bool showHeader;
  final String userId;
  final bool showConnections;

  const ConnectionListItem({
    super.key,
    required this.connection,
    this.useLinkedInStyle = false,
    this.compact = false,
    required this.showHeader,
    required this.userId,
    required this.showConnections,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUserId = ref.watch(currentUserIdProvider) ?? '';
    final fromUserId = connection.from;
    final toUserId = connection.to;
    final blockedUsers = ref.watch(conn.blockedUsersProvider);

    if (fromUserId.isEmpty || toUserId.isEmpty) {
      return const ListTile(
        leading: CircleAvatar(child: Icon(Icons.error)),
        title: Text('Invalid Connection'),
        subtitle: Text('Missing user IDs'),
      );
    }

    final isFromCurrentUser = fromUserId == currentUserId;
    final otherUserId = isFromCurrentUser ? toUserId : fromUserId;

    return FutureBuilder<ProfileState?>(
      future: ref.read(otherProfileProvider(otherUserId).future),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const ListTile(
            leading: CircleAvatar(child: CircularProgressIndicator()),
            title: Text('Loading...'),
          );
        }

        if (!snapshot.hasData || snapshot.data == null) {
          return const ListTile(
            leading: CircleAvatar(child: Icon(Icons.person)),
            title: Text('Unknown User'),
          );
        }

        final user = snapshot.data!;
        final displayName =
            user.firstName.isNotEmpty == true ? user.firstName : 'Unknown User';
        final displayBio =
            user.bio.isNotEmpty == true ? user.bio : 'Professional';
        final displayImage =
            user.profileImagePath?.isNotEmpty == true
                ? user.profileImagePath
                : null;
        final initial =
            displayName.isNotEmpty ? displayName[0].toUpperCase() : '?';
        final userProfile = prof.UserProfileProv(
          id: otherUserId,
          name: displayName,
          bio: displayBio,
          profileImagePath: displayImage,
          location: user.location,
          workExperience: user.workExperience,
          education: user.education,
          industry: user.industry,
          profileVisits: user.profileVisits,
        );

        if (useLinkedInStyle) {
          return Padding(
            padding: const EdgeInsets.symmetric(
              vertical: 8.0,
              horizontal: 16.0,
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundImage:
                      displayImage != null ? NetworkImage(displayImage) : null,
                  child: displayImage == null ? Text(initial) : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayName,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                      Text(
                        displayBio,
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                OutlinedButton(
                  onPressed: () => _handleRemoveConnection(context, ref),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    minimumSize: const Size(100, 36),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    side: const BorderSide(color: Color(0xFF666666)),
                  ),
                  child: const Text('Remove'),
                ),
              ],
            ),
          );
        }

        if (compact) {
          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => UserProfile(userProfile: userProfile),
                ),
              );
            },
            child: Column(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundImage:
                      displayImage != null ? NetworkImage(displayImage) : null,
                  child: displayImage == null ? Text(initial) : null,
                ),
                const SizedBox(height: 4),
                Text(
                  displayName.split(' ').first,
                  style: const TextStyle(fontSize: 12),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          );
        }

        return ListTile(
          leading: CircleAvatar(
            radius: 28,
            backgroundImage:
                displayImage != null ? NetworkImage(displayImage) : null,
            child:
                displayImage == null
                    ? Text(initial, style: const TextStyle(fontSize: 16))
                    : null,
          ),
          title: Text(
            displayName,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          subtitle: Text(
            displayBio,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: Colors.grey[600], fontSize: 12),
          ),
          trailing: PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              if (value == 'remove') {
                _handleRemoveConnection(context, ref);
              } else if (value == 'message') {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (context) => ChatScreen(
                          connectionId: otherUserId,
                          connectionName: displayName,
                          profilePictureUrl: displayImage,
                        ),
                  ),
                );
              } else if (value == 'block') {
                _handleBlockUser(context, ref, otherUserId);
              }
            },
            itemBuilder:
                (context) => [
                  const PopupMenuItem(
                    value: 'remove',
                    child: ListTile(
                      leading: Icon(Icons.person_remove),
                      title: Text('Remove Connection'),
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'message',
                    child: ListTile(
                      leading: Icon(Icons.message),
                      title: Text('Send Message'),
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'block',
                    child: ListTile(
                      leading: Icon(Icons.block),
                      title: Text('Block User'),
                    ),
                  ),
                ],
          ),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => UserProfile(userProfile: userProfile),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _handleBlockUser(
    BuildContext context,
    WidgetRef ref,
    String userId,
  ) async {
    try {
      final currentUserId = ref.read(auth.currentUserIdProvider);
      if (currentUserId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please log in to block users')),
        );
        return;
      }

      final apiService = ref.read(connectionApiServiceProvider);
      await apiService.blockUser(userId);

      // Invalidate providers to refresh data
      ref.invalidate(conn.connectionProvider);
      ref.invalidate(conn.blockedUsersProvider);

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User blocked successfully')),
      );

      // Optionally navigate back or update UI
      if (context.mounted) {
        Navigator.pop(context); // Close any popup menu
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to block user: $e')));
    }
  }

  Future<void> _handleRemoveConnection(
    BuildContext context,
    WidgetRef ref,
  ) async {
    try {
      final notifier = ref.read(conn.connectionProvider.notifier);
      final connectionId = connection.id;
      final fromUserId = connection.from;
      final toUserId = connection.to;

      if (fromUserId.isEmpty || toUserId.isEmpty || connectionId.isEmpty) {
        throw StateError('Invalid connection data');
      }

      await notifier.removeConnection(fromUserId, toUserId, connectionId);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Connection removed successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to remove connection: $e')),
      );
    }
  }
}

class NetworkScreen extends ConsumerStatefulWidget {
  final String userId;
  final bool showHeader;
  final bool compact;
  final bool showConnections;
  final bool useLinkedInStyle;

  const NetworkScreen({
    super.key,
    required this.userId,
    this.showHeader = true,
    this.compact = false,
    this.showConnections = true,
    this.useLinkedInStyle = false,
  });

  @override
  ConsumerState<NetworkScreen> createState() => _NetworkScreenState();
}

class _NetworkScreenState extends ConsumerState<NetworkScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<conn.Connection> _filteredConnections = [];
  List<conn.Connection> _filteredPendingRequests = [];
  List<conn.Connection> _filteredSentRequests = [];
  List<Map<String, dynamic>> _searchResults = [];
  List<Map<String, dynamic>> followingList = [];

  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(conn.connectionProvider.notifier).loadConnections();
      _loadFollowingList();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _loadFollowingList() async {
    try {
      final apiService = ref.read(connectionApiServiceProvider);
      final following = await apiService.getFollowing();
      setState(() {
        followingList =
            following
                .cast<
                  Map<String, dynamic>
                >(); // Cast to List<Map<String, dynamic>>
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load following list: $e')),
      );
    }
  }

  void _onSearchChanged() {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (_searchController.text.isEmpty) {
        setState(() {
          _filteredConnections = [];
          _filteredPendingRequests = [];
          _filteredSentRequests = [];
          _searchResults = [];
        });
      } else {
        _searchUsers(_searchController.text);
      }
    });
  }

  Future<void> _searchUsers(String query) async {
    try {
      final userId = widget.userId;
      if (userId.isEmpty) throw Exception('User ID is empty');

      final results = await ref
          .read(apiServiceProvider)
          .searchUsers(query, userId);
      final connectionState = ref.read(conn.connectionProvider);

      final pendingRequests =
          connectionState.pending
              .where((req) => req.to == userId && req.status == 'pending')
              .toList();
      final sentRequests =
          connectionState.pending
              .where((req) => req.from == userId && req.status == 'pending')
              .toList();
      final connections =
          connectionState.accepted
              .where((conn) => conn.from == userId || conn.to == userId)
              .toList();

      final allProfiles = <String, ProfileState>{};
      for (var conn in [...pendingRequests, ...sentRequests, ...connections]) {
        final otherUserId = conn.from == userId ? conn.to : conn.from;
        final profile = await ref.read(
          otherProfileProvider(otherUserId).future,
        );
        if (profile != null) allProfiles[otherUserId] = profile;
      }

      setState(() {
        _searchResults = results;
        _filteredPendingRequests =
            pendingRequests.where((req) {
              final profile = allProfiles[req.from];
              return _matchesQuery(profile, query);
            }).toList();
        _filteredSentRequests =
            sentRequests.where((req) {
              final profile = allProfiles[req.to];
              return _matchesQuery(profile, query);
            }).toList();
        _filteredConnections =
            connections.where((conn) {
              final profile =
                  allProfiles[conn.from == userId ? conn.to : conn.from];
              return _matchesQuery(profile, query);
            }).toList();
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Search failed: $e')));
    }
  }

  bool _matchesQuery(ProfileState? profile, String query) {
    return profile != null &&
        (profile.firstName?.toLowerCase().contains(query.toLowerCase()) ??
            false);
  }

  Widget _buildPendingRequestTile(conn.Connection request) {
    return FutureBuilder<ProfileState?>(
      future: ref.read(otherProfileProvider(request.from).future),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const ListTile(
            leading: CircleAvatar(child: CircularProgressIndicator()),
            title: Text('Loading...'),
          );
        }

        if (!snapshot.hasData || snapshot.hasError) {
          return const ListTile(
            leading: CircleAvatar(child: Icon(Icons.error)),
            title: Text('Error loading profile'),
          );
        }

        final profile = snapshot.data!;
        final displayName = profile.firstName ?? 'Unknown User';
        final displayImage = profile.profileImagePath;

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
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
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            displayName,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          if (profile.bio != null && profile.bio!.isNotEmpty)
                            Text(
                              profile.bio!,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          side: BorderSide(color: Colors.grey.shade300),
                        ),
                        onPressed: () => _handleRequestAction(request, false),
                        child: const Text('Decline'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          backgroundColor: const Color(0xFF0A66C2),
                        ),
                        onPressed: () => _handleRequestAction(request, true),
                        child: const Text('Accept'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Widget _buildPendingRequestsList({required List<Connection> requests}) {
  //   if (requests.isEmpty) {
  //     return const Padding(
  //       padding: EdgeInsets.all(16.0),
  //       child: Text('No pending requests'),
  //     );
  //   }

  //   return ListView.builder(
  //     shrinkWrap: true,
  //     physics: const NeverScrollableScrollPhysics(),
  //     itemCount: requests.length,
  //     itemBuilder: (context, index) {
  //       return _buildPendingRequestTile(requests[index]);
  //     },
  //   );
  // }
  bool _isProcessing = false;

  Future<void> _handleRequestAction(
    conn.Connection request,
    bool accept,
  ) async {
    if (_isProcessing) return;

    setState(() {
      _isProcessing = true;
    });

    try {
      final notifier = ref.read(conn.connectionProvider.notifier);

      if (accept) {
        await notifier.acceptRequest(request.id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Connection request accepted'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        await notifier.declineRequest(request.id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Connection request declined')),
        );
      }

      ref.invalidate(conn.connectionProvider);
      await notifier.loadConnections();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Failed to ${accept ? 'accept' : 'decline'} request: $e',
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isProcessing = false;
      });
    }
  }

  Widget _buildConnectionTile(
    BuildContext context,
    prof.UserProfileProv user,
    conn.Connection connection,
  ) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        leading: CircleAvatar(
          radius: 24,
          backgroundImage:
              user.profileImagePath != null
                  ? NetworkImage(user.profileImagePath!)
                  : null,
          child:
              user.profileImagePath == null
                  ? Text(
                    user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                  )
                  : null,
        ),
        title: Text(user.name),
        subtitle: Text(user.bio ?? 'No bio available'),
        trailing: IconButton(
          icon: const Icon(Icons.more_vert),
          onPressed: () => _showConnectionMenu(context, connection),
        ),
        onTap:
            () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => UserProfile(userProfile: user),
              ),
            ),
      ),
    );
  }

  Future<prof.UserProfileProv?> _fetchUserProfile(
    WidgetRef ref,
    String userId,
  ) async {
    try {
      final profile = await ref.read(otherProfileProvider(userId).future);
      return prof.UserProfileProv(
        id: userId,
        name: '${profile?.firstName ?? ''} ${profile?.lastName ?? ''}'.trim(),
        bio: profile?.bio ?? 'Professional',
        profileImagePath: profile?.profileImagePath,
        location: profile?.location,
        workExperience: profile?.workExperience,
        education: profile?.education,
        industry: profile?.industry,
      );
    } catch (e) {
      return null;
    }
  }

  void _showConnectionMenu(BuildContext context, conn.Connection connection) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.person_remove),
              title: const Text('Remove Connection'),
              onTap: () {
                Navigator.pop(context);
                _removeConnection(context, connection);
              },
            ),
            ListTile(
              leading: const Icon(Icons.message),
              title: const Text('Send Message'),
              onTap: () {
                Navigator.pop(context);
                // Implement messaging functionality
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _removeConnection(
    BuildContext context,
    conn.Connection connection,
  ) async {
    try {
      final notifier = ref.read(conn.connectionProvider.notifier);
      await notifier.removeConnection(
        connection.from,
        connection.to,
        connection.id,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Connection removed successfully')),
      );

      // Refresh the connections list
      await notifier.loadConnections();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to remove connection: $e')),
      );
    }
  }

  Widget _buildBlockedUsersSection() {
    final blockedUsers = ref.watch(conn.blockedUsersProvider);

    return blockedUsers.when(
      loading: () => const CircularProgressIndicator(),
      error: (error, stack) => Text('Error: $error'),
      data: (users) {
        if (users.isEmpty) return const SizedBox();

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 8.0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Blocked Users',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const BlockedUsersScreen(),
                        ),
                      );
                    },
                    child: const Text(
                      'Manage',
                      style: TextStyle(color: Colors.blue),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: users.length > 5 ? 5 : users.length,
                itemBuilder: (context, index) {
                  final user = users[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundImage:
                              user.profileImagePath != null
                                  ? NetworkImage(user.profileImagePath!)
                                  : null,
                          child:
                              user.profileImagePath == null
                                  ? Text(user.firstName?[0] ?? '?')
                                  : null,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          user.firstName?.split(' ').first ?? 'User',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.userId.isEmpty) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error, color: Colors.red, size: 50),
              const SizedBox(height: 16),
              const Text(
                'User ID is missing',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Please log in again to view your connections.',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('Go Back'),
              ),
            ],
          ),
        ),
      );
    }

    final connectionState = ref.watch(conn.connectionProvider);
    final pendingRequests =
        connectionState.pending
            .where((req) => req.to == widget.userId && req.status == 'pending')
            .toList();
    final sentRequests =
        connectionState.pending
            .where(
              (req) => req.from == widget.userId && req.status == 'pending',
            )
            .toList();
    final connections =
        connectionState.accepted
            .where(
              (conn) => conn.from == widget.userId || conn.to == widget.userId,
            )
            .toList();

    final hasSearchResults = _searchResults.isNotEmpty;
    final hasPendingRequests =
        _searchController.text.isEmpty
            ? pendingRequests.isNotEmpty
            : _filteredPendingRequests.isNotEmpty;
    final hasSentRequests =
        _searchController.text.isEmpty
            ? sentRequests.isNotEmpty
            : _filteredSentRequests.isNotEmpty;
    final hasConnections =
        _searchController.text.isEmpty
            ? connections.isNotEmpty && widget.showConnections
            : _filteredConnections.isNotEmpty && widget.showConnections;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Connections'),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.block),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const BlockedUsersScreen(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.people),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const FollowingListScreen(),
                ),
              );
            },
            tooltip: 'View Following List',
          ),
        ],
      ),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search connections...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  if (hasSearchResults) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16.0,
                        vertical: 8.0,
                      ),
                      child: Text(
                        'Search Results',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _searchResults.length,
                      itemBuilder: (context, index) {
                        final user = _searchResults[index];
                        final userName =
                            '${user['firstName'] ?? ''} ${user['lastName'] ?? ''}'
                                .trim();
                        final profilePicture =
                            user['profilePictureUrl']?.toString();
                        final userProfile = prof.UserProfileProv(
                          id: user['userId']?.toString() ?? '',
                          name: userName,
                          bio: user['headline'] ?? 'Professional',
                          profileImagePath: profilePicture,
                        );
                        return ListTile(
                          leading: CircleAvatar(
                            radius: 24,
                            backgroundImage:
                                profilePicture != null
                                    ? NetworkImage(profilePicture)
                                    : null,
                            child:
                                profilePicture == null
                                    ? Text(
                                      userName.isNotEmpty
                                          ? userName[0].toUpperCase()
                                          : '?',
                                    )
                                    : null,
                          ),
                          title: Text(userName),
                          subtitle: Text(user['headline'] ?? 'Professional'),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (context) =>
                                        UserProfile(userProfile: userProfile),
                              ),
                            );
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (connectionState.isLoading)
                    const Center(child: CircularProgressIndicator())
                  else if (connectionState.error != null)
                    Center(child: Text('Error: ${connectionState.error}'))
                  else if (!hasSearchResults &&
                      !hasPendingRequests &&
                      !hasSentRequests &&
                      !hasConnections)
                    _buildEmptyState()
                  else ...[
                    if (hasPendingRequests) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16.0,
                          vertical: 8.0,
                        ),
                        child: Text(
                          'Pending Connection Requests (${pendingRequests.length})',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      ...pendingRequests
                          .map((request) => _buildPendingRequestTile(request))
                          .toList(),
                      const SizedBox(height: 16),
                    ],
                    if (hasSentRequests) ...[
                      _buildRequestsSection(
                        title: 'Sent Requests',
                        requests:
                            _searchController.text.isEmpty
                                ? sentRequests
                                : _filteredSentRequests,
                        isReceived: false,
                      ),
                      const SizedBox(height: 16),
                    ],
                    if (hasConnections && widget.showConnections) ...[
                      if (widget.showHeader)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16.0,
                            vertical: 8.0,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Your Connections',
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              if (connections.length > 5)
                                TextButton(
                                  onPressed: () {},
                                  child: Text(
                                    'See all (${connections.length})',
                                    style: const TextStyle(color: Colors.blue),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: connections.length,
                        itemBuilder: (context, index) {
                          final connection = connections[index];
                          return ConnectionListItem(
                            connection: connection,
                            userId: widget.userId,
                            showHeader: widget.showHeader,
                            showConnections: widget.showConnections,
                            useLinkedInStyle: widget.useLinkedInStyle,
                            compact: widget.compact,
                          );
                        },
                      ),
                    ],
                    _buildBlockedUsersSection(),
                  ],
                ],
              ),
            ),
          ),
          // FloatingActionButton(
          //   heroTag: 'addConnection',
          //   onPressed: () {
          //     Navigator.of(context).push(
          //       MaterialPageRoute(
          //         builder: (context) => const AddConnectionScreen(),
          //         fullscreenDialog: true,
          //       ),
          //     );
          //   },
          //   child: const Icon(Icons.add),
          //   backgroundColor: const Color(0xFF0A66C2),
          // ),
        ],
      ),
    );
  }

  Widget _buildRequestsSection({
    required String title,
    required List<conn.Connection> requests,
    required bool isReceived,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Text(
            '$title (${requests.length})',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        ...requests.map((request) => _buildRequestTile(request, isReceived)),
      ],
    );
  }

  Widget _buildRequestTile(conn.Connection request, bool isReceived) {
    final otherUserId = isReceived ? request.from : request.to;
    return FutureBuilder<ProfileState?>(
      future: ref.read(otherProfileProvider(otherUserId).future),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const ListTile(
            leading: CircleAvatar(child: CircularProgressIndicator()),
            title: Text('Loading...'),
          );
        }

        if (!snapshot.hasData || snapshot.data == null) {
          return const ListTile(
            leading: CircleAvatar(child: Icon(Icons.error)),
            title: Text('Error loading profile'),
          );
        }

        final profile = snapshot.data!;
        final displayName =
            '${profile.firstName ?? ''} ${profile.lastName ?? ''}'.trim();
        final displayBio =
            profile.bio?.isNotEmpty == true ? profile.bio : 'No bio';
        final displayImage =
            profile.profileImagePath?.isNotEmpty == true
                ? profile.profileImagePath
                : null;
        final initial =
            displayName.isNotEmpty ? displayName[0].toUpperCase() : '?';

        return ListTile(
          leading: CircleAvatar(
            backgroundImage:
                displayImage != null ? NetworkImage(displayImage) : null,
            child: displayImage == null ? Text(initial) : null,
          ),
          title: Text(displayName.isNotEmpty ? displayName : 'Unknown User'),
          subtitle: Text(displayBio),
          trailing:
              isReceived
                  ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      OutlinedButton(
                        onPressed: () => _handleRequestAction(request, false),
                        child: const Text('Decline'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () => _handleRequestAction(request, true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0A66C2),
                        ),
                        child: const Text('Accept'),
                      ),
                    ],
                  )
                  : null,
        );
      },
    );
  }

  //   Future<void> _handleCancelRequest(conn.Connection request) async {
  //   try {
  //     final notifier = ref.read(conn.connectionProvider.notifier);
  //     await notifier.cancelRequest(
  //       request.from,
  //       request.to,
  //       requestId: request.id,
  //     );
  //     ref.invalidate(conn.connectionProvider);
  //     await notifier.loadConnections(); // Ensure connections are reloaded
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(content: Text('Request canceled')),
  //     );
  //   } catch (e) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text('Failed to cancel request: $e')),
  //     );
  //   }
  // }

  List<conn.Connection> get acceptedConnections {
    final currentUserId = widget.userId;
    return ref
        .watch(conn.connectionProvider)
        .accepted
        .where(
          (conn) => (conn.from == currentUserId || conn.to == currentUserId),
        )
        .toList();
  }

  bool get hasAcceptedConnections => acceptedConnections.isNotEmpty;

  Widget _buildConnectionsList({required List<conn.Connection> connections}) {
    final acceptedConnections =
        connections.where((conn) => conn.status == 'accepted').toList();

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: acceptedConnections.length,
      itemBuilder: (context, index) {
        final connection = acceptedConnections[index];
        final otherUserId =
            connection.from == widget.userId ? connection.to : connection.from;

        return FutureBuilder<ProfileState?>(
          future: ref.read(otherProfileProvider(otherUserId).future),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const ListTile(
                leading: CircleAvatar(child: CircularProgressIndicator()),
                title: Text('Loading...'),
              );
            }

            if (!snapshot.hasData) {
              return const ListTile(
                leading: CircleAvatar(child: Icon(Icons.error)),
                title: Text('Error loading profile'),
              );
            }

            final profile = snapshot.data!;
            final displayName =
                '${profile.firstName ?? ''} ${profile.lastName ?? ''}'.trim();
            final displayImage = profile.profileImagePath;

            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: ListTile(
                leading: CircleAvatar(
                  radius: 24,
                  backgroundImage:
                      displayImage != null ? NetworkImage(displayImage) : null,
                  child:
                      displayImage == null
                          ? Text(
                            displayName.isNotEmpty
                                ? displayName[0].toUpperCase()
                                : '?',
                          )
                          : null,
                ),
                title: Text(displayName),
                trailing: PopupMenuButton<String>(
                  itemBuilder:
                      (context) => [
                        const PopupMenuItem(
                          value: 'remove',
                          child: Text('Remove Connection'),
                        ),
                        const PopupMenuItem(
                          value: 'message',
                          child: Text('Send Message'),
                        ),
                      ],
                  onSelected: (value) {
                    if (value == 'remove') {
                      _removeConnection(context, connection);
                    } else if (value == 'message') {
                      // Implement messaging functionality
                    }
                  },
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) => UserProfile(
                            userProfile: prof.UserProfileProv(
                              id: otherUserId,
                              name: displayName,
                              profileImagePath: displayImage,
                            ),
                          ),
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people_outline, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          const Text(
            'No connections yet',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Start building your network by connecting with others',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
