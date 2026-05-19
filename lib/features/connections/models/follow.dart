// In connection_prov.dart
class Follow {
  final String firstName;
  final String followerId;
  final String followedId;
  final String? lastName;
  final String? headline;
  final String? profilePictureUrl;
  final String? createdAt;

  Follow({
    required this.followerId,
    required this.followedId,
    required this.firstName,
    this.lastName,
    this.headline,
    this.profilePictureUrl,
    this.createdAt,
  });

  factory Follow.fromJson(Map<String, dynamic> json) {
    return Follow(
      followerId: json['follower_id'] as String,
      followedId: json['followed_id'] as String,
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String?,
      headline: json['headline'] as String?,
      profilePictureUrl: json['profilePictureUrl'] as String?,
      createdAt: json['created_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'follower_id': followerId,
      'followed_id': followedId,
      'firstName': firstName,
      'lastName': lastName,
      'headline': headline,
      'profilePictureUrl': profilePictureUrl,
      'created_at': createdAt,
    };
  }
}
