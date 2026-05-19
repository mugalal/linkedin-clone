// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:project/features/connections/models/conn_model.dart';
// import 'package:project/provider/connection_prov.dart' as conn;
// import 'package:project/features/auth/domain/auth_provider.dart'; // Added for currentUserIdProvider
// import 'package:project/provider/profile_provider.dart';
// import'package:project/features/connections/models/conn_model.dart' as conn_model;

// // Define ConnectionAction locally if not imported from another file
// enum ConnectionAction {
//   remove,
//   unfollow,
//   connectOrFollow,
// }

// class AddConnectionScreen extends ConsumerStatefulWidget {
//   const AddConnectionScreen({super.key});

//   @override
//   AddConnectionScreenState createState() => AddConnectionScreenState(); // Renamed to public
// }

// class AddConnectionScreenState extends ConsumerState<AddConnectionScreen>
//     with SingleTickerProviderStateMixin {
//   late TabController _tabController;
//   bool _isLoading = false;

//   @override
//   void initState() {
//     super.initState();
//     _tabController = TabController(length: 3, vsync: this);
//     WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
//   }

//   @override
//   void dispose() {
//     _tabController.dispose();
//     super.dispose();
//   }

//   Future<void> _loadData() async {
//     if (_isLoading) return;

//     setState(() => _isLoading = true);

//     try {
//       await Future.wait([
//         ref.read(conn.connectionProvider.notifier).loadFollowing(),
//       ]);
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Failed to load data: $e')),
//       );
//     } finally {
//       if (mounted) setState(() => _isLoading = false);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final connectionState = ref.watch(conn.connectionProvider);

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('My Network'),
//         bottom: TabBar(
//           controller: _tabController,
//           tabs: const [
//             Tab(text: 'Following'),
//             Tab(text: 'Followers'),
//             Tab(text: 'Connections'),
//           ],
//         ),
//       ),
//       body: TabBarView(
//         controller: _tabController,
//         children: [
//           _buildFollowingTab(connectionState.followings),
//           _buildConnectionsTab(connectionState.accepted as List<conn_model.Connection>), // Cast to ensure type match
//         ],
//       ),
//     );
//   }

//   Widget _buildFollowingTab(List<Following> followings) {
//     if (_isLoading) return const Center(child: CircularProgressIndicator());
//     if (followings.isEmpty) return const Center(child: Text('Not following anyone yet'));

//     return RefreshIndicator(
//       onRefresh: _loadData,
//       child: ListView.builder(
//         itemCount: followings.length,
//         itemBuilder: (context, index) {
//           final user = followings[index];
//           return _UserListItem(
//             userId: user.userId,
//             action: ConnectionAction.unfollow,
//             onAction: () => _unfollowUser(user),
//           );
//         },
//       ),
//     );
//   }

//   Widget _buildConnectionsTab(List<conn_model.Connection> connections) {
//     if (_isLoading) return const Center(child: CircularProgressIndicator());
//     if (connections.isEmpty) return const Center(child: Text('No connections yet'));

//     return RefreshIndicator(
//       onRefresh: _loadData,
//       child: ListView.builder(
//         itemCount: connections.length,
//         itemBuilder: (context, index) {
//           final connection = connections[index];
//           final currentUserId = ref.read(currentUserIdProvider) ?? ''; // Use directly from auth_provider
//           final otherUserId = connection.from == currentUserId
//               ? connection.to
//               : connection.from;
//           return _UserListItem(
//             userId: otherUserId,
//             action: ConnectionAction.remove,
//             connectionId: connection.id,
//             onAction: () => _removeConnection(connection.id, currentUserId, otherUserId),
//           );
//         },
//       ),
//     );
//   }

//   Future<void> _unfollowUser(Following user) async {
//     try {
//       await ref.read(conn.connectionProvider.notifier)
//           .unfollowUser(user.userId);
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('User unfollowed successfully')),
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Failed to unfollow: $e')),
//       );
//     }
//   }

//   Future<void> _removeConnection(String? connectionId, String fromUserId, String toUserId) async {
//     if (connectionId == null) return;
//     try {
//       await ref.read(conn.connectionProvider.notifier)
//           .removeConnection(connectionId, fromUserId, toUserId);
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Connection removed successfully')),
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Failed to remove connection: $e')),
//       );
//     }
//   }
// }

// class _UserListItem extends ConsumerWidget {
//   final String userId;
//   final String? connectionId;
//   final ConnectionAction action;
//   final VoidCallback? onAction;

//   const _UserListItem({
//     required this.userId,
//     required this.action,
//     this.connectionId,
//     this.onAction,
//   });

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final profileFuture = ref.watch(otherProfileProvider(userId).future);

//     return FutureBuilder<ProfileState?>(
//       future: profileFuture,
//       builder: (context, snapshot) {
//         if (snapshot.connectionState == ConnectionState.waiting) {
//           return const ListTile(
//             leading: CircleAvatar(child: CircularProgressIndicator()),
//             title: Text('Loading...'),
//           );
//         }

//         if (snapshot.hasError || !snapshot.hasData) {
//           return ListTile(
//             leading: const CircleAvatar(child: Icon(Icons.error)),
//             title: const Text('Error loading profile'),
//             subtitle: Text(snapshot.error?.toString() ?? 'Unknown error'),
//           );
//         }

//         final profile = snapshot.data!;
//         final name = '${profile.firstName} ${profile.lastName}';
//         final headline = profile.bio.isNotEmpty ? profile.bio : null;

//         return ListTile(
//           leading: CircleAvatar(
//             backgroundImage: profile.profileImageUrl != null
//                 ? NetworkImage(profile.profileImageUrl!)
//                 : null,
//             child: profile.profileImageUrl == null
//                 ? const Icon(Icons.person)
//                 : null,
//           ),
//           title: Text(name),
//           subtitle: headline != null ? Text(headline) : null,
//           trailing: _buildActionButtons(context),
//         );
//       },
//     );
//   }

//   Widget _buildActionButtons(BuildContext context) {
//     switch (action) {
//       case ConnectionAction.remove:
//         return IconButton(
//           icon: const Icon(Icons.person_remove, color: Colors.red),
//           onPressed: onAction,
//           tooltip: 'Remove connection',
//         );
//       case ConnectionAction.unfollow:
//         return IconButton(
//           icon: const Icon(Icons.person_remove_outlined),
//           onPressed: onAction,
//           tooltip: 'Unfollow',
//         );
//       case ConnectionAction.connectOrFollow:
//         return const SizedBox(); // Placeholder for connect/follow action
//     }
//   }
// }
