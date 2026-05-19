class User {
  final String userId;
  final String firstName;
  final String lastName;
  final String userName;
  final String headline;
  final String? profilePictureUrl;
  final String? requestedAt;

  User({
    required this.userId,
    required this.firstName,
    required this.lastName,
    required this.userName,
    required this.headline,
    this.profilePictureUrl,
    this.requestedAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      userId:
          json['user_id'] as String? ??
          json['_id'] as String? ??
          json['userId'] as String? ??
          '',
      firstName:
          json['first_name'] as String? ?? json['firstName'] as String? ?? '',
      lastName:
          json['last_name'] as String? ?? json['lastName'] as String? ?? '',
      userName:
          json['user_name'] as String? ?? json['userName'] as String? ?? '',
      headline:
          json['headline'] as String? ??
          json['headline'] as String? ??
          'No headline provided',
      profilePictureUrl:
          json['profile_picture_url'] as String? ??
          json['profilePictureUrl'] as String?,
      requestedAt:
          json['requested_at'] as String? ?? json['requestedAt'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'first_name': firstName,
      'last_name': lastName,
      'user_name': userName,
      'headline': headline,
      'profile_picture_url': profilePictureUrl,
      'requested_at': requestedAt,
    };
  }
}
