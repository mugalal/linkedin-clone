// import 'dart:convert';
// import 'dart:io';
// import 'package:path/path.dart' as path;
// import 'package:path_provider/path_provider.dart';

// import 'package:project/model/appModel.dart';
// import 'dart:developer' as dev;
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:logger/logger.dart';

// class JSONStorage {
//   final Logger _logger = Logger();

//   /// 🔹 Dynamically get the file path with manual access option
//   static Future<String> getFilePath({
//     bool forManualAccess = false,
//     String fileName = 'user_data.json',
//   }) async {
//     if (forManualAccess) {
//       return '/storage/emulated/0/Download/$fileName';
//     }
//     final directory = await getApplicationDocumentsDirectory();
//     return path.join(directory.path, fileName);
//   }

//   static Future<File> _ensureInitializedFile({String fileName = 'user_data.json'}) async {
//     final filePath = await getFilePath(fileName: fileName);
//     final file = File(filePath);

//     if (!await file.exists()) {
//       await file.create(recursive: true);
//       await file.writeAsString(jsonEncode(_getDefaultDataStructure(fileName)));
//       dev.log('📄 Created new file: $filePath with default structure', name: 'StorageDebug');
//     } else if (await file.length() == 0) {
//       await file.writeAsString(jsonEncode(_getDefaultDataStructure(fileName)));
//       dev.log('📄 Initialized empty file: $filePath with default structure', name: 'StorageDebug');
//     }
//     return file;
//   }

//   static Map<String, dynamic> _getDefaultDataStructure(String fileName) {
//     if (fileName == 'posts.json') {
//       return {'posts': []};
//     } else if (fileName == 'job_applications.json') {
//       return {'applications': []};
//     }
//     return {
//       'users': [],
//       'pending': [],
//       'received': [],
//       'accepted': [],
//       'requestCounts': {},
//       'posts': [],
//       'savedPosts': {},
//       'blocked': [],
//     };
//   }

//   /// 📂 Load data with proper error handling
//   static Future<Map<String, dynamic>> _loadData(
//     File file, {
//     required String currentUserId,
//     String fileName = 'user_data.json',
//   }) async {
//     try {
//       final content = await file.readAsString();
//       if (content.trim().isEmpty) return _getDefaultDataStructure(fileName);

//       final decoded = jsonDecode(content);
//       if (decoded is Map<String, dynamic>) {
//         // Combine pending and received into a single list of all requests
//         final allRequests = List<Map<String, dynamic>>.from(decoded['pending'] ?? []) +
//             List<Map<String, dynamic>>.from(decoded['received'] ?? decoded['Request sent'] ?? []);

//         return {
//           'users': List<Map<String, dynamic>>.from(decoded['users'] ?? []),
//           'pending': allRequests.where((req) => req['from'] == currentUserId).toList(),
//           'received': allRequests.where((req) => req['to'] == currentUserId).toList(),
//           'accepted': List<Map<String, dynamic>>.from(decoded['accepted'] ?? []),
//           'requestCounts': Map<String, int>.from(decoded['requestCounts'] ?? {}),
//           'posts': List<Map<String, dynamic>>.from(decoded['posts'] ?? []),
//           'savedPosts': Map<String, dynamic>.from(decoded['savedPosts'] ?? {}),
//           'blocked': List<Map<String, dynamic>>.from(decoded['blocked'] ?? []),
//         };
//       } else if (decoded is List) {
//         dev.log('📂 Migrating List to Map in ${file.path}', name: 'JSONStorage');
//         return {
//           'users': List<Map<String, dynamic>>.from(decoded),
//           'pending': [],
//           'received': [],
//           'accepted': [],
//           'requestCounts': {},
//           'posts': [],
//           'savedPosts': {},
//           'blocked': [],
//         };
//       }
//       dev.log('❌ Decoded data is not a Map or List: $decoded', name: 'JSONStorage');
//       return _getDefaultDataStructure(fileName);
//     } catch (e) {
//       dev.log('❌ Error loading data: $e', name: 'JSONStorage');
//       return _getDefaultDataStructure(fileName);
//     }
//   }

//   static Future<void> sendFollowRequest(
//     String message,
//     String requesterId,
//     String receiverId,
//     String currentUserId,
//   ) async {
//     try {
//       if (requesterId.isEmpty || receiverId.isEmpty) {
//         throw Exception('requesterId or receiverId is empty');
//       }
//       final file = await _ensureInitializedFile(fileName: 'user_data.json');
//       final data = await _loadData(file, currentUserId: currentUserId, fileName: 'user_data.json');

//       final requestId = '${requesterId}_${receiverId}_${DateTime.now().millisecondsSinceEpoch}';
//       final timestamp = DateTime.now().toIso8601String();
//       final request = {
//         'id': requestId,
//         'from': requesterId,
//         'to': receiverId,
//         'message': message,
//         'status': 'pending',
//         'created_at': timestamp,
//       };

//       if (currentUserId == requesterId) {
//         data['pending'] ??= [];
//         data['pending'].add(request);
//       } else if (currentUserId == receiverId) {
//         request['status'] = 'received';
//         data['received'] ??= [];
//         data['received'].add(request);
//       }

//       data['requestCounts'][requesterId] = (data['requestCounts'][requesterId] ?? 0) + 1;

//       await saveData(file, data, fileName: 'user_data.json');
//       dev.log('✅ Follow request sent from $requesterId to $receiverId', name: 'Follow');
//     } catch (e) {
//       dev.log('❌ Failed to send Follow request: $e', name: 'Follow');
//       rethrow;
//     }
//   }

//   static Future<void> removeFollowRequest(
//     String requesterId,
//     String receiverId,
//     String currentUserId, {
//     bool isConnection = false,
//   }) async {
//     try {
//       final file = await _ensureInitializedFile(fileName: 'user_data.json');
//       final data = await _loadData(file, currentUserId: currentUserId, fileName: 'user_data.json');

//       if (currentUserId == requesterId) {
//         data['pending'] = (data['pending'] as List? ?? [])
//             .where((r) => !(r['from'] == requesterId && r['to'] == receiverId))
//             .toList();
//       } else if (currentUserId == receiverId) {
//         data['received'] = (data['received'] as List? ?? [])
//             .where((r) => !(r['from'] == requesterId && r['to'] == receiverId))
//             .toList();
//       }

//       await saveData(file, data, fileName: 'user_data.json');
//       dev.log(
//         '✅ Follow request removed between $requesterId and $receiverId',
//         name: 'Connections',
//       );
//     } catch (e) {
//       dev.log('❌ Failed to remove follow request: $e', name: 'Connections');
//       rethrow;
//     }
//   }

