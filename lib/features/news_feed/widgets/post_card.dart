// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:project/core/constants/colors.dart';
// import'packages:project/features/news_feed/widgets/post_card.dart';
// import '../../posts/screens/post_detail_screen.dart';
// import '../../posts/providers/post_provider.dart';
// import '../../posts/screens/edit_post_screen.dart';
// import "../../../routes/app_routes.dart";

// class PostCard extends ConsumerWidget {
//   final Post post;
//   final String currentUserId =
//       'user_1'; // Hardcoded for now, replace with auth later

//   const PostCard({super.key, required this.post});

//   // void _navigateToProfile(BuildContext context) {
//   //   if (post.author.id == currentUserId) {
//   //     // Navigate to the logged-in user's profile
//   //     Navigator.pushNamed(context, AppRoutes.profile, arguments: currentUserId);
//   //   } else if (post.author.id == "mashreq") {
//   //     // Navigate to company profile

//   //     // el part da mtlasam 5ales
//   //     Navigator.push(
//   //       context,
//   //       MaterialPageRoute(
//   //         builder: (context) => CompanyProfilePage(companyId: 'mashreq'),
//   //       ),
//   //       // Update with dynamic userId if needed
//   //     );
//   //   } else {
//   //     // Navigate to another user's profile
//   //     Navigator.pushNamed(
//   //       context,
//   //       AppRoutes.profile,
//   //       arguments: post.author.id,
//   //     );
//   //   }
//   // }

//     void _navigateToProfile(BuildContext context) {
//     // Navigate to the user's profile (current user or another user)
//     Navigator.pushNamed(
//       context,
//       AppRoutes.profile,
//       arguments: post.author.id,
//     );
//   }

//   void _showShareModal(BuildContext context) {
//     showModalBottomSheet(
//       context: context,
//       builder: (context) {
//         return Padding(
//           padding: const EdgeInsets.all(16.0),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               const Text(
//                 'Share Post',
//                 style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//               ),
//               const SizedBox(height: 16),
//               ListTile(
//                 leading: const Icon(Icons.link),
//                 title: const Text('Copy Link'),
//                 onTap: () {
//                   Navigator.pop(context);
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     const SnackBar(content: Text('Link copied to clipboard')),
//                   );
//                 },
//               ),
//               ListTile(
//                 leading: const Icon(Icons.message),
//                 title: const Text('Share via Message'),
//                 onTap: () {
//                   Navigator.pop(context);
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     const SnackBar(content: Text('Shared via Message')),
//                   );
//                 },
//               ),
//               ListTile(
//                 leading: const Icon(Icons.email),
//                 title: const Text('Share via Email'),
//                 onTap: () {
//                   Navigator.pop(context);
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     const SnackBar(content: Text('Shared via Email')),
//                   );
//                 },
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }

//   void _showMoreOptions(BuildContext context, WidgetRef ref) {
//     final isCurrentUserPost = post.author.id == currentUserId;

//     showModalBottomSheet(
//       context: context,
//       builder: (context) {
//         return Padding(
//           padding: const EdgeInsets.all(16.0),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               if (isCurrentUserPost) ...[
//                 ListTile(
//                   leading: const Icon(Icons.edit),
//                   title: const Text('Edit Post'),
//                   onTap: () {
//                     Navigator.pop(context);
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: (context) => EditPostScreen(post: post),
//                       ),
//                     );
//                   },
//                 ),
//                 ListTile(
//                   leading: const Icon(Icons.delete),
//                   title: const Text('Delete Post'),
//                   onTap: () {
//                     Navigator.pop(context);
//                     ref.read(postProvider.notifier).deletePost(post.id);
//                   },
//                 ),
//               ],
//               FutureBuilder<bool>(
//                 future: ref
//                     .read(postProvider.notifier)
//                     .isPostSaved(post.id, currentUserId),
//                 builder: (context, AsyncSnapshot<bool> snapshot) {
//                   if (snapshot.connectionState == ConnectionState.waiting) {
//                     return const ListTile(
//                       leading: Icon(Icons.bookmark),
//                       title: Text('Loading...'),
//                     );
//                   }
//                   if (snapshot.hasError) {
//                     return const ListTile(
//                       leading: Icon(Icons.bookmark),
//                       title: Text('Error'),
//                     );
//                   }
//                   final isSaved = snapshot.data ?? false;
//                   return ListTile(
//                     leading: const Icon(Icons.bookmark),
//                     title: Text(isSaved ? 'Unsave Post' : 'Save Post'),
//                     onTap: () {
//                       Navigator.pop(context);
//                       ref.read(postProvider.notifier).toggleSavePost(post.id);
//                     },
//                   );
//                 },
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final hasLiked = ref.watch(postProvider.notifier).hasLiked(post.id);

