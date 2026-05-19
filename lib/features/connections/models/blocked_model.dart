class BlockedUser {
  final String id;
  final String userId;
  final String blockedUserId;

  // Added optional fields that might be needed for display based on errors
  final String? firstName;
  final String? lastName;
  final String? profilePictureUrl;
  final String? headline;

  const BlockedUser({
    required this.id,
    required this.userId,
    required this.blockedUserId,
    this.firstName,
    this.lastName,
    this.profilePictureUrl,
    this.headline,
  });

  factory BlockedUser.fromJson(Map<String, dynamic> json) {
    return BlockedUser(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      blockedUserId: json['blocked_user_id'] as String,
      firstName: json['first_name'] as String?,
      lastName: json['last_name'] as String?,
      profilePictureUrl: json['profile_picture_url'] as String?,
      headline: json['headline'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'blocked_user_id': blockedUserId,
      'first_name': firstName,
      'last_name': lastName,
      'profile_picture_url': profilePictureUrl,
      'headline': headline,
    };
  }
}
