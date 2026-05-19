class UserProfileProv {
  final String id;
  final String name;
  final String? bio;
  final String? location;
  final List<Map<String, dynamic>>? workExperience;
  final List<Map<String, dynamic>>? education;
  final List<String>? skills;
  final String? industry;
  final int? profileVisits;
  final String? profileImagePath;
  final String? coverImagePath;
  final String? connectionStatus;
  final bool? isRequestReceived;
  final String? blockedTimestamp;
  final String? resumePath;
  final List<Map<String, dynamic>>? certifications;

  UserProfileProv({
    required this.id,
    required this.name,
    this.bio,
    this.location,
    this.workExperience,
    this.education,
    this.skills,
    this.industry,
    this.profileVisits,
    this.profileImagePath,
    this.coverImagePath,
    this.connectionStatus,
    this.isRequestReceived,
    this.blockedTimestamp,
    this.resumePath,
    this.certifications,
  });

  factory UserProfileProv.fromJson(Map<String, dynamic> json) {
    return UserProfileProv(
      id: json['id'] as String,
      name: json['name'] as String,
      bio: json['bio'] as String?,
      location: json['location'] as String?,
      workExperience:
          (json['workExperience'] as List<dynamic>?)
              ?.map((e) => Map<String, dynamic>.from(e as Map))
              .toList(),
      education:
          (json['education'] as List<dynamic>?)
              ?.map((e) => Map<String, dynamic>.from(e as Map))
              .toList(),
      skills: (json['skills'] as List<dynamic>?)?.cast<String>(),
      industry: json['industry'] as String?,
      profileVisits: json['profileVisits'] as int?,
      profileImagePath: json['profileImagePath'] as String?,
      coverImagePath: json['coverImagePath'] as String?,
      connectionStatus: json['connectionStatus'] as String?,
      isRequestReceived: json['isRequestReceived'] as bool?,
      blockedTimestamp: json['blockedTimestamp'] as String?,
      resumePath: json['resumePath'] as String?,
      certifications:
          (json['certifications'] as List<dynamic>?)
              ?.map((e) => Map<String, dynamic>.from(e as Map))
              .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'bio': bio,
      'location': location,
      'workExperience': workExperience,
      'education': education,
      'skills': skills,
      'industry': industry,
      'profileVisits': profileVisits,
      'profileImagePath': profileImagePath,
      'coverImagePath': coverImagePath,
      'connectionStatus': connectionStatus,
      'isRequestReceived': isRequestReceived,
      'blockedTimestamp': blockedTimestamp,
      'resumePath': resumePath,
      'certifications': certifications,
    };
  }
}
