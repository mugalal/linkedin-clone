// // import 'package:flutter/material.dart';
// // import 'package:flutter_riverpod/flutter_riverpod.dart';
// // import 'package:project/features/auth/domain/auth_provider.dart';
// // import 'package:project/widgets/search.dart';

// import 'package:flutter/material.dart';

// import '../../../../../core/services/notifications/notification_helper.dart';
// import '../../../../../provider/comProf_provider.dart';
// import '../../../../../routes/app_routes.dart';
// import '../../../../../presentation/profile_page/company_page_user.dart';
// import '../../../features/auth/presentation/settings_page.dart';

// // class HomeBody extends ConsumerWidget {
// //   const HomeBody({super.key});

// //   @override
// //   Widget build(BuildContext context, WidgetRef ref) {
// //     // Get the auth state which contains the logged-in user
// //     final authState = ref.watch(authProvider);
// //     final loggedInUser = authState.user;

// //     return Scaffold(
// //       backgroundColor: Colors.grey[100],

// //       appBar: AppBar(
// //         backgroundColor: Colors.white,
// //         elevation: 0,
// //         // Remove the leading property completely to eliminate the menu icon
// //         title: Row(
// //           children: [
// //             // Avatar opening settings
// //             GestureDetector(
// //               onTap: () {
// //                 Navigator.push(
// //                   context,
// //                   MaterialPageRoute(
// //                     builder: (context) => const SettingsPage(),
// //                     settings: RouteSettings(
// //                       arguments: {
// //                         'username': loggedInUser?.userName ?? '',
// //                         'email': loggedInUser?.email ?? '',
// //                       },
// //                     ),
// //                   ),
// //                 );
// //               },
// //               child: CircleAvatar(
// //                 backgroundColor: Colors.grey[300],
// //                 radius: 16,
// //                 child: Text(
// //                   loggedInUser?.userName.isNotEmpty == true
// //                       ? loggedInUser!.userName[0].toUpperCase()
// //                       : '?',
// //                   style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
// //                 ),
// //               ),
// //             ),
// //             const SizedBox(width: 10),

// //             // Search Bar
// //             Expanded(
// //               child: SizedBox(
// //                 height: 34,
// //                 child: Search(
// //                   onSearch: (query, filter) {
// //                     // Perform search logic with query and filter here
// //                     print('Searching "$query" with filter "$filter"');
// //                     // You can update state, filter a list, call a provider, etc.
// //                   },
// //                 ),
// //               ),
// //             ),
// //             const SizedBox(width: 8),

//             // New profile button
//             IconButton(
//               icon: Icon(
//                 Icons.person_outline,
//                 color: Colors.grey[700],
//                 size: 22,
//               ),
//               padding: EdgeInsets.zero,
//               constraints: BoxConstraints(),
//               onPressed: () {
//                 Navigator.pushNamed(
//                   context,
//                   AppRoutes.profile,
//                   arguments: {
//                     'username': loggedInUser?.userName ?? '',
//                     'email': loggedInUser?.email ?? '',
//                   },
//                 );
//               },
//             ),

//             // Existing chat button
//             IconButton(
//               icon: Icon(
//                 Icons.chat_outlined,
//                 color: Colors.grey[700],
//                 size: 22,
//               ),
//               padding: EdgeInsets.zero,
//               constraints: BoxConstraints(),
//               onPressed = () {
//                 NotificationHelper().mockMessageNotifications();
//               },
//             ),
//           ],
//         ),

//         actions: [], // Kept empty as in your original code
//       ),
//       body:
//           loggedInUser == null || !authState.isAuthenticated
//               ? _buildLoginPrompt(context)
//               : _buildHomeContent(context, loggedInUser, ref),
//     );
//   }

