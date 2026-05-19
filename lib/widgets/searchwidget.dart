// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:project/features/auth/domain/auth_provider.dart' as auth;
// import 'package:project/presentation/profile_page/profile_page.dart';
// import 'package:project/provider/connection_prov.dart' as conn;
// import 'package:project/provider/profile_provider.dart';
// import 'package:project/presentation/profile_page/user_profile.dart' as prof;

// class SearchWidget extends ConsumerWidget {
//   final List<Map<String, dynamic>> searchResults;
//   final List<dynamic> pendingRequests;
//   final List<dynamic> sentRequests;
//   final List<dynamic> connections;
//   final List<dynamic> filteredSentRequests;
//   final List<dynamic> filteredConnections;
//   final TextEditingController searchController;
//   final bool hasPendingRequests;
//   final bool hasSentRequests;
//   final bool hasConnections;
//   final bool hasSearchResults;
//   final bool showHeader;

//   const SearchWidget({
//     super.key,
//     required this.searchResults,
//     required this.pendingRequests,
//     required this.sentRequests,
//     required this.connections,
//     required this.filteredSentRequests,
//     required this.filteredConnections,
//     required this.searchController,
//     required this.hasPendingRequests,
//     required this.hasSentRequests,
//     required this.hasConnections,
//     required this.hasSearchResults,
//     required this.showHeader,
//   });

//   Future<void> _handleConnect(String userId, BuildContext context, WidgetRef ref) async {
//     try {
//       final currentUserId = ref.read(auth.userIdProvider);
//       if (currentUserId == null) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('Please log in to connect')),
//         );
//         return;
//       }

//       await ref.read(conn.connectionProvider.notifier).sendRequest(
//             currentUserId,
//             from: currentUserId,
//             to: userId,
//             message: 'Connection request',
//           );

//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Connection request sent')),
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Failed to connect: $e')),
//       );
//     }
//   }

//   Future<void> _handleFollow(String userId, BuildContext context, WidgetRef ref) async {
//   if (!context.mounted) return; // Add this check

//   try {
//     final currentUserId = ref.read(auth.userIdProvider);
//     if (currentUserId == null) {
//       if (!context.mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Please log in to follow')),
//       );
//       return;
//     }

//     await ref.read(profileProvider.notifier).followUser(userId: userId);

//     if (!context.mounted) return;
//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(content: Text('User followed')),
//     );
//   } catch (e) {
//     if (!context.mounted) return;
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(content: Text('Failed to follow: $e')),
//     );
//   }
// }
//   Widget _buildUserProfileCard(BuildContext context, WidgetRef ref, Map<String, dynamic> user) {
//     final userName = '${user['firstName'] ?? ''} ${user['lastName'] ?? ''}'.trim();
//     final profilePicture = user['profilePictureUrl']?.toString();
//     final initial = userName.isNotEmpty ? userName[0].toUpperCase() : '?';
// //     final userProfile = prof.UserProfile(
// //   userId: user['userId'].toString(),
// //   firstName: user['firstName'] ?? '',
// //   lastName: user['lastName'] ?? '',
// //   userName: user['userName'] ?? '',
// //   bio: user['headline'] ?? 'Professional',
// //   profileImageUrl: profilePicture,
// // );

