class ApplicationModel {
  final String id;
  final String jobId;
  final String applicantId;
  final String status;
  final DateTime appliedAt;
  final String resumeUrl;
  final String? coverLetter;
  final String? applicantName;

  ApplicationModel({
    required this.id,
    required this.jobId,
    required this.applicantId,
    required this.status,
    required this.appliedAt,
    required this.resumeUrl,
    this.coverLetter,
    this.applicantName,
  });

  factory ApplicationModel.fromJson(Map<String, dynamic> json) {
    return ApplicationModel(
      id: json['id'],
      jobId: json['job_id'],
      applicantId: json['applicant_id'],
      status: json['status'],
      appliedAt: DateTime.parse(json['applied_at']),
      resumeUrl: json['resume_url'],
      coverLetter: json['cover_letter'],
      applicantName: json['applicantName'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'job_id': jobId,
      'applicant_id': applicantId,
      'status': status,
      'applied_at': appliedAt.toIso8601String(),
      'resume_url': resumeUrl,
      'cover_letter': coverLetter,
      'applicantName': applicantName,
    };
  }
}