//   Widget _buildLoginPrompt(BuildContext context) {
//     return Container(
//       color: Colors.white,
//       child: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Text(
//               'Welcome to LinkedIn',
//               style: TextStyle(
//                 fontSize: 24,
//                 fontWeight: FontWeight.bold,
//                 color: Colors.blue[900],
//               ),
//             ),
//             const SizedBox(height: 16),
//             Text(
//               'Connect with your professional network',
//               style: TextStyle(fontSize: 16, color: Colors.grey[700]),
//             ),
//             const SizedBox(height: 32),
//             ElevatedButton(
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.blue[700],
//                 foregroundColor: Colors.white,
//                 minimumSize: Size(200, 45),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(24),
//                 ),
//               ),
//               onPressed: () {
//                 Navigator.pushReplacementNamed(context, AppRoutes.login);
//               },
//               child: const Text(
//                 'Sign In',
//                 style: TextStyle(fontWeight: FontWeight.bold),
//               ),
//             ),
//             const SizedBox(height: 16),
//             OutlinedButton(
//               style: OutlinedButton.styleFrom(
//                 foregroundColor: Colors.blue[700],
//                 minimumSize: Size(200, 45),
//                 side: BorderSide(color: Colors.blue[700]!),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(24),
//                 ),
//               ),
//               onPressed: () {
//                 Navigator.pushReplacementNamed(context, AppRoutes.signUp);
//               },
//               child: const Text(
//                 'Join Now',
//                 style: TextStyle(fontWeight: FontWeight.bold),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildPostOption(IconData icon, String label, Color color) {
//     return InkWell(
//       onTap: () {},
//       child: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
//         child: Row(
//           children: [
//             Icon(icon, color: color, size: 20),
//             const SizedBox(width: 4),
//             Text(
//               label,
//               style: TextStyle(
//                 color: Colors.grey[700],
//                 fontSize: 14,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildInteractionButton(
//     IconData icon,
//     String label, {
//     VoidCallback? onTap,
//   }) {
//     return InkWell(
//       onTap: onTap,
//       child: Padding(
//         padding: const EdgeInsets.symmetric(vertical: 8.0),
//         child: Row(
//           children: [
//             Icon(icon, color: Colors.grey[600], size: 18),
//             const SizedBox(width: 4),
//             Text(
//               label,
//               style: TextStyle(
//                 color: Colors.grey[600],
//                 fontSize: 12,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildHomeContent(
//     BuildContext context,
//     User loggedInUser,
//     WidgetRef ref,
//   ) {
//     final comProfile = ref.watch(comProfileProvider);
//     return ListView(
//       padding: const EdgeInsets.only(top: 8),
//       children: [
//         // Create Post Card
//         Card(
//           elevation: 0,
//           margin: EdgeInsets.symmetric(horizontal: 0, vertical: 4),
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
//           child: Padding(
//             padding: const EdgeInsets.all(12.0),
//             child: Column(
//               children: [
//                 Row(
//                   children: [
//                     CircleAvatar(
//                       backgroundColor: Colors.grey[300],
//                       radius: 20,
//                       child: Text(
//                         loggedInUser.userName.isNotEmpty
//                             ? loggedInUser.userName[0].toUpperCase()
//                             : '?',
//                         style: const TextStyle(fontWeight: FontWeight.bold),
//                       ),
//                     ),
//                     const SizedBox(width: 12),
//                     Expanded(
//                       child: InkWell(
//                         onTap: () {
//                           // Open post creation dialog/screen
//                         },
//                         child: Container(
//                           padding: EdgeInsets.symmetric(
//                             horizontal: 16,
//                             vertical: 12,
//                           ),
//                           decoration: BoxDecoration(
//                             border: Border.all(color: Colors.grey[400]!),
//                             borderRadius: BorderRadius.circular(30),
//                           ),
//                           child: Text(
//                             'Start a post',
//                             style: TextStyle(color: Colors.grey[700]),
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 16),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                   children: [
//                     _buildPostOption(Icons.image, 'Photo', Colors.blue[700]!),
//                     _buildPostOption(
//                       Icons.videocam,
//                       'Video',
//                       Colors.green[700]!,
//                     ),
//                     _buildPostOption(Icons.event, 'Event', Colors.orange[700]!),
//                     _buildPostOption(
//                       Icons.article,
//                       'Article',
//                       Colors.pink[700]!,
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ),
//         const SizedBox(height: 8),
//         Container(height: 8, color: Colors.grey[200]),
//         const SizedBox(height: 8),