//     return Container(
//       margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
//       child: Column(
//         children: [
//           // Header with Banner and Profile Picture
//           SizedBox(
//             width: double.infinity,
//             height: 120,
//             child: Stack(
//               clipBehavior: Clip.none,
//               children: [
//                 Container(
//                   width: double.infinity,
//                   height: 60,
//                   color: const Color(0xFFD8D8D8), // Light gray banner
//                 ),
//                 Positioned(
//                   top: 20,
//                   left: MediaQuery.of(context).size.width / 2 - 40,
//                   child: Container(
//                     decoration: BoxDecoration(
//                       shape: BoxShape.circle,
//                       border: Border.all(color: Colors.white, width: 3),
//                       boxShadow: const [
//                         BoxShadow(color: Colors.black12, blurRadius: 4, spreadRadius: 2),
//                       ],
//                     ),
//                     child: CircleAvatar(
//                       radius: 40,
//                       backgroundColor: const Color(0xFF0077B5),
//                       backgroundImage: profilePicture != null
//                           ? NetworkImage(profilePicture)
//                           : null,
//                       child: profilePicture == null
//                           ? Text(
//                               initial,
//                               style: const TextStyle(
//                                 fontSize: 28,
//                                 color: Colors.white,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             )
//                           : null,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           const SizedBox(height: 16),
//           // User Details
//           Text(
//             userName,
//             style: const TextStyle(
//               fontSize: 20,
//               fontWeight: FontWeight.bold,
//               color: Colors.black,
//             ),
//             textAlign: TextAlign.center,
//           ),
//           const SizedBox(height: 4),
//           Text(
//             user['headline'] ?? 'Professional',
//             style: const TextStyle(
//               fontSize: 14,
//               color: Color(0xFF666666),
//             ),
//             textAlign: TextAlign.center,
//           ),
//           const SizedBox(height: 16),
//           // Action Buttons
//           Row(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               OutlinedButton(
//                 style: OutlinedButton.styleFrom(
//                   side: const BorderSide(color: Color(0xFFD1C4E9)),
//                   padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
//                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//                 ),
//                 onPressed: () => _handleConnect(user['userId'].toString(), context, ref), // Removed unnecessary null-aware operator
//                 child: const Text(
//                   'Connect',
//                   style: TextStyle(
//                     color: Color(0xFFD1C4E9),
//                     fontSize: 14,
//                   ),
//                 ),
//               ),
//               const SizedBox(width: 12),
//               ElevatedButton(
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: const Color(0xFF0077B5),
//                   foregroundColor: Colors.white,
//                   padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
//                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//                 ),
//                 onPressed: () => _handleFollow(user['userId'].toString(), context, ref), // Removed unnecessary null-aware operator
//                 child: const Text(
//                   'Follow',
//                   style: TextStyle(fontSize: 14),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 8),
//           // View Profile Button
//           Center(
//             child: TextButton(
//               onPressed: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                     builder: (context) => ProfilePage(userId: user['userId'].toString()), // Removed unnecessary null-aware operator
//                   ),
//                 );
//               },
//               child: const Text(
//                 'View Profile',
//                 style: TextStyle(color: Colors.blue),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildPendingRequestTile(dynamic request, BuildContext context) {
//     // Placeholder implementation - adjust based on your request data structure
//     return ListTile(
//       title: Text(request.toString()), // Replace with actual user name
//       subtitle: const Text('Pending'),
//     );
//   }

//   Widget _buildRequestsSection({
//     required String title,
//     required List<dynamic> requests,
//     required bool isReceived,
//     required BuildContext context,
//   }) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16.0),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             title,
//             style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
//           ),
//           ...requests.map((req) => _buildPendingRequestTile(req, context)),
//         ],
//       ),
//     );
//   }

//   Widget _buildConnectionsList({required List<dynamic> connections, required BuildContext context}) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16.0),
//       child: Column(
//         children: connections.map((conn) => ListTile(
//           title: Text(conn.toString()), // Replace with actual user name
//         )).toList(),
//       ),
//     );
//   }

//   Widget _buildEmptyState() {
//     return const Center(
//       child: Text('No results found'),
//     );
//   }

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     return Column(
//       children: [
//         ListView.builder(
//           shrinkWrap: true,
//           physics: const NeverScrollableScrollPhysics(),
//           itemCount: searchResults.length,
//           itemBuilder: (context, index) {
//             final user = searchResults[index];
//             return _buildUserProfileCard(context, ref, user);
//           },
//         ),
//         const SizedBox(height: 16),
//         if (hasPendingRequests) ...[
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
//             child: Text(
//               'Pending Connection Requests (${pendingRequests.length})',
//               style: Theme.of(context)
//                   .textTheme
//                   .titleMedium
//                   ?.copyWith(fontWeight: FontWeight.bold),
//             ),
//           ),
//           ...pendingRequests.map((request) => _buildPendingRequestTile(request, context)),
//           const SizedBox(height: 16),
//         ],
//         if (hasSentRequests) ...[
//           _buildRequestsSection(
//             title: 'Sent Requests',
//             requests: searchController.text.isEmpty
//                 ? sentRequests
//                 : filteredSentRequests,
//             isReceived: false,
//             context: context,
//           ),
//           const SizedBox(height: 16),
//         ],
//         if (hasConnections) ...[
//           if (showHeader)
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Text(
//                     'Your Connections',
//                     style: Theme.of(context)
//                         .textTheme
//                         .titleMedium
//                         ?.copyWith(fontWeight: FontWeight.bold),
//                   ),
//                   if (connections.length > 5)
//                     TextButton(
//                       onPressed: () {},
//                       child: Text(
//                         'See all (${connections.length})',
//                         style: const TextStyle(color: Colors.blue),
//                       ),
//                     ),
//                 ],
//               ),
//             ),
//           _buildConnectionsList(
//             connections: searchController.text.isEmpty
//                 ? connections
//                 : filteredConnections,
//             context: context,
//           ),
//         ],
//         if (!hasSearchResults && !hasPendingRequests && !hasSentRequests && !hasConnections)
//           _buildEmptyState(),
//       ],
//     );
//   }
// }