//   static Future<void> sendConnectionRequest(
//     String message,
//     String requesterId,
//     String receiverId,
//     String currentUserId,
//   ) async {
//     try {
//       if (requesterId.isEmpty || receiverId.isEmpty) {
//         throw Exception('requesterId or receiverId is empty');
//       }
//       final file = await _ensureInitializedFile(fileName: 'user_data.json');
//       final data = await _loadData(file, currentUserId: currentUserId, fileName: 'user_data.json');

//       final requestId = '${requesterId}_${receiverId}_${DateTime.now().millisecondsSinceEpoch}';
//       final timestamp = DateTime.now().toIso8601String();
//       final request = {
//         'id': requestId,
//         'from': requesterId,
//         'to': receiverId,
//         'message': message,
//         'status': 'pending',
//         'created_at': timestamp,
//       };

//       if (currentUserId == requesterId) {
//         data['pending'] ??= [];
//         data['pending'].add(request);
//       } else if (currentUserId == receiverId) {
//         request['status'] = 'received';
//         data['received'] ??= [];
//         data['received'].add(request);
//       }

//       data['requestCounts'][requesterId] = (data['requestCounts'][requesterId] ?? 0) + 1;

//       await saveData(file, data, fileName: 'user_data.json');
//       dev.log(
//         '✅ Connection request sent from $requesterId to $receiverId',
//         name: 'Connections',
//       );
//     } catch (e) {
//       dev.log('❌ Failed to send connection request: $e', name: 'Connections');
//       rethrow;
//     }
//   }

//   static Future<void> initializeMockUsers(String currentUserId) async {
//     try {
//       final file = await _ensureInitializedFile(fileName: 'user_data.json');
//       final data = await _loadData(file, currentUserId: currentUserId, fileName: 'user_data.json');

//       if (data['users'].isEmpty || data['users'].length <= 1) {
//         final mockUsers = [
//           {
//             'email': 'alex@gmail.com',
//             'password': 'alexASD124',
//             'username': 'Alex Johnson',
//             'isVerified': true,
//             'isLoggedIn': false,
//             'resetToken': null,
//             'verificationOtp': null,
//             'name': 'Alex Johnson',
//             'bio': 'Senior Flutter Developer at TechCorp',
//             'location': 'San Francisco, CA',
//             'workExperience': '5 years',
//             'education': 'B.Sc. in Computer Science',
//             'skills': ['Flutter', 'Dart', 'Firebase'],
//             'industry': 'Software Development',
//             'profileVisibility': 'Public',
//             'userId': 'alex@gmail.com',
//             'profileImagePath': 'https://randomuser.me/api/portraits/men/1.jpg',
//             'coverImagePath': null,
//             'resumePath': null,
//             'companyProfile': {},
//           },
//           {
//             'email': 'maria@gmail.com',
//             'password': 'mariaASD124',
//             'username': 'Maria Garcia',
//             'isVerified': true,
//             'isLoggedIn': false,
//             'resetToken': null,
//             'verificationOtp': null,
//             'name': 'Maria Garcia',
//             'bio': 'UX/UI Designer at DesignHub',
//             'location': 'New York, NY',
//             'workExperience': '4 years',
//             'education': 'MFA in Design',
//             'skills': ['UI Design', 'UX Research', 'Figma'],
//             'industry': 'Design',
//             'profileVisibility': 'Public',
//             'userId': 'maria@gmail.com',
//             'profileImagePath': 'https://randomuser.me/api/portraits/women/1.jpg',
//             'coverImagePath': null,
//             'resumePath': null,
//             'companyProfile': {},
//           },
//           {
//             'email': 'james@gmail.com',
//             'password': 'jamesASD124',
//             'username': 'James Smith',
//             'isVerified': true,
//             'isLoggedIn': false,
//             'resetToken': null,
//             'verificationOtp': null,
//             'name': 'James Smith',
//             'bio': 'Product Manager at InnovateCo',
//             'location': 'Austin, TX',
//             'workExperience': '6 years',
//             'education': 'MBA in Product Management',
//             'skills': ['Product Strategy', 'Agile', 'Market Research'],
//             'industry': 'Product Management',
//             'profileVisibility': 'Public',
//             'userId': 'james@gmail.com',
//             'profileImagePath': 'https://randomuser.me/api/portraits/men/2.jpg',
//             'coverImagePath': null,
//             'resumePath': null,
//             'companyProfile': {},
//           },
//           {
//             'email': 'sarah@gmail.com',
//             'password': 'sarahASD124',
//             'username': 'Sarah Williams',
//             'isVerified': true,
//             'isLoggedIn': false,
//             'resetToken': null,
//             'verificationOtp': null,
//             'name': 'Sarah Williams',
//             'bio': 'Mobile Developer at AppWorks',
//             'location': 'Seattle, WA',
//             'workExperience': '3 years',
//             'education': 'B.Eng in Software Engineering',
//             'skills': ['Flutter', 'Kotlin', 'Swift'],
//             'industry': 'Mobile Development',
//             'profileVisibility': 'Public',
//             'userId': 'sarah@gmail.com',
//             'profileImagePath': 'https://randomuser.me/api/portraits/women/2.jpg',
//             'coverImagePath': null,
//             'resumePath': null,
//             'companyProfile': {},
//           },
//         ];

//         data['users'].addAll(mockUsers);

//         data['accepted'].addAll([
//           {
//             'id': 'conn1',
//             'from': 'malak@gmail.com',
//             'to': 'alex@gmail.com',
//             'status': 'accepted',
//             'created_at': DateTime.now().subtract(Duration(days: 7)).toIso8601String(),
//           },
//           {
//             'id': 'conn2',
//             'from': 'malak@gmail.com',
//             'to': 'maria@gmail.com',
//             'status': 'accepted',
//             'created_at': DateTime.now().subtract(Duration(days: 5)).toIso8601String(),
//           },
//         ]);

