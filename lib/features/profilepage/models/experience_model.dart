class ExperienceModel {
  final String? id;
  final String companyName;
  final String position;
  final String startDate;
  final String? endDate;
  final bool currentJob;
  final String? description;
  final String? location;
  final List<String>? skills;

  ExperienceModel({
    this.id,
    required this.companyName,
    required this.position,
    required this.startDate,
    this.endDate,
    required this.currentJob,
    this.description,
    this.location,
    this.skills,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'companyName': companyName,
      'position': position,
      'startDate': startDate,
      'endDate': endDate,
      'currentJob': currentJob,
      'description': description,
      'location': location,
      'skills': skills,
    }..removeWhere((key, value) => value == null); // Remove null values
  }
}
