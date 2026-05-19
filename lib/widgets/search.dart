// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:project/core/services/connection_api.dart';
// import 'package:project/presentation/profile_page/user_profile.dart';
// import 'package:project/provider/connection_prov.dart' as conn;

// class SearchScreen extends ConsumerStatefulWidget {
//   const SearchScreen({super.key});

//   @override
//   ConsumerState<SearchScreen> createState() => _SearchScreenState();
// }

// class _SearchScreenState extends ConsumerState<SearchScreen> {
//   final TextEditingController _queryController = TextEditingController();
//   final TextEditingController _companyController = TextEditingController();
//   final TextEditingController _industryController = TextEditingController();
//   bool _isLoading = false;
//   String? _errorMessage;

//   @override
//   void dispose() {
//     _queryController.dispose();
//     _companyController.dispose();
//     _industryController.dispose();
//     super.dispose();
//   }

//   Future<void> _performSearch() async {
//     setState(() {
//       _isLoading = true;
//       _errorMessage = null;
//     });

//     try {
//       final notifier = ref.read(conn.connectionProvider.notifier);
//       await notifier.searchUsers(
//         query: _queryController.text.trim().isNotEmpty ? _queryController.text.trim() : null,
//         company: _companyController.text.trim().isNotEmpty ? _companyController.text.trim() : null,
//         industry: _industryController.text.trim().isNotEmpty ? _industryController.text.trim() : null,
//       );
//     } catch (e) {
//       setState(() {
//         _errorMessage = e.toString();
//       });
//     } finally {
//       setState(() {
//         _isLoading = false;
//       });
//     }
//   }

//   Future<void> _sendConnectionRequest(String userId) async {
//     try {
//       final apiService = await ref.read(connectionApiServiceProvider.future);
//       final result = await apiService.sendConnectionRequest(userId);
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(result['message'] as String)),
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Failed to send connection request: $e')),
//       );
//     }
//   }

//   Future<void> _blockUser(String userId) async {
//     try {
//       final apiService = await ref.read(connectionApiServiceProvider.future);
//       final result = await apiService.blockUser(userId);
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(result['message'] as String)),
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Failed to block user: $e')),
//       );
//     }
//   }

