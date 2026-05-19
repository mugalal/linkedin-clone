class ProfileModel {
  final String? userId;
  final String firstName;
  final String lastName;
  final String? userName;
  final String? email;
  final String bio;
  final String location;
  final String industry;
  final String? profilePictureUrl;
  final String? coverPhotoUrl;
  final String? resumeUrl;
  final String visibility;
  final List<Map<String, dynamic>>?
  experiences; // Renamed to match common usage
  final List<Map<String, dynamic>>? educations; // Renamed for consistency
  final List<Map<String, dynamic>>? certifications;
  final List<Map<String, dynamic>>? skills;

  ProfileModel({
    this.userId,
    required this.firstName,
    required this.lastName,
    this.userName,
    this.email,
    this.bio = '',
    this.location = '',
    this.industry = '',
    this.profilePictureUrl,
    this.coverPhotoUrl,
    this.resumeUrl,
    this.visibility = 'Public',
    this.experiences,
    this.educations,
    this.certifications,
    this.skills,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    // Ensure non-nullable fields have valid defaults
    final firstName = json['firstName'] as String? ?? 'Unknown';
    final lastName = json['lastName'] as String? ?? 'Unknown';
    if (firstName.isEmpty || lastName.isEmpty) {
      throw ArgumentError('firstName and lastName cannot be empty');
    }

    return ProfileModel(
      userId: json['userId'] as String?,
      firstName: firstName,
      lastName: lastName,
      userName: json['userName'] as String?,
      email: json['email'] as String?,
      bio: json['bio'] as String? ?? '',
      location: json['location'] as String? ?? '',
      industry: json['industry'] as String? ?? '',
      profilePictureUrl: json['profilePictureUrl'] as String?,
      coverPhotoUrl: json['coverPhotoUrl'] as String?,
      resumeUrl: json['resumeUrl'] as String?,
      visibility: json['visibility'] as String? ?? 'Public',
      experiences: _castList(json['experiences']),
      educations: _castList(json['educations']),
      certifications: _castList(json['certifications']),
      skills: _castList(json['skills']),
    );
  }

  // Helper method to safely cast lists
  static List<Map<String, dynamic>>? _castList(dynamic list) {
    if (list == null) return null;
    if (list is! List)
      throw ArgumentError('Expected a List, but got ${list.runtimeType}');
    return (list as List).cast<Map<String, dynamic>>();
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'firstName': firstName,
      'lastName': lastName,
      'userName': userName,
      'email': email,
      'bio': bio,
      'location': location,
      'industry': industry,
      'profilePictureUrl': profilePictureUrl,
      'coverPhotoUrl': coverPhotoUrl,
      'resumeUrl': resumeUrl,
      'visibility': visibility,
      'experiences': experiences,
      'educations': educations,
      'certifications': certifications,
      'skills': skills,
    };
  }
}
