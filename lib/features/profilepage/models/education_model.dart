class EducationModel {
  final String? id;
  final String school;
  final String degree;
  final String startDate;
  final String? endDate;
  final List<String>? skills;
  final String? grade; // Added grade field
  final String? description; // Added description field

  EducationModel({
    this.id,
    required this.school,
    required this.degree,
    required this.startDate,
    this.endDate,
    this.skills,
    this.grade,
    this.description,
  });

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'school': school,
      'degree': degree,
      'startDate': startDate,
      if (endDate != null) 'endDate': endDate,
      if (skills != null) 'skills': skills,
      if (grade != null) 'grade': grade,
      if (description != null) 'description': description,
    };
  }

  factory EducationModel.fromJson(Map<String, dynamic> json) {
    return EducationModel(
      id: json['id']?.toString(),
      school: json['school'] as String,
      degree: json['degree'] as String,
      startDate: json['startDate'] as String,
      endDate: json['endDate']?.toString(),
      skills: (json['skills'] as List<dynamic>?)?.cast<String>(),
      grade: json['grade']?.toString(),
      description: json['description']?.toString(),
    );
  }
}
