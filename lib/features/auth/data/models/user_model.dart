// Add this to your profile model or update your existing profile model
// to ensure it properly handles userName field from the API response

class UserModel {
  final String userId;
  final String userName; // Ensure this field is defined
  final String? firstName;
  final String? lastName;
  final String? bio;
  final String? headline;
  final String? location;
  final String? industry;
  final String? profilePictureUrl;
  final String? coverPhotoUrl;
  final bool isPremium;
  final bool isActive;
  final bool allowConnectionRequests;

  UserModel({
    required this.userId,
    required this.userName, // Make userName required
    this.firstName,
    this.lastName,
    this.bio,
    this.headline,
    this.location,
    this.industry,
    this.profilePictureUrl,
    this.coverPhotoUrl,
    this.isPremium = false,
    this.isActive = true,
    required this.allowConnectionRequests,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      userId: json['userId'] ?? json['id'] ?? '',
      userName: json['userName'] ?? '', // Parse userName from API
      firstName: json['firstName'],
      lastName: json['lastName'],
      bio: json['bio'],
      headline: json['headline'],
      location: json['location'],
      industry: json['industry'],
      profilePictureUrl: json['profilePictureUrl'],
      coverPhotoUrl: json['coverPhotoUrl'],
      isPremium: json['is_premium'] ?? false,
      isActive: json['is_active'] ?? true,

      allowConnectionRequests: json['allow_connection_requests'] ?? true,
    );
  }
}