//         if (currentUserId == 'malak@gmail.com') {
//           data['pending'].addAll([
//             {
//               'id': 'pending1',
//               'from': 'malak@gmail.com',
//               'to': 'james@gmail.com',
//               'status': 'pending',
//               'message': 'Please connect with me!',
//               'created_at': DateTime.now().subtract(Duration(days: 2)).toIso8601String(),
//             },
//           ]);
//           data['received'].addAll([
//             {
//               'id': 'pending2',
//               'from': 'sarah@gmail.com',
//               'to': 'malak@gmail.com',
//               'status': 'received',
//               'message': 'Interested in collaborating!',
//               'created_at': DateTime.now().subtract(Duration(days: 1)).toIso8601String(),
//             },
//           ]);
//         } else if (currentUserId == 'james@gmail.com') {
//           data['received'].addAll([
//             {
//               'id': 'pending1',
//               'from': 'malak@gmail.com',
//               'to': 'james@gmail.com',
//               'status': 'received',
//               'message': 'Please connect with me!',
//               'created_at': DateTime.now().subtract(Duration(days: 2)).toIso8601String(),
//             },
//           ]);
//         } else if (currentUserId == 'sarah@gmail.com') {
//           data['pending'].addAll([
//             {
//               'id': 'pending2',
//               'from': 'sarah@gmail.com',
//               'to': 'malak@gmail.com',
//               'status': 'pending',
//               'message': 'Interested in collaborating!',
//               'created_at': DateTime.now().subtract(Duration(days: 1)).toIso8601String(),
//             },
//           ]);
//         }

//         await saveData(file, data, fileName: 'user_data.json');
//         dev.log('✅ Mock users and connections initialized', name: 'JSONStorage');
//       }
//     } catch (e) {
//       dev.log('❌ Error initializing mock users: $e', name: 'JSONStorage');
//       rethrow;
//     }
//   }

//   Map<String, dynamic> _generateuserMockData() {
//     return {
//       'users': [
//         {
//           'email': 'malak@gmail.com',
//           'password': 'malakASD124',
//           'username': 'Malak Osama',
//           'isVerified': true,
//           'isLoggedIn': true,
//           'resetToken': null,
//           'verificationOtp': null,
//           'name': 'New User',
//           'bio': 'Update your profile',
//           'location': '',
//           'workExperience': '',
//           'education': '',
//           'skills': [],
//           'industry': '',
//           'profileVisibility': 'Public',
//           'userId': 'malak@gmail.com',
//           'profileImagePath': null,
//           'coverImagePath': null,
//           'resumePath': null,
//           'companyProfile': {},
//         },
//         {
//           'email': 'alex@gmail.com',
//           'password': 'alexASD124',
//           'username': 'Alex Johnson',
//           'isVerified': true,
//           'isLoggedIn': false,
//           'resetToken': null,
//           'verificationOtp': null,
//           'name': 'Alex Johnson',
//           'bio': 'Senior Flutter Developer at TechCorp',
//           'location': 'San Francisco, CA',
//           'workExperience': '5 years',
//           'education': 'B.Sc. in Computer Science',
//           'skills': ['Flutter', 'Dart', 'Firebase'],
//           'industry': 'Software Development',
//           'profileVisibility': 'Public',
//           'userId': 'alex@gmail.com',
//           'profileImagePath': 'https://randomuser.me/api/portraits/men/1.jpg',
//           'coverImagePath': null,
//           'resumePath': null,
//           'companyProfile': {},
//         },
//         {
//           'email': 'maria@gmail.com',
//           'password': 'mariaASD124',
//           'username': 'Maria Garcia',
//           'isVerified': true,
//           'isLoggedIn': false,
//           'resetToken': null,
//           'verificationOtp': null,
//           'name': 'Maria Garcia',
//           'bio': 'UX/UI Designer at DesignHub',
//           'location': 'New York, NY',
//           'workExperience': '4 years',
//           'education': 'MFA in Design',
//           'skills': ['UI Design', 'UX Research', 'Figma'],
//           'industry': 'Design',
//           'profileVisibility': 'Public',
//           'userId': 'maria@gmail.com',
//           'profileImagePath': 'https://randomuser.me/api/portraits/women/1.jpg',
//           'coverImagePath': null,
//           'resumePath': null,
//           'companyProfile': {},
//         },
//         {
//           'email': 'james@gmail.com',
//           'password': 'jamesASD124',
//           'username': 'James Smith',
//           'isVerified': true,
//           'isLoggedIn': false,
//           'resetToken': null,
//           'verificationOtp': null,
//           'name': 'James Smith',
//           'bio': 'Product Manager at InnovateCo',
//           'location': 'Austin, TX',
//           'workExperience': '6 years',
//           'education': 'MBA in Product Management',
//           'skills': ['Product Strategy', 'Agile', 'Market Research'],
//           'industry': 'Product Management',
//           'profileVisibility': 'Public',
//           'userId': 'james@gmail.com',
//           'profileImagePath': 'https://randomuser.me/api/portraits/men/2.jpg',
//           'coverImagePath': null,
//           'resumePath': null,
//           'companyProfile': {},
//         },
//         {
//           'email': 'sarah@gmail.com',
//           'password': 'sarahASD124',
//           'username': 'Sarah Williams',
//           'isVerified': true,
//           'isLoggedIn': false,
//           'resetToken': null,
//           'verificationOtp': null,
//           'name': 'Sarah Williams',
//           'bio': 'Mobile Developer at AppWorks',
//           'location': 'Seattle, WA',
//           'workExperience': '3 years',
//           'education': 'B.Eng in Software Engineering',
//           'skills': ['Flutter', 'Kotlin', 'Swift'],
//           'industry': 'Mobile Development',
//           'profileVisibility': 'Public',
//           'userId': 'sarah@gmail.com',
//           'profileImagePath': 'https://randomuser.me/api/portraits/women/2.jpg',
//           'coverImagePath': null,
//           'resumePath': null,
//           'companyProfile': {},
//         },
//       ],
//       'posts': [],
//       'pending': [],
//       'received': [],
//       'accepted': [],
//       'requestCounts': {},
//       'savedPosts': {
//         'malak@gmail.com': [],
//       },
//       'blocked': [],
//     };
//   }

//   static Future<void> removeConnection(String from, String to) async {
//     try {
//       final file = await _ensureInitializedFile(fileName: 'user_data.json');
//       final data = await _loadData(file, currentUserId: from, fileName: 'user_data.json');

//       data['accepted'] = (data['accepted'] as List)
//           .where((conn) => !(conn['from'] == from && conn['to'] == to) &&
//                           !(conn['from'] == to && conn['to'] == from))
//           .toList();

//       await saveData(file, data, fileName: 'user_data.json');
//       dev.log('✅ Connection removed between $from and $to', name: 'Connections');
//     } catch (e) {
//       dev.log('❌ Failed to remove connection: $e', name: 'Connections');
//       rethrow;
//     }
//   }

//   static Future<Map<String, dynamic>> getConnectionData(String currentUserId) async {
//     try {
//       final file = await _ensureInitializedFile(fileName: 'user_data.json');
//       final data = await _loadData(file, currentUserId: currentUserId, fileName: 'user_data.json');

//       return {
//         'pending': List<Map<String, dynamic>>.from(data['pending'] ?? []),
//         'received': List<Map<String, dynamic>>.from(data['received'] ?? []),
//         'accepted': List<Map<String, dynamic>>.from(data['accepted'] ?? []),
//       };
//     } catch (e) {
//       dev.log('❌ Failed to get connection data: $e', name: 'Connections');
//       return {
//         'pending': [],
//         'received': [],
//         'accepted': [],
//       };
//     }
//   }

//   static Future<void> addConnectionRequest(
//     Map<String, dynamic> request,
//     String currentUserId,
//   ) async {
//     try {
//       final file = await _ensureInitializedFile(fileName: 'user_data.json');
//       final data = await _loadData(file, currentUserId: currentUserId, fileName: 'user_data.json');

//       final requestExists = (data['pending'] as List<dynamic>).any((req) =>
//             req['from'] == request['from'] &&
//             req['to'] == request['to'] &&
//             req['status'] == 'pending') ||
//           (data['received'] as List<dynamic>).any((req) =>
//               req['from'] == request['from'] &&
//               req['to'] == request['to'] &&
//               req['status'] == 'received');

//       if (requestExists) {
//         dev.log('Request already exists: ${request['from']} to ${request['to']}', name: 'JSONStorage');
//         return;
//       }

//       if (request['from'] == null || request['to'] == null) {
//         dev.log('Missing required fields: from or to', name: 'JSONStorage');
//         throw StateError('Request missing from or to');
//       }

//       final requestId = request['id'] ?? '${request['from']}_${request['to']}_${DateTime.now().millisecondsSinceEpoch}';
//       final newRequest = {
//         'id': requestId,
//         'from': request['from'],
//         'to': request['to'],
//         'status': request['status'] ?? (currentUserId == request['from'] ? 'pending' : 'received'),
//         'message': request['message'] ?? 'Connection request',
//         'created_at': request['created_at'] ?? DateTime.now().toIso8601String(),
//       };

//       if (currentUserId == request['from']) {
//         data['pending'].add(newRequest);
//       } else if (currentUserId == request['to']) {
//         newRequest['status'] = 'received';
//         data['received'].add(newRequest);
//       }

//       await saveData(file, data, fileName: 'user_data.json');
//       dev.log('✅ Connection request added: ${request['id']}', name: 'JSONStorage');
//     } catch (e) {
//       dev.log('❌ Error adding connection request: $e', name: 'JSONStorage');
//       rethrow;
//     }
//   }

//   static Future<void> acceptRequest(
//     String fromUserId,
//     String toUserId,
//     String currentUserId,
//   ) async {
//     try {
//       final file = await _ensureInitializedFile(fileName: 'user_data.json');
//       final data = await _loadData(file, currentUserId: currentUserId, fileName: 'user_data.json');

//       final receivedRequests = data['received'] as List<dynamic>;
//       final requestIndex = receivedRequests.indexWhere(
//         (req) => req['from'] == fromUserId && req['to'] == toUserId && req['status'] == 'received',
//       );

//       if (requestIndex == -1) {
//         dev.log('Request not found for from: $fromUserId, to: $toUserId', name: 'JSONStorage');
//         throw Exception('Request not found');
//       }

//       final request = receivedRequests.removeAt(requestIndex);
//       final requestId = request['id'] as String?;

//       if (requestId == null) {
//         dev.log('Missing request ID for from: $fromUserId, to: $toUserId', name: 'JSONStorage');
//         throw StateError('Request ID is missing');
//       }

//       data['accepted'].add({
//         'id': requestId,
//         'from': fromUserId,
//         'to': toUserId,
//         'status': 'accepted',
//         'created_at': request['created_at'] ?? DateTime.now().toIso8601String(),
//         'message': request['message'] ?? 'Connection accepted',
//       });

//       await saveData(file, data, fileName: 'user_data.json');

//       dev.log('✅ Request accepted: $requestId from $fromUserId to $toUserId', name: 'JSONStorage');
//     } catch (e) {
//       dev.log('❌ Error accepting request: $e', name: 'JSONStorage');
//       rethrow;
//     }
//   }

//   static Future<void> declineRequest(
//     String fromUserId,
//     String toUserId,
//     String currentUserId,
//   ) async {
//     try {
//       final file = await _ensureInitializedFile(fileName: 'user_data.json');
//       final data = await _loadData(file, currentUserId: currentUserId, fileName: 'user_data.json');

//       final receivedRequests = data['received'] as List<dynamic>;
//       final requestIndex = receivedRequests.indexWhere(
//         (req) => req['from'] == fromUserId && req['to'] == toUserId && req['status'] == 'received',
//       );

//       if (requestIndex == -1) {
//         dev.log('Request not found for from: $fromUserId, to: $toUserId', name: 'JSONStorage');
//         throw Exception('Request not found');
//       }

//       receivedRequests.removeAt(requestIndex);

//       await saveData(file, data, fileName: 'user_data.json');

//       dev.log('✅ Request declined: from $fromUserId to $toUserId', name: 'JSONStorage');
//     } catch (e) {
//       dev.log('❌ Error declining request: $e', name: 'JSONStorage');
//       rethrow;
//     }
//   }

//   static Future<void> removeConnectionRequest(
//     String from,
//     String to,
//     String currentUserId, {
//     bool isConnection = false,
//     String? requestId,
//   }) async {
//     try {
//       final file = await _ensureInitializedFile(fileName: 'user_data.json');
//       final data = await _loadData(file, currentUserId: currentUserId, fileName: 'user_data.json');

//       if (currentUserId == from) {
//         data['pending'] = (data['pending'] as List? ?? []).where((r) {
//           final match = r['from'] == from &&
//               r['to'] == to &&
//               (requestId == null || r['id'] == requestId);
//           return !match;
//         }).toList();
//       } else if (currentUserId == to) {
//         data['received'] = (data['received'] as List? ?? []).where((r) {
//           final match = r['from'] == from &&
//               r['to'] == to &&
//               (requestId == null || r['id'] == requestId);
//           return !match;
//         }).toList();
//       }

//       await saveData(file, data, fileName: 'user_data.json');
//       dev.log(
//         '✅ Connection request removed between $from and $to (requestId: $requestId)',
//         name: 'Connections',
//       );
//     } catch (e) {
//       dev.log('❌ Failed to remove connection request: $e', name: 'Connections');
//       rethrow;
//     }
//   }

//   static Future<void> blockUser({
//     required String blockerId,
//     required String blockedId,
//   }) async {
//     try {
//       final file = await _ensureInitializedFile(fileName: 'user_data.json');
//       final data = await _loadData(file, currentUserId: blockerId, fileName: 'user_data.json');

//       final isAlreadyBlocked = (data['blocked'] as List).any(
//           (block) => block['blocker'] == blockerId && block['blocked'] == blockedId);

//       if (isAlreadyBlocked) {
//         data['blocked'] = (data['blocked'] as List)
//             .where((block) => !(block['blocker'] == blockerId && block['blocked'] == blockedId))
//             .toList();
//       } else {
//         data['blocked'] ??= [];
//         data['blocked'].add({
//           'blocker': blockerId,
//           'blocked': blockedId,
//           'timestamp': DateTime.now().toIso8601String(),
//         });
//       }

//       await saveData(file, data, fileName: 'user_data.json');
//       dev.log(
//         '✅ ${isAlreadyBlocked ? 'Unblocked' : 'Blocked'} user $blockedId by $blockerId',
//         name: 'BlockUser',
//       );
//     } catch (e) {
//       dev.log('❌ Failed to block user: $e', name: 'BlockUser');
//       rethrow;
//     }
//   }

//   static Future<bool> isUserBlocked({
//     required String currentUserId,
//     required String otherUserId,
//   }) async {
//     try {
//       final file = await _ensureInitializedFile(fileName: 'user_data.json');
//       final data = await _loadData(file, currentUserId: currentUserId, fileName: 'user_data.json');

//       return (data['blocked'] as List).any((block) =>
//           (block['blocker'] == currentUserId && block['blocked'] == otherUserId) ||
//           (block['blocker'] == otherUserId && block['blocked'] == currentUserId));
//     } catch (e) {
//       dev.log('❌ Failed to check block status: $e', name: 'BlockUser');
//       return false;
//     }
//   }

//   static Future<List<Map<String, dynamic>>> getBlockedUsers(String userId) async {
//     try {
//       final file = await _ensureInitializedFile(fileName: 'user_data.json');
//       final data = await _loadData(file, currentUserId: userId, fileName: 'user_data.json');

//       final blocks =
//           (data['blocked'] as List).where((block) => block['blocker'] == userId).toList();

//       final users = data['users'] as List;

//       return blocks.map((block) {
//         final blockedUser = users.firstWhere(
//           (user) => user['userId'] == block['blocked'],
//           orElse: () => {'name': 'Unknown User', 'userId': block['blocked']},
//         );

//         return {
//           'id': block['blocked'],
//           'name': blockedUser['name'],
//           'profileImagePath': blockedUser['profileImagePath'] ?? '',
//           'timestamp': block['timestamp'],
//         };
//       }).toList();
//     } catch (e) {
//       dev.log('❌ Failed to get blocked users: $e', name: 'BlockUser');
//       return [];
//     }
//   }

//   static Future<void> registerUser(
//     String email,
//     String verificationCode,
//   ) async {
//     try {
//       final file = await _ensureInitializedFile(fileName: 'user_data.json');
//       final data = await _loadData(file, currentUserId: email, fileName: 'user_data.json');

//       if (data['users'].any((u) => u['email'] == email)) {
//         throw Exception('User already exists');
//       }

//       data['users'].add({
//         'email': email,
//         'verified': false,
//         'verificationCode': verificationCode,
//         'createdAt': DateTime.now().toIso8601String(),
//         'isVerified': false,
//         'isLoggedIn': false,
//         'resetToken': null,
//         'verificationOtp': null,
//         'username': '',
//         'userId': email,
//         'companyProfile': {},
//       });

//       await saveData(file, data, fileName: 'user_data.json');
//       dev.log('✅ User registered: $email', name: 'Auth');
//     } catch (e) {
//       dev.log('❌ Error registering user: $e', name: 'Auth');
//       rethrow;
//     }
//   }

//   static Future<void> saveConnectionData({
//     List<Map<String, dynamic>> connections = const [],
//     List<Map<String, dynamic>> follow = const [],
//     Map<String, dynamic> connectionData = const {},
//     List<Map<String, dynamic>> additionalData = const [],
//     bool isConnection = true,
//     bool append = false,
//     required String currentUserId,
//   }) async {
//     try {
//       final file = await _ensureInitializedFile(fileName: 'user_data.json');
//       final data = await _loadData(file, currentUserId: currentUserId, fileName: 'user_data.json');

//       final existingPending = List<Map<String, dynamic>>.from(data['pending'] ?? []);
//       final existingReceived = List<Map<String, dynamic>>.from(data['received'] ?? []);
//       final existingAccepted = List<Map<String, dynamic>>.from(data['accepted'] ?? []);

//       if (connectionData.isNotEmpty) {
//         data.addAll(connectionData);
//       }

//       if (isConnection) {
//         data['pending'] = existingPending
//             .where((req) => req['status'] != 'pending' || !connections.any((c) => c['requestId'] == req['id']))
//             .toList();

//         data['received'] = existingReceived
//             .where((req) => req['status'] != 'received' || !connections.any((c) => c['requestId'] == req['id']))
//             .toList();

//         data['accepted'] = existingAccepted
//             .where((req) => req['status'] != 'accepted' || !connections.any((c) => c['requestId'] == req['id']))
//             .toList();

//         for (final connection in connections) {
//           if (connection['status'] == 'pending' && currentUserId == connection['from']) {
//             final requestId = connection['requestId'] ??
//                 '${connection['from']}_${connection['to']}_${DateTime.now().millisecondsSinceEpoch}';
//             data['pending'].add({
//               'id': requestId,
//               'from': connection['from'],
//               'to': connection['to'],
//               'status': 'pending',
//               'created_at': connection['timestamp'] ?? DateTime.now().toIso8601String(),
//             });
//           } else if (connection['status'] == 'pending' && currentUserId == connection['to']) {
//             final requestId = connection['requestId'] ??
//                 '${connection['from']}_${connection['to']}_${DateTime.now().millisecondsSinceEpoch}';
//             data['received'].add({
//               'id': requestId,
//               'from': connection['from'],
//               'to': connection['to'],
//               'status': 'received',
//               'created_at': connection['timestamp'] ?? DateTime.now().toIso8601String(),
//             });
//           } else if (connection['status'] == 'accepted') {
//             data['accepted'].add({
//               'id': connection['requestId'] ?? '${connection['from']}_${connection['to']}_${DateTime.now().millisecondsSinceEpoch}',
//               'from': connection['from'],
//               'to': connection['to'],
//               'status': 'accepted',
//               'created_at': connection['timestamp'] ?? DateTime.now().toIso8601String(),
//             });
//           }
//         }

//         if (append) {
//           data['pending'] = [
//             ...data['pending'],
//             ...additionalData.where((d) => d['status'] == 'pending' && d['from'] == currentUserId),
//           ];
//           data['received'] = [
//             ...data['received'],
//             ...additionalData.where((d) => d['status'] == 'received' && d['to'] == currentUserId),
//           ];
//         }

//         await saveData(file, data, fileName: 'user_data.json');
//         dev.log('✅ Connection data saved successfully', name: 'Connections');
//       } else {
//         data['pending'] = existingPending
//             .where((req) => req['status'] != 'pending' || !follow.any((f) => f['requestId'] == req['id']))
//             .toList();

//         data['received'] = existingReceived
//             .where((req) => req['status'] != 'received' || !follow.any((f) => f['requestId'] == req['id']))
//             .toList();

//         data['accepted'] = existingAccepted
//             .where((req) => req['status'] != 'accepted' || !follow.any((f) => f['requestId'] == req['id']))
//             .toList();

//         for (final followEntry in follow) {
//           if (followEntry['status'] == 'pending' && currentUserId == followEntry['requesterId']) {
//             final requestId = followEntry['requestId'] ??
//                 '${followEntry['requesterId']}_${followEntry['receiverId']}_${DateTime.now().millisecondsSinceEpoch}';
//             data['pending'].add({
//               'id': requestId,
//               'from': followEntry['requesterId'],
//               'to': followEntry['receiverId'],
//               'status': 'pending',
//               'message': 'User followed successfully',
//               'created_at': followEntry['timestamp'] ?? DateTime.now().toIso8601String(),
//             });
//           } else if (followEntry['status'] == 'pending' && currentUserId == followEntry['receiverId']) {
//             final requestId = followEntry['requestId'] ??
//                 '${followEntry['requesterId']}_${followEntry['receiverId']}_${DateTime.now().millisecondsSinceEpoch}';
//             data['received'].add({
//               'id': requestId,
//               'from': followEntry['requesterId'],
//               'to': followEntry['receiverId'],
//               'status': 'received',
//               'message': 'User followed successfully',
//               'created_at': followEntry['timestamp'] ?? DateTime.now().toIso8601String(),
//             });
//           } else if (followEntry['status'] == 'accepted') {
//             data['accepted'].add({
//               'id': followEntry['requestId'] ?? '${followEntry['requesterId']}_${followEntry['receiverId']}_${DateTime.now().millisecondsSinceEpoch}',
//               'from': followEntry['requesterId'],
//               'to': followEntry['receiverId'],
//               'status': 'accepted',
//               'created_at': followEntry['timestamp'] ?? DateTime.now().toIso8601String(),
//             });
//           }
//         }

//         if (append) {
//           data['pending'] = [
//             ...data['pending'],
//             ...additionalData.where((d) => d['status'] == 'pending' && d['from'] == currentUserId),
//           ];
//           data['received'] = [
//             ...data['received'],
//             ...additionalData.where((d) => d['status'] == 'received' && d['to'] == currentUserId),
//           ];
//         }

//         await saveData(file, data, fileName: 'user_data.json');
//         dev.log('✅ Follow data saved successfully', name: 'Follow');
//       }
//     } catch (e) {
//       dev.log('❌ Failed to save connection/follow data: $e', name: 'Connections/Follow');
//       rethrow;
//     }
//   }

//   static Future<bool> verifyUser(String email, String code) async {
//     try {
//       final file = await _ensureInitializedFile(fileName: 'user_data.json');
//       final data = await _loadData(file, currentUserId: email, fileName: 'user_data.json');

//       final userIndex = data['users'].indexWhere((u) => u['email'] == email);
//       if (userIndex == -1) return false;

//       if (data['users'][userIndex]['verificationCode'] == code) {
//         data['users'][userIndex]['verified'] = true;
//         data['users'][userIndex]['isVerified'] = true;
//         data['users'][userIndex]['verificationCode'] = null;
//         await saveData(file, data, fileName: 'user_data.json');
//         return true;
//       }
//       return false;
//     } catch (e) {
//       dev.log('❌ Error verifying user: $e', name: 'Auth');
//       return false;
//     }
//   }

//   static Future<void> saveCompanyProfile(
//     String userId,
//     Map<String, dynamic> profile,
//   ) async {
//     try {
//       final sanitizedProfile = _sanitizeProfileData(profile);
//       await updateUserProfile(userId, sanitizedProfile);
//       dev.log(
//         '✅ Company profile saved for user: $userId',
//         name: 'StorageDebug',
//       );
//     } catch (e) {
//       dev.log(
//         '❌ Error saving company profile (User: $userId): $e',
//         name: 'StorageDebug',
//       );
//       rethrow;
//     }
//   }

//   static Map<String, dynamic> _sanitizeProfileData(
//     Map<String, dynamic> profile,
//   ) {
//     return {
//       'userId': profile['userId']?.toString() ?? '',
//       'companyName': profile['companyName']?.toString() ?? '',
//       'industry': profile['industry']?.toString() ?? '',
//       'description': profile['description']?.toString() ?? '',
//       'headquarters': profile['headquarters']?.toString() ?? '',
//       'website': profile['website']?.toString() ?? '',
//       'specialties': _ensureMapList(profile['specialties']),
//       'logoBytes': profile['logoBytes'],
//       'comCoverImageBytes': profile['comCoverImageBytes'],
//       'createdAt': profile['createdAt'] ?? DateTime.now().toIso8601String(),
//     };
//   }

//   static List<String> _ensureStringList(dynamic input) {
//     if (input == null) return <String>[];
//     if (input is List) return input.map((e) => e.toString()).toList();
//     return [input.toString()];
//   }

//   static List<Map<String, dynamic>> _ensureMapList(dynamic input) {
//     if (input == null) return <Map<String, dynamic>>[];
//     if (input is List) {
//       return input.whereType<Map<String, dynamic>>().toList();
//     }
//     return [];
//   }

//   static Future<List<Map<String, dynamic>>> getJobPostings(
//     String userId,
//   ) async {
//     try {
//       final profile = await getCompanyProfile(userId);
//       return _ensureMapList(profile?['specialties']);
//     } catch (e) {
//       dev.log('❌ Error getting job postings: $e', name: 'StorageDebug');
//       return [];
//     }
//   }

//   static Future<Map<String, dynamic>?> getUserProfile(String email) async {
//     try {
//       final users = await loadUsers();
//       try {
//         return users.firstWhere((user) => user['email'] == email);
//       } on StateError {
//         dev.log('⚠️ No profile found for user: $email', name: 'ProfileDebug');
//         return null;
//       }
//     } catch (e) {
//       dev.log('❌ Error getting user profile: $e', name: 'StorageDebug');
//       return null;
//     }
//   }

//   static Future<Map<String, dynamic>?> getCompanyProfile(String userId) async {
//     try {
//       final profile = await getUserProfile(userId);
//       return profile != null && profile['companyProfile'] != null
//           ? _sanitizeProfileData(profile['companyProfile'])
//           : null;
//     } catch (e) {
//       dev.log('❌ Error loading company profile: $e', name: 'StorageDebug');
//       return null;
//     }
//   }

//   static Future<List<JobApplication>> getJobApplications(String jobId) async {
//     try {
//       final file = await _getApplicationsFile();
//       final content = await file.readAsString();
//       if (content.isEmpty) return [];

//       final data = jsonDecode(content) as List;
//       return data
//           .whereType<Map<String, dynamic>>()
//           .map((item) => JobApplication.fromJson(item))
//           .where((app) => app.jobId == jobId)
//           .toList();
//     } catch (e) {
//       dev.log('Error getting applications: $e', name: 'StorageDebug');
//       return [];
//     }
//   }

//   static Future<void> updateApplicationStatus(
//     String jobId,
//     String applicationId,
//     String newStatus,
//   ) async {
//     try {
//       final file = await _getApplicationsFile();
//       final content = await file.readAsString();
//       final List data = content.isEmpty ? [] : jsonDecode(content) as List;

//       final updatedData = data.map((item) {
//         if (item is! Map<String, dynamic>) return item;
//         final app = item;
//         if (app['id'] == applicationId && app['jobId'] == jobId) {
//           return {...app, 'status': newStatus};
//         }
//         return app;
//       }).toList();

//       await file.writeAsString(const JsonEncoder.withIndent('  ').convert(updatedData));
//     } catch (e) {
//       dev.log('Error updating application status: $e', name: 'StorageDebug');
//       rethrow;
//     }
//   }

//   static Future<File> _getApplicationsFile() async {
//     try {
//       final directory = await getApplicationDocumentsDirectory();
//       final filePath = path.join(directory.path, 'job_applications.json');
//       final file = File(filePath);

//       if (!await file.exists()) {
//         await file.create(recursive: true);
//         await file.writeAsString('[]');
//       }

//       return file;
//     } catch (e) {
//       dev.log('Error getting applications file: $e', name: 'StorageDebug');
//       rethrow;
//     }
//   }

//   static Future<bool> _requestStoragePermission() async {
//     if (Platform.isAndroid || Platform.isIOS) {
//       try {
//         var storageStatus = await Permission.storage.status;
//         var manageStorageStatus = await Permission.manageExternalStorage.status;

//         if (!storageStatus.isGranted) {
//           storageStatus = await Permission.storage.request();
//         }

//         if (!manageStorageStatus.isGranted) {
//           manageStorageStatus = await Permission.manageExternalStorage.request();
//         }

//         dev.log(
//           '📂 Storage Permissions - Storage: ${storageStatus.isGranted}, '
//           'Manage Storage: ${manageStorageStatus.isGranted}',
//           name: 'StorageDebug',
//         );

//         return storageStatus.isGranted && manageStorageStatus.isGranted;
//       } catch (e) {
//         dev.log('❌ Permission Request Error: $e', name: 'StorageDebug');
//         return false;
//       }
//     }
//     return true;
//   }

//   static Future<File> openFile({
//     bool forManualAccess = false,
//     FileMode mode = FileMode.append,
//     String fileName = 'user_data.json',
//   }) async {
//     try {
//       // if (!await _requestStoragePermission()) {
//       //   throw Exception("❌ Storage permissions not granted");
//       // }

//       final filePath = await getFilePath(forManualAccess: forManualAccess, fileName: fileName);
//       final file = File(filePath);

//       if (!await file.parent.exists()) {
//         await file.parent.create(recursive: true);
//       }

//       if (!await file.exists()) {
//         await file.create();
//         await file.writeAsString(jsonEncode(_getDefaultDataStructure(fileName)));
//         dev.log('📄 Created new file: $filePath', name: 'StorageDebug');
//       }

//       dev.log(
//         '📂 Opened file: $filePath with mode: $mode',
//         name: 'StorageDebug',
//       );
//       return file;
//     } catch (e) {
//       dev.log('❌ File Open Error: $e', name: 'StorageDebug');
//       rethrow;
//     }
//   }

//   static Future<void> saveUsers(
//     List<Map<String, dynamic>> users, {
//     bool saveForManualAccess = false,
//   }) async {
//     try {
//       final file = await openFile(
//         forManualAccess: saveForManualAccess,
//         mode: FileMode.write,
//         fileName: 'user_data.json',
//       );
//       final data = await _loadData(file, currentUserId: '', fileName: 'user_data.json');
//       data['users'] = users;
//       await saveData(file, data, fileName: 'user_data.json');
//       dev.log('✅ Users saved successfully at ${file.path}', name: 'StorageDebug');
//     } catch (e) {
//       dev.log('❌ Error saving users: $e', name: 'StorageDebug');
//       rethrow;
//     }
//   }

//   static Future<List<Map<String, dynamic>>> loadUsers({
//     bool loadFromManualAccess = false,
//   }) async {
//     try {
//       final file = await openFile(
//         forManualAccess: loadFromManualAccess,
//         mode: FileMode.read,
//         fileName: 'user_data.json',
//       );

//       if (!await file.exists() || await file.length() == 0) {
//         dev.log('📂 No existing user data found', name: 'StorageDebug');
//         return [];
//       }

//       final content = await file.readAsString();

//       if (content.trim().isEmpty) {
//         return [];
//       }

//       final decoded = jsonDecode(content);
//       if (decoded is List) {
//         return decoded.whereType<Map<String, dynamic>>().toList();
//       } else if (decoded is Map<String, dynamic>) {
//         return List<Map<String, dynamic>>.from(decoded['users'] ?? []);
//       }
//       dev.log('❌ Invalid user data format: $decoded', name: 'StorageDebug');
//       return [];
//     } catch (e) {
//       dev.log('❌ Error loading users: $e', name: 'StorageDebug');
//       return [];
//     }
//   }

//   static Future<bool> exportToDownloads() async {
//     try {
//       final appFilePath = await getFilePath(fileName: 'user_data.json');
//       final sourceFile = File(appFilePath);

//       if (!await sourceFile.exists()) {
//         dev.log('❌ Source file does not exist', name: 'StorageDebug');
//         return false;
//       }

//       final downloadPath = '/storage/emulated/0/Download/user_data.json';
//       final destFile = File(downloadPath);

//       if (!await destFile.parent.exists()) {
//         await destFile.parent.create(recursive: true);
//       }

//       await sourceFile.copy(destFile.path);

//       dev.log('✅ File exported to Downloads', name: 'StorageDebug');
//       return true;
//     } catch (e) {
//       dev.log('❌ Export failed: $e', name: 'StorageDebug');
//       return false;
//     }
//   }

//  static Future<void> updateUserProfile(
//   String email,
//   Map<String, dynamic> updatedData,
// ) async {
//   try {
//     final users = await loadUsers();
//     final index = users.indexWhere((user) => user['email'] == email);

//     if (index == -1) {
//       dev.log('⚠️ User not found: $email', name: 'StorageDebug');
//       return;
//     }

//     // Create a deep copy of the existing user data
//     final updatedUser = Map<String, dynamic>.from(users[index]);

//     // Handle company profile separately
//     final existingCompanyData = updatedUser['companyProfile'] ?? <String, dynamic>{};
//     final updatedCompanyProfile = Map<String, dynamic>.from(existingCompanyData);

//     if (updatedData['type'] == 'company') {
//       updatedCompanyProfile.addAll(updatedData);
//     } else if (updatedData['companyProfile'] != null) {
//       updatedCompanyProfile.addAll(updatedData['companyProfile']);
//     }

//     // Update the user data
//     updatedUser.addAll(updatedData);
//     updatedUser['companyProfile'] = updatedCompanyProfile;

//     // Update the users list
//     users[index] = updatedUser;

//     await saveUsers(users);
//     dev.log('✅ User profile updated: $email', name: 'StorageDebug');
//   } catch (e) {
//     dev.log('❌ Error updating user profile: $e', name: 'StorageDebug');
//     rethrow;
//   }
// }

//   static Future<void> deleteUser(String email) async {
//     try {
//       final users = await loadUsers();
//       users.removeWhere((user) => user['email'] == email);
//       await saveUsers(users);
//       dev.log('✅ User deleted: $email', name: 'StorageDebug');
//     } catch (e) {
//       dev.log('❌ Error deleting user: $e', name: 'StorageDebug');
//       rethrow;
//     }
//   }

//   static Future<void> saveData(
//     File file,
//     Map<String, dynamic> data, {
//     String fileName = 'user_data.json',
//   }) async {
//     try {
//       // Pretty-print JSON with 2-space indentation
//       final encoder = JsonEncoder.withIndent('  ');
//       final prettyJson = encoder.convert(data);

//       if (fileName == 'posts.json') {
//         final posts = List<Map<String, dynamic>>.from(data['posts'] ?? []);
//         await file.writeAsString(encoder.convert({'posts': posts}), flush: true);
//       } else if (fileName == 'job_applications.json') {
//         final applications = List<Map<String, dynamic>>.from(data['applications'] ?? []);
//         await file.writeAsString(encoder.convert({'applications': applications}), flush: true);
//       } else {
//         await file.writeAsString(prettyJson, flush: true);
//       }
//       final savedContent = await file.readAsString();
//       dev.log('✅ Data saved successfully at ${file.path}, Contents: $savedContent', name: 'JSONStorage');
//     } catch (e) {
//       dev.log('❌ Failed to save data: $e', name: 'JSONStorage');
//       rethrow;
//     }
//   }

//   Map<String, dynamic> _data = {};
//   Map<String, dynamic> get data => _data;

//   JSONStorage() {
//     loadData(currentUserId: '', fileName: 'user_data.json');
//   }

//   Future<Map<String, dynamic>> loadData({
//     required String currentUserId,
//     String fileName = 'user_data.json',
//   }) async {
//     try {
//       final file = await _ensureInitializedFile(fileName: fileName);
//       if (await file.exists()) {
//         _data = await _loadData(file, currentUserId: currentUserId, fileName: fileName);
//         _logger.i('✅ Loaded data from ${file.path}');
//         _logger.i('Data contents: ${jsonEncode(_data)}');
//       } else {
//         _data = _getDefaultDataStructure(fileName);
//         await saveData(file, _data, fileName: fileName);
//         _logger.i('✅ Created new data file at ${file.path} with default data');
//         _logger.i('Data contents: ${jsonEncode(_data)}');
//       }
//       return _data;
//     } catch (e) {
//       _logger.e('❌ Failed to load data: $e');
//       return _getDefaultDataStructure(fileName);
//     }
//   }

// Map<String, dynamic> _generateMockData() {
//   return {
//     'users': [
//       {
//         'id': 'user_1',
//         'name': 'John Doe',
//         'email': 'john.doe@example.com',
//         'profileImageUrl': 'https://picsum.photos/150',
//       },
//       {
//         'id': 'user_2',
//         'name': 'Jane Smith',
//         'email': 'jane.smith@example.com',
//         'profileImageUrl': 'https://picsum.photos/150',
//       },
//     ],
//     'posts': [
//       {
//         'id': 'post_1',
//         'author': {
//           'id': 'user_1',
//           'name': 'John Doe',
//           'email': 'john.doe@example.com',
//           'profileImageUrl': 'https://picsum.photos/150',
//         },
//         'content': 'Excited to announce that I’ve started my new role as a Software Engineer!',
//         'timestamp': '2025-04-10T10:00:00Z',
//         'likes': 10,
//         'comments': [],
//         'tags': ['newjob', 'softwareengineering'],
//         'mediaUrls': [],
//         'type': 'text',
//         'shares': 2,
//       },
//       {
//         'id': 'post_2',
//         'author': {
//           'id': 'user_2',
//           'name': 'Jane Smith',
//           'email': 'jane.smith@example.com',
//           'profileImageUrl': 'https://picsum.photos/150',
//         },
//         'content': 'Had an amazing time at the Flutter Dev Conference 2025!',
//         'timestamp': '2025-04-11T15:30:00Z',
//         'likes': 15,
//         'comments': [],
//         'tags': ['flutter', 'conference'],
//         'mediaUrls': ['https://picsum.photos/600/400'],
//         'type': 'image',
//         'shares': 5,
//       },
//     ],
//     'pending': [],
//     'received': [],
//     'accepted': [],
//     'requestCounts': {},
//     'savedPosts': {
//       'user_1': ['post_2'],
//     },
//   };
// }

//   final jsonStorageProvider = Provider<JSONStorage>((ref) => JSONStorage());
// }