//   Future<void> _unblockUser(String userId) async {
//     try {
//       final apiService = await ref.read(connectionApiServiceProvider.future);
//       await apiService.unblockUser(userId);
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('User unblocked successfully')),
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Failed to unblock user: $e')),
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final connectionState = ref.watch(conn.connectionProvider);
//     final searchResults = connectionState.searchResults;

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Search Users'),
//         backgroundColor: Colors.white,
//         elevation: 0,
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Search Query Input
//             TextField(
//               controller: _queryController,
//               decoration: InputDecoration(
//                 labelText: 'Search by name',
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 suffixIcon: IconButton(
//                   icon: const Icon(Icons.clear),
//                   onPressed: () {
//                     _queryController.clear();
//                   },
//                 ),
//               ),
//               onSubmitted: (_) => _performSearch(),
//             ),
//             const SizedBox(height: 16),
//             // Company Filter Input
//             TextField(
//               controller: _companyController,
//               decoration: InputDecoration(
//                 labelText: 'Company',
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 suffixIcon: IconButton(
//                   icon: const Icon(Icons.clear),
//                   onPressed: () {
//                     _companyController.clear();
//                   },
//                 ),
//               ),
//               onSubmitted: (_) => _performSearch(),
//             ),
//             const SizedBox(height: 16),
//             // Industry Filter Input
//             TextField(
//               controller: _industryController,
//               decoration: InputDecoration(
//                 labelText: 'Industry',
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 suffixIcon: IconButton(
//                   icon: const Icon(Icons.clear),
//                   onPressed: () {
//                     _industryController.clear();
//                   },
//                 ),
//               ),
//               onSubmitted: (_) => _performSearch(),
//             ),
//             const SizedBox(height: 16),
//             // Search Button
//             ElevatedButton(
//               onPressed: _performSearch,
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: const Color(0xFF0A66C2),
//                 foregroundColor: Colors.white,
//                 padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//               ),
//               child: const Text('Search'),
//             ),
//             const SizedBox(height: 16),
//             // Search Results
//             Expanded(
//               child: _isLoading
//                   ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
//                   : _errorMessage != null
//                       ? Center(child: Text('Error: $_errorMessage'))
//                       : searchResults.isEmpty
//                           ? const Center(child: Text('No results found'))
//                           : ListView.builder(
//                               itemCount: searchResults.length,
//                               itemBuilder: (context, index) {
//                                 final user = searchResults[index];
//                                 final displayName = '${user['firstName'] ?? 'Unknown'} ${user['lastName'] ?? ''}';
//                                 final displayHeadline = user['headline'] ?? 'Professional';
//                                 final displayImage = user['profilePictureUrl'] as String?;
//                                 final initial = displayName.isNotEmpty ? displayName[0].toUpperCase() : '?';
//                                 final userId = user['userId'] as String;

//                                 return Card(
//                                   margin: const EdgeInsets.symmetric(vertical: 8),
//                                   child: Padding(
//                                     padding: const EdgeInsets.all(8.0),
//                                     child: Row(
//                                       children: [
//                                         // Profile Picture and Info
//                                         GestureDetector(
//                                           onTap: () {
//                                             Navigator.push(
//                                               context,
//                                               MaterialPageRoute(
//                                                 builder: (context) => UserProfile(
//                                                   userId: userId,
//                                                   name: displayName,
//                                                 ),
//                                               ),
//                                             );
//                                           },
//                                           child: Row(
//                                             children: [
//                                               CircleAvatar(
//                                                 backgroundImage: displayImage != null ? NetworkImage(displayImage) : null,
//                                                 child: displayImage == null ? Text(initial) : null,
//                                               ),
//                                               const SizedBox(width: 16),
//                                               Column(
//                                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                                 children: [
//                                                   Text(
//                                                     displayName,
//                                                     style: const TextStyle(
//                                                       fontSize: 16,
//                                                       fontWeight: FontWeight.bold,
//                                                     ),
//                                                   ),
//                                                   Text(
//                                                     displayHeadline,
//                                                     style: TextStyle(
//                                                       fontSize: 14,
//                                                       color: Colors.grey[600],
//                                                     ),
//                                                   ),
//                                                 ],
//                                               ),
//                                             ],
//                                           ),
//                                         ),
//                                         const Spacer(),
//                                         // Action Buttons
//                                         Column(
//                                           children: [
//                                             ElevatedButton(
//                                               onPressed: () => _sendConnectionRequest(userId),
//                                               style: ElevatedButton.styleFrom(
//                                                 backgroundColor: const Color(0xFF0A66C2),
//                                                 foregroundColor: Colors.white,
//                                                 minimumSize: const Size(100, 36),
//                                               ),
//                                               child: const Text('Connect'),
//                                             ),
//                                             const SizedBox(height: 8),
//                                             ElevatedButton(
//                                               onPressed: () => _blockUser(userId),
//                                               style: ElevatedButton.styleFrom(
//                                                 backgroundColor: Colors.red,
//                                                 foregroundColor: Colors.white,
//                                                 minimumSize: const Size(100, 36),
//                                               ),
//                                               child: const Text('Block'),
//                                             ),
//                                             const SizedBox(height: 8),
//                                             ElevatedButton(
//                                               onPressed: () => _unblockUser(userId),
//                                               style: ElevatedButton.styleFrom(
//                                                 backgroundColor: Colors.green,
//                                                 foregroundColor: Colors.white,
//                                                 minimumSize: const Size(100, 36),
//                                               ),
//                                               child: const Text('Unblock'),
//                                             ),
//                                           ],
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 );
//                               },
//                             ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