//     return Card(
//       margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
//       child: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: [
//                 CircleAvatar(
//                       backgroundImage: post.author.profileImageUrl != null
//                       ? NetworkImage(post.author.profileImageUrl!)
//                       : null,                  radius: 20,
//                 ),
//                 const SizedBox(width: 10),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       GestureDetector(
//                         onTap: () => _navigateToProfile(context),
//                         child: Text(
//                           post.author.name,
//                           style: const TextStyle(
//                             fontWeight: FontWeight.bold,
//                             fontSize: 16,
//                             color: AppColors.textPrimary,
//                           ),
//                         ),
//                       ),
//                       Text(
//                         post.timestamp.toString(),
//                         style: const TextStyle(color: Colors.grey),
//                       ),
//                     ],
//                   ),
//                 ),
//                 IconButton(
//                   icon: const Icon(Icons.more_vert),
//                   onPressed: () => _showMoreOptions(context, ref),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 10),
//             GestureDetector(
//               onTap: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                     builder: (context) => PostDetailScreen(post: post),
//                   ),
//                 );
//               },
//               child: Text(post.content),
//             ),
//             const SizedBox(height: 10),
//             if (post.mediaUrls.isNotEmpty)
//               SizedBox(
//                 height: 200,
//                 child: ListView.builder(
//                   scrollDirection: Axis.horizontal,
//                   itemCount: post.mediaUrls.length,
//                   itemBuilder: (context, mediaIndex) {
//                     return Padding(
//                       padding: const EdgeInsets.only(right: 8.0),
//                       child: Image.network(
//                         post.mediaUrls[mediaIndex],
//                         width: 200,
//                         fit: BoxFit.cover,
//                         errorBuilder: (context, error, stackTrace) {
//                           return const Icon(Icons.error);
//                         },
//                       ),
//                     );
//                   },
//                 ),
//               ),
//             const SizedBox(height: 10),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 InkWell(
//                   onTap: () {
//                     ref.read(postProvider.notifier).likePost(post.id);
//                   },
//                   child: Padding(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 8.0,
//                       vertical: 4.0,
//                     ),
//                     child: Row(
//                       children: [
//                         Icon(
//                           hasLiked ? Icons.thumb_up : Icons.thumb_up_outlined,
//                           color: const Color(0xFF0A66C2), // LinkedIn blue
//                         ),
//                         const SizedBox(width: 4),
//                         Text('${post.likes} Likes'),
//                       ],
//                     ),
//                   ),
//                 ),
//                 InkWell(
//                   onTap: () {
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: (context) => PostDetailScreen(post: post),
//                       ),
//                     );
//                   },
//                   child: Padding(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 8.0,
//                       vertical: 4.0,
//                     ),
//                     child: Row(
//                       children: [
//                         const Icon(
//                           Icons.comment,
//                           color: Color(0xFF0A66C2), // LinkedIn blue
//                         ),
//                         const SizedBox(width: 4),
//                         Text('${post.comments.length} Comments'),
//                       ],
//                     ),
//                   ),
//                 ),
//                 InkWell(
//                   onTap: () {
//                     _showShareModal(context);
//                     ref.read(postProvider.notifier).sharePost(post.id);
//                   },
//                   child: Padding(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 8.0,
//                       vertical: 4.0,
//                     ),
//                     child: Row(
//                       children: [
//                         const Icon(
//                           Icons.share,
//                           color: Color(0xFF0A66C2), // LinkedIn blue
//                         ),
//                         const SizedBox(width: 4),
//                         Text('${post.shares} Shares'),
//                       ],
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//             const Divider(),
//             if (post.comments.isNotEmpty)
//               Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const Text(
//                     'Recent Comments',
//                     style: TextStyle(fontWeight: FontWeight.bold),
//                   ),
//                   const SizedBox(height: 8),
//                   ListTile(
//                     leading: CircleAvatar(
//                       backgroundImage: post.author.profileImageUrl != null
//                       ? NetworkImage(post.author.profileImageUrl!)
//                       : null,
//                     ),
//                     title: Text(post.comments.first.author.name),
//                     subtitle: Text(post.comments.first.content),
//                   ),
//                 ],
//               ),
//           ],
//         ),
//       ),
//     );
//   }
// }
