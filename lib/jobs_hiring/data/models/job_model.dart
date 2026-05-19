class JobModel {
  final String? id;
  final String? title;
  final String? description;
  final String? location;
  final String? companyId;
  final String? companyName;
  final String? employmentType;
  final String? workplaceType;
  final String? experienceLevel;
  final String? industry;
  final double? salary;
  final String? postedBy;
  final DateTime? createdAt;
  final DateTime? expiresAt;
  final bool isActive;

  JobModel({
    this.id,
    this.title,
    this.description,
    this.location,
    this.companyId,
    this.companyName,
    this.employmentType,
    this.workplaceType,
    this.experienceLevel,
    this.industry,
    this.salary,
    this.postedBy,
    this.createdAt,
    this.expiresAt,
    this.isActive = true,
  });

  factory JobModel.fromJson(Map<String, dynamic> json) {
    print('Parsing JSON: $json'); // Debug log
    return JobModel(
      id: json['id'] as String?,
      title: json['title'] as String?,
      description: json['description'] as String?,
      location: json['location'] as String?,
      companyId: json['company_id'] as String?,
      companyName: json['company_name'] as String?,
      employmentType: json['employment_type'] as String?,
      workplaceType: json['workplace_type'] as String?,
      experienceLevel: json['experience_level'] as String?,
      industry: json['industry'] as String?,
      salary: _parseSalary(json['salary']),
      postedBy: json['user_id'] as String?,
      createdAt:
          json['posted_at'] != null
              ? DateTime.parse(json['posted_at'] as String)
              : null,
      expiresAt:
          json['expires_at'] != null
              ? DateTime.parse(json['expires_at'] as String)
              : null,
      isActive: json['status'] == 'Pending',
    );
  }

  static double? _parseSalary(dynamic value) {
    print('Parsing salary: $value'); // Debug log
    if (value == null) return null;
    if (value is num) return value.toDouble();
    if (value is String) {
      final parsed = double.tryParse(value);
      if (parsed == null) {
        print('Failed to parse salary: $value');
        return null; // Graceful fallback instead of throwing
      }
      return parsed;
    }
    print('Invalid salary type: $value');
    return null;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'location': location,
      'company_id': companyId,
      'company_name': companyName,
      'employment_type': employmentType,
      'workplace_type': workplaceType,
      'experience_level': experienceLevel,
      'industry': industry,
      'salary': salary,
      'user_id': postedBy,
      'posted_at': createdAt?.toIso8601String(),
      'expires_at': expiresAt?.toIso8601String(),
      'status': isActive ? 'Pending' : 'Closed',
    };
  }
}