//         // Sample Post
//         Card(
//           elevation: 0,
//           margin: EdgeInsets.symmetric(horizontal: 0, vertical: 0),
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Padding(
//                 padding: const EdgeInsets.only(
//                   top: 12.0,
//                   left: 16.0,
//                   right: 16.0,
//                 ),
//                 child: Row(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     CircleAvatar(
//                       backgroundColor: Colors.grey[300],
//                       radius: 24,
//                       child: Icon(
//                         Icons.business,
//                         color: Colors.grey[700],
//                         size: 24,
//                       ),
//                     ),
//                     const SizedBox(width: 12),
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           GestureDetector(
//                             onTap: () {
//                               Navigator.push(
//                                 context,
//                                 MaterialPageRoute(
//                                   builder:
//                                       (context) => CompanyProfilePage(
//                                         companyId: 'mashreq',
//                                       ),
//                                 ),
//                                 // Update with dynamic userId if needed
//                               );
//                             },
//                             child: Text(
//                               'Company Name',
//                               style: TextStyle(
//                                 fontWeight: FontWeight.bold,
//                                 fontSize: 16,
//                               ),
//                             ),
//                           ),
//                           Text(
//                             'Sponsored · 🌐',
//                             style: TextStyle(
//                               color: Colors.grey[600],
//                               fontSize: 14,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                     Icon(Icons.more_horiz, color: Colors.grey[600]),
//                   ],
//                 ),
//               ),
//               Padding(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 16.0,
//                   vertical: 12.0,
//                 ),
//                 child: Text(
//                   'We are looking for talented professionals to join our team! Check out our latest job openings.',
//                   style: TextStyle(fontSize: 14),
//                 ),
//               ),
//               Container(
//                 height: 220,
//                 color: Colors.grey[300],
//                 width: double.infinity,
//                 child: Center(
//                   child: Icon(
//                     Icons.business,
//                     size: 64,
//                     color: Colors.grey[600],
//                   ),
//                 ),
//               ),
//               Padding(
//                 padding: const EdgeInsets.all(12.0),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Row(
//                       children: [
//                         Container(
//                           decoration: BoxDecoration(
//                             color: Colors.blue[100],
//                             shape: BoxShape.circle,
//                           ),
//                           padding: EdgeInsets.all(4),
//                           child: Icon(
//                             Icons.thumb_up,
//                             size: 12,
//                             color: Colors.blue[700],
//                           ),
//                         ),
//                         const SizedBox(width: 4),
//                         Text(
//                           '42',
//                           style: TextStyle(
//                             color: Colors.grey[600],
//                             fontSize: 12,
//                           ),
//                         ),
//                       ],
//                     ),
//                     Text(
//                       '8 comments',
//                       style: TextStyle(color: Colors.grey[600], fontSize: 12),
//                     ),
//                   ],
//                 ),
//               ),
//               Divider(height: 0),
//               Padding(
//                 padding: const EdgeInsets.symmetric(vertical: 2.0),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                   children: [
//                     _buildInteractionButton(
//                       Icons.thumb_up_outlined,
//                       'Like',
//                       onTap: () {
//                         NotificationHelper().mockLikeNotifications();
//                       },
//                     ),
//                     _buildInteractionButton(
//                       Icons.comment_outlined,
//                       'Comment',
//                       onTap: () {
//                         NotificationHelper().mockCommentNotifications();
//                       },
//                     ),
//                     _buildInteractionButton(Icons.repeat, 'Repost'),
//                     _buildInteractionButton(Icons.send_outlined, 'Send'),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//         const SizedBox(height: 8),
//         Container(height: 8, color: Colors.grey[200]),
//         const SizedBox(height: 8),

// //         Card(
// //           elevation: 0,
// //           margin: EdgeInsets.symmetric(horizontal: 0),
// //           child: Padding(
// //             padding: const EdgeInsets.all(16.0),
// //             child: Column(
// //               children: [
// //                 CircleAvatar(
// //                   backgroundColor: Colors.grey[300],
// //                   radius: 40,
// //                   child: Text(
// //                     loggedInUser.userName.isNotEmpty
// //                         ? loggedInUser.userName[0].toUpperCase()
// //                         : '?',
// //                     style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
// //                   ),
// //                 ),
// //                 const SizedBox(height: 16),
// //                 Text(
// //                   loggedInUser.userName,
// //                   style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
// //                 ),
// //                 Text(
// //                   loggedInUser.email,
// //                   style: TextStyle(color: Colors.grey[600], fontSize: 14),
// //                 ),
// //                 const SizedBox(height: 16),

//                 // Personal Profile Button
//                 ElevatedButton(
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.white,
//                     foregroundColor: Colors.blue[700],
//                     elevation: 0,
//                     minimumSize: Size(double.infinity, 40),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(24),
//                       side: BorderSide(color: Colors.blue[700]!),
//                     ),
//                   ),
//                   onPressed: () {
//                     Navigator.pushNamed(
//                       context,
//                       AppRoutes.profile,
//                       arguments: {
//                         'username': loggedInUser.userName,
//                         'email': loggedInUser.email,
//                       },
//                     );
//                   },
//                   child: const Text(
//                     'View Personal Profile',
//                     style: TextStyle(fontWeight: FontWeight.bold),
//                   ),
//                 ),
//                 const SizedBox(height: 8),

//                 //company profile button
//                 if (comProfile.hasProfile)
//                   ElevatedButton(
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.white,
//                       foregroundColor: Colors.blue[700],
//                       elevation: 0,
//                       minimumSize: Size(double.infinity, 40),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(24),
//                         side: BorderSide(color: Colors.blue[700]!),
//                       ),
//                     ),
//                     onPressed: () {
//                       Navigator.pushNamed(
//                         context,
//                         AppRoutes.companyProfile,
//                         arguments: {'userId': loggedInUser.email},
//                       );
//                     },
//                     child: const Text(
//                       'View Company Profile',
//                       style: TextStyle(fontWeight: FontWeight.bold),
//                     ),
//                   ),
//                 const SizedBox(height: 8),

//                 if (!comProfile.hasProfile)
//                   ElevatedButton(
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.blue[50],
//                       foregroundColor: Colors.blue[700],
//                       elevation: 0,
//                       minimumSize: const Size(double.infinity, 40),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(24),
//                       ),
//                     ),
//                     onPressed: () async {
//                       final result = await Navigator.pushNamed(
//                         context,
//                         AppRoutes.createCompanyProfile,
//                         arguments: {'userId': loggedInUser.email},
//                       );
//                       if (result == true && context.mounted) {
//                         Navigator.pushNamed(
//                           context,
//                           AppRoutes.companyProfile,
//                           arguments: {'userId': loggedInUser.email},
//                         );
//                       }
//                     },
//                     child: const Text(
//                       'Create Company Profile',
//                       style: TextStyle(fontWeight: FontWeight.bold),
//                     ),
//                   ),
//                 const SizedBox(height: 8),

//                 // Logout Button
//                 ElevatedButton(
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.red[50],
//                     foregroundColor: Colors.red[700],
//                     elevation: 0,
//                     minimumSize: Size(double.infinity, 40),
//                   ),
//                   onPressed: () {
//                     // Update to use the new logout method
//                     ref.read(authProvider.notifier).logout();
//                     Navigator.pushReplacementNamed(context, AppRoutes.login);
//                   },
//                   child: const Text(
//                     'Logout',
//                     style: TextStyle(fontWeight: FontWeight.bold),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }
