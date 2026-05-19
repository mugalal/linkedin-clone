// import 'dart:convert';
// import 'package:http/http.dart' as http;

// class UserProfile {
//   final String userId;
//   final String name;
//   final String? bio;
//   final String? location;
//   final String? workExperience;
//   final String? education;
//   final List<String>? skills;
//   final String? industry;
//   final String? profileVisibility;
//   final String? profileImagePath;
//   final String? coverImagePath;
//   final String? resumePath;
//   final int? profileVisits;

//   static const String _baseUrl = 'https://your-api-domain.com/api'; // Replace with your API base URL

//   UserProfile(
//     {
//     required this.userId,
//     required this.name,
//     this.bio,
//     this.location,
//     this.workExperience,
//     this.education,
//     this.skills,
//     this.industry,
//     this.profileVisibility,
//     this.profileImagePath,
//     this.coverImagePath,
//     this.resumePath,
//     this.profileVisits,
//   });

//   // Convert JSON to UserProfile Object
//   factory UserProfile.fromJson(Map<String, dynamic> json) {
//     return UserProfile(
//       userId: json["userId"] ?? "",
//       name: json["name"] ?? "New User",
//       bio: json["bio"] ?? "Update your profile",
//       location: json["location"] ?? "",
//       workExperience: json["workExperience"] ?? "",
//       education: json["education"] ?? "",
//       skills: List<String>.from(json["skills"] ?? []),
//       industry: json["industry"] ?? "",
//       profileVisibility: json["profileVisibility"] ?? "Public",
//       profileImagePath: json["profileImagePath"],
//       coverImagePath: json["coverImagePath"],
//       resumePath: json["resumePath"],
//       profileVisits: json["profileVisits"],
//     );
//   }

//   // Convert UserProfile Object to JSON
//   Map<String, dynamic> toJson() {
//     return {
//       "userId": userId,
//       "name": name,
//       "bio": bio,
//       "location": location,
//       "workExperience": workExperience,
//       "education": education,
//       "skills": skills,
//       "industry": industry,
//       "profileVisibility": profileVisibility,
//       "profileImagePath": profileImagePath,
//       "coverImagePath": coverImagePath,
//       "resumePath": resumePath,
//       "profileVisits": profileVisits,
//     };
//   }

//   // Fetch user profile from API
//   static Future<UserProfile> fetchProfile(String userId, String authToken) async {
//     final response = await http.get(
//       Uri.parse('$_baseUrl/profiles/$userId'),
//       headers: {
//         'Authorization': 'Bearer $authToken',
//         'Content-Type': 'application/json',
//       },
//     );

//     if (response.statusCode == 200) {
//       return UserProfile.fromJson(json.decode(response.body));
//     } else {
//       throw Exception('Failed to load profile: ${response.statusCode}');
//     }
//   }

//   // Update user profile via API
//   Future<bool> updateProfile(String authToken) async {
//     final response = await http.put(
//       Uri.parse('$_baseUrl/profiles/$userId'),
//       headers: {
//         'Authorization': 'Bearer $authToken',
//         'Content-Type': 'application/json',
//       },
//       body: json.encode(toJson()),
//     );

//     return response.statusCode == 200;
//   }

//   // Upload profile image
//   static Future<bool> uploadProfileImage(
//       String userId, String filePath, String authToken) async {
//     var request = http.MultipartRequest(
//       'POST',
//       Uri.parse('$_baseUrl/profiles/$userId/image'),
//     );
//     request.headers['Authorization'] = 'Bearer $authToken';
//     request.files.add(await http.MultipartFile.fromPath('image', filePath));

//     var response = await request.send();
//     return response.statusCode == 200;
//   }

//   // Search profiles by criteria
//   static Future<List<UserProfile>> searchProfiles(
//       Map<String, dynamic> criteria, String authToken) async {
//     final response = await http.post(
//       Uri.parse('$_baseUrl/profiles/search'),
//       headers: {
//         'Authorization': 'Bearer $authToken',
//         'Content-Type': 'application/json',
//       },
//       body: json.encode(criteria),
//     );

//     if (response.statusCode == 200) {
//       List<dynamic> profilesJson = json.decode(response.body);
//       return profilesJson.map((json) => UserProfile.fromJson(json)).toList();
//     } else {
//       throw Exception('Failed to search profiles: ${response.statusCode}');
//     }
//   }

//   // Increment profile visits count
//   Future<bool> incrementProfileVisits(String authToken) async {
//     final response = await http.patch(
//       Uri.parse('$_baseUrl/profiles/$userId/visits'),
//       headers: {
//         'Authorization': 'Bearer $authToken',
//         'Content-Type': 'application/json',
//       },
//     );

//     return response.statusCode == 200;
//   }
// }
