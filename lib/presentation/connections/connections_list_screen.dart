// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:project/provider/connection_prov.dart' as conn;
// import 'package:project/features/auth/domain/auth_provider.dart';
// import 'package:project/presentation/profile_page/user_profile.dart';
// import 'package:project/provider/profile_provider.dart';
// import 'package:project/provider/user_profile_prov.dart';

// class ConnectionListItem extends ConsumerWidget {
//   final conn.Connection connection;
//   final bool useLinkedInStyle;
//   final bool compact;
//   final bool showHeader;
//   final String userId;
//   final bool showConnections;

//   const ConnectionListItem({
//     super.key,
//     required this.connection,
//     this.useLinkedInStyle = false,
//     this.compact = false,
//     required this.showHeader,
//     required this.userId,
//     required this.showConnections,
//   });

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final currentUserId = ref.watch(currentUserIdProvider) ?? '';
//     final fromUserId = connection.from;
//     final toUserId = connection.to;

//     if (fromUserId.isEmpty || toUserId.isEmpty) {
//       return const ListTile(
//         leading: CircleAvatar(child: Icon(Icons.error)),
//         title: Text('Invalid Connection'),
//         subtitle: Text('Missing user IDs'),
//       );
//     }

//     final isFromCurrentUser = fromUserId == currentUserId;
//     final otherUserId = isFromCurrentUser ? toUserId : fromUserId;

//     return FutureBuilder<ProfileState?>(
//       future: ref.read(otherProfileProvider(otherUserId).future),
//       builder: (context, snapshot) {
//         if (snapshot.connectionState == ConnectionState.waiting) {
//           return const ListTile(
//             leading: CircleAvatar(child: CircularProgressIndicator()),
//             title: Text('Loading...'),
//           );
//         }

//         if (!snapshot.hasData || snapshot.data == null) {
//           return const ListTile(
//             leading: CircleAvatar(child: Icon(Icons.person)),
//             title: Text('Unknown User'),
//           );
//         }

//         final user = snapshot.data!;
//         final displayName = user.firstName?.isNotEmpty == true ? user.firstName! : 'Unknown User';
//         final displayBio = user.bio.isNotEmpty == true ? user.bio : 'Professional';
//         final displayImage = user.profileImagePath?.isNotEmpty == true ? user.profileImagePath : null;
//         final initial = displayName.isNotEmpty ? displayName[0].toUpperCase() : '?';

//         // Create UserProfileProv object
//         final userProfile = UserProfileProv(
//           id: otherUserId,
//           name: displayName,
//           bio: displayBio,
//           profileImagePath: displayImage,
//           location: user.location,
//           workExperience: user.workExperience,
//           education: user.education,
//           industry: user.industry,
//           profileVisits: user.profileVisits,
//         );

//         if (useLinkedInStyle) {
//           return Padding(
//             padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
//             child: Row(
//               children: [
//                 CircleAvatar(
//                   radius: 24,
//                   backgroundImage: displayImage != null ? NetworkImage(displayImage) : null,
//                   child: displayImage == null ? Text(initial) : null,
//                 ),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         displayName,
//                         style: const TextStyle(
//                           fontWeight: FontWeight.w500,
//                         ),
//                       ),
//                       Text(
//                         displayBio,
//                         style: TextStyle(
//                           fontSize: 12,
//                           color: Colors.grey[600],
//                         ),
//                         maxLines: 1,
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                     ],
//                   ),
//                 ),
//                 OutlinedButton(
//                   onPressed: () => _handleRemoveConnection(context, ref),
//                   style: OutlinedButton.styleFrom(
//                     padding: const EdgeInsets.symmetric(horizontal: 12),
//                     minimumSize: const Size(100, 36),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(18),
//                     ),
//                     side: const BorderSide(color: Color(0xFF666666)),
//                   ),
//                   child: const Text('Remove'),
//                 ),
//               ],
//             ),
//           );
//         }

//         if (compact) {
//           return GestureDetector(
//             onTap: () {
//               Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                   builder: (context) => UserProfile(userProfile: userProfile),
//                 ),
//               );
//             },
//             child: Column(
//               children: [
//                 CircleAvatar(
//                   radius: 30,
//                   backgroundImage: displayImage != null ? NetworkImage(displayImage) : null,
//                   child: displayImage == null ? Text(initial) : null,
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   displayName.split(' ').first,
//                   style: const TextStyle(fontSize: 12),
//                   overflow: TextOverflow.ellipsis,
//                 ),
//               ],
//             ),
//           );
//         }

//         return ListTile(
//           leading: CircleAvatar(
//             backgroundImage: displayImage != null ? NetworkImage(displayImage) : null,
//             child: displayImage == null ? Text(initial) : null,
//           ),
//           title: Text(displayName),
//           trailing: IconButton(
//             icon: const Icon(Icons.delete),
//             onPressed: () => _handleRemoveConnection(context, ref),
//           ),
//           onTap: () {
//             Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (context) => UserProfile(userProfile: userProfile),
//               ),
//             );
//           },
//         );
//       },
//     );
//   }

//   Future<void> _handleRemoveConnection(BuildContext context, WidgetRef ref) async {
//     try {
//       final notifier = ref.read(conn.connectionProvider.notifier);
//       final fromUserId = connection.from;
//       final toUserId = connection.to;
//       final connectionId = connection.id;

//       if (fromUserId.isEmpty || toUserId.isEmpty || connectionId.isEmpty) {
//         throw StateError('Invalid connection data: missing from, to, or id');
//       }

//       await notifier.removeConnection(fromUserId, toUserId, connectionId);

//       ref.invalidate(conn.connectionProvider);

//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Connection removed')),
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Failed to remove connection: $e')),
//       );
//     }
//   }
// }

// class NetworkScreen extends ConsumerWidget {
//   final String userId;
//   final bool showHeader;
//   final bool compact;
//   final bool showConnections;
//   final bool useLinkedInStyle;

//   const NetworkScreen({
//     super.key,
//     required this.userId,
//     this.showHeader = true,
//     this.compact = false,
//     this.showConnections = true,
//     this.useLinkedInStyle = false,
//   });

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     if (userId.isEmpty) {
//       return Scaffold(
//         body: Center(
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               const Icon(
//                 Icons.error,
//                 color: Colors.red,
//                 size: 50,
//               ),
//               const SizedBox(height: 16),
//               const Text(
//                 'User ID is missing',
//                 style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//               ),
//               const SizedBox(height: 8),
//               const Text(
//                 'Please log in again to view your connections.',
//                 style: TextStyle(color: Colors.grey),
//               ),
//               const SizedBox(height: 16),
//               ElevatedButton(
//                 onPressed: () {
//                   Navigator.pop(context);
//                 },
//                 child: const Text('Go Back'),
//               ),
//             ],
//           ),
//         ),
//       );
//     }

//     final connectionNotifier = ref.read(conn.connectionProvider.notifier);
//     final connectionState = ref.watch(conn.connectionProvider);

//     if (connectionState.pending.isEmpty && connectionState.accepted.isEmpty) {
//       connectionNotifier.loadConnections();
//     }

//     final allUsersAsync = ref.watch(otherProfileProvider(userId));

//     return allUsersAsync.when(
//       loading: () => const Center(child: CircularProgressIndicator(strokeWidth: 2)),
//       error: (e, _) => Center(child: Text("Error: $e")),
//       data: (currentUser) {
//         final pendingRequests = connectionState.pending
//             .where((req) => req.to == userId && req.status == 'pending')
//             .toList();

//         final acceptedConnections = connectionState.accepted
//             .where((conn) => conn.from == userId || conn.to == userId)
//             .toList();

//         final bool hasRequests = pendingRequests.isNotEmpty;
//         final bool hasConnections = acceptedConnections.isNotEmpty && showConnections;

//         if (!hasRequests && !hasConnections) {
//           return useLinkedInStyle
//               ? _buildLinkedInEmptyState(context)
//               : compact
//                   ? const SizedBox.shrink()
//                   : Center(
//                       child: Padding(
//                         padding: const EdgeInsets.all(20.0),
//                         child: Text(
//                           showConnections
//                               ? "No connections or requests"
//                               : "No connection requests",
//                           style: TextStyle(color: Colors.grey[600]),
//                         ),
//                       ),
//                     );
//         }

//         return Scaffold(
//           appBar: AppBar(
//             title: const Text('Your Connections'),
//             backgroundColor: Colors.white,
//             elevation: 0,
//           ),
//           body: SingleChildScrollView(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 if (hasRequests) ...[
//                   _buildInvitationsSection(context, ref, userId, pendingRequests),
//                   const SizedBox(height: 16),
//                 ],
//                 if (hasConnections) ...[
//                   if (showHeader)
//                     Padding(
//                       padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
//                       child: Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Text(
//                             'Your Connections',
//                             style: Theme.of(context).textTheme.titleMedium?.copyWith(
//                                   fontWeight: FontWeight.bold,
//                                 ),
//                           ),
//                           if (acceptedConnections.length > 5)
//                             TextButton(
//                               onPressed: () {},
//                               child: Text(
//                                 'See all (${acceptedConnections.length})',
//                                 style: const TextStyle(color: Colors.blue),
//                               ),
//                             ),
//                         ],
//                       ),
//                     ),
//                   useLinkedInStyle
//                       ? _buildConnectionsList(
//                           connections: acceptedConnections,
//                           context: context,
//                           ref: ref,
//                           useLinkedInStyle: true,
//                         )
//                       : compact
//                           ? _buildConnectionsList(
//                               connections: acceptedConnections,
//                               context: context,
//                               ref: ref,
//                               compact: true,
//                             )
//                           : _buildConnectionsList(
//                               connections: acceptedConnections,
//                               context: context,
//                               ref: ref,
//                             ),
//                 ],
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }

//   Widget _buildLinkedInEmptyState(BuildContext context) {
//     return Center(
//       child: Padding(
//         padding: const EdgeInsets.all(20.0),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             const Icon(
//               Icons.people_outline,
//               size: 60,
//               color: Colors.grey,
//             ),
//             const SizedBox(height: 16),
//             Text(
//               'Build Your Network',
//               style: Theme.of(context).textTheme.titleLarge?.copyWith(
//                     fontWeight: FontWeight.bold,
//                   ),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               'Connect with professionals to grow your network.',
//               style: TextStyle(color: Colors.grey[600]),
//               textAlign: TextAlign.center,
//             ),
//             const SizedBox(height: 16),
//             ElevatedButton(
//               onPressed: () {
//                 // Navigate to search or suggested connections screen
//               },
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: const Color(0xFF0A66C2),
//                 foregroundColor: Colors.white,
//               ),
//               child: const Text('Find People'),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildInvitationsSection(
//     BuildContext context,
//     WidgetRef ref,
//     String userId,
//     List<conn.Connection> pendingRequests,
//   ) {
//     return Card(
//       margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
//       elevation: 2,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text(
//                   'Invitations (${pendingRequests.length})',
//                   style: const TextStyle(
//                     fontSize: 18,
//                     fontWeight: FontWeight.w700,
//                     color: Color(0xFF0A66C2),
//                   ),
//                 ),
//                 TextButton(
//                   onPressed: () {},
//                   child: const Text('Show all', style: TextStyle(color: Color(0xFF0A66C2))),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 8),
//             Column(
//               children: pendingRequests.map((request) {
//                 return _buildPendingTile(context, ref, request);
//               }).toList(),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildPendingTile(
//     BuildContext context,
//     WidgetRef ref,
//     conn.Connection request,
//   ) {
//     final otherUserId = request.from;
//     if (otherUserId.isEmpty) {
//       return const ListTile(
//         leading: CircleAvatar(child: Icon(Icons.error)),
//         title: Text('Invalid Request'),
//         subtitle: Text('Missing user ID'),
//       );
//     }

//     final userAsync = ref.watch(otherProfileProvider(otherUserId));

//     return userAsync.when(
//       loading: () => const ListTile(
//         leading: CircleAvatar(child: CircularProgressIndicator()),
//         title: Text('Loading...'),
//       ),
//       error: (error, stack) => ListTile(
//         leading: const CircleAvatar(child: Icon(Icons.person)),
//         title: const Text('Unknown User'),
//         subtitle: Text('Error: $error'),
//       ),
//       data: (user) {
//         if (user == null) {
//           return const ListTile(
//             leading: CircleAvatar(child: Icon(Icons.person)),
//             title: Text('Unknown User'),
//           );
//         }

//         final displayName = user.firstName?.isNotEmpty == true ? user.firstName! : 'Unknown User';
//         final displayBio = user.bio.isNotEmpty == true ? user.bio : 'Professional';
//         final displayImage = user.profileImagePath?.isNotEmpty == true ? user.profileImagePath : null;
//         final initial = displayName.isNotEmpty ? displayName[0].toUpperCase() : '?';

//         final userProfile = UserProfileProv(
//           id: otherUserId,
//           name: displayName,
//           bio: displayBio,
//           profileImagePath: displayImage,
//           location: user.location,
//           workExperience: user.workExperience,
//           education: user.education,
//           industry: user.industry,
//           profileVisits: user.profileVisits,
//         );

//         return ListTile(
//           leading: CircleAvatar(
//             backgroundImage: displayImage != null ? NetworkImage(displayImage) : null,
//             child: displayImage == null ? Text(initial) : null,
//           ),
//           title: Text(displayName),
//           subtitle: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 displayBio,
//                 maxLines: 1,
//                 overflow: TextOverflow.ellipsis,
//               ),
//               const Text(
//                 'Mutual connections: 0',
//                 style: TextStyle(fontSize: 12, color: Color(0xFF666666)),
//               ),
//             ],
//           ),
//           trailing: Row(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               OutlinedButton(
//                 onPressed: () => _handleRequestAction(context, ref, request, false),
//                 style: OutlinedButton.styleFrom(
//                   padding: const EdgeInsets.symmetric(horizontal: 12),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(24),
//                   ),
//                   side: const BorderSide(color: Color(0xFF666666)),
//                 ),
//                 child: const Text('Decline'),
//               ),
//               const SizedBox(width: 8),
//               ElevatedButton(
//                 onPressed: () => _handleRequestAction(context, ref, request, true),
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: const Color(0xFF0A66C2),
//                   foregroundColor: Colors.white,
//                   padding: const EdgeInsets.symmetric(horizontal: 12),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(24),
//                   ),
//                 ),
//                 child: const Text('Accept'),
//               ),
//             ],
//           ),
//           onTap: () {
//             Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (context) => UserProfile(userProfile: userProfile),
//               ),
//             );
//           },
//         );
//       },
//     );
//   }

//   Future<void> _handleRequestAction(
//     BuildContext context,
//     WidgetRef ref,
//     conn.Connection request,
//     bool accept,
//   ) async {
//     try {
//       final notifier = ref.read(conn.connectionProvider.notifier);
//       final requestId = request.id;

//       if (requestId.isEmpty) {
//         throw StateError('Invalid request: request_id is empty');
//       }

//       if (accept) {
//         await notifier.acceptRequest(request.from);
//       } else {
//         await notifier.declineRequest(request.from);
//       }
//       ref.invalidate(conn.pendingConnectionsProvider(request.to));
//       ref.invalidate(otherProfileProvider(request.from));

//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Request ${accept ? 'accepted' : 'declined'}')),
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Failed to ${accept ? 'accept' : 'decline'} request: $e')),
//       );
//     }
//   }

//   Widget _buildConnectionsList({
//     required List<conn.Connection> connections,
//     required BuildContext context,
//     required WidgetRef ref,
//     bool useLinkedInStyle = false,
//     bool compact = false,
//   }) {
//     return useLinkedInStyle
//         ? ListView.builder(
//             shrinkWrap: true,
//             physics: const NeverScrollableScrollPhysics(),
//             itemCount: connections.length,
//             itemBuilder: (context, index) {
//               return ConnectionListItem(
//                 connection: connections[index],
//                 useLinkedInStyle: true,
//                 showHeader: showHeader,
//                 userId: userId,
//                 showConnections: showConnections,
//               );
//             },
//           )
//         : compact
//             ? Card(
//                 margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child: Padding(
//                   padding: const EdgeInsets.all(8.0),
//                   child: GridView.builder(
//                     shrinkWrap: true,
//                     physics: const NeverScrollableScrollPhysics(),
//                     gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                       crossAxisCount: 3,
//                       crossAxisSpacing: 8,
//                       mainAxisSpacing: 8,
//                       childAspectRatio: 0.8,
//                     ),
//                     itemCount: connections.length,
//                     itemBuilder: (context, index) {
//                       return ConnectionListItem(
//                         connection: connections[index],
//                         compact: true,
//                         showHeader: showHeader,
//                         userId: userId,
//                         showConnections: showConnections,
//                       );
//                     },
//                   ),
//                 ),
//               )
//             : ListView.builder(
//                 shrinkWrap: true,
//                 physics:  NeverScrollableScrollPhysics(),
//                 itemCount: connections.length,
//                 itemBuilder: (context, index) {
//                   return ConnectionListItem(
//                     connection: connections[index],
//                     showHeader: showHeader,
//                     userId: userId,
//                     showConnections: showConnections,
//                   );
//                 },
//               );
//   }
// }
