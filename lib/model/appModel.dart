class JobApplication {
  final String id;
  final String jobId;
  final String applicantId;
  final String applicantName;
  final String applicantEmail;
  final String applicantProfileImage;
  final String coverLetter;
  final String resumeUrl;
  final String status;
  final DateTime applicationDate;

  JobApplication({
    required this.id,
    required this.jobId,
    required this.applicantId,
    required this.applicantName,
    required this.applicantEmail,
    required this.applicantProfileImage,
    required this.coverLetter,
    required this.resumeUrl,
    required this.status,
    required this.applicationDate,
  });

  factory JobApplication.fromJson(Map<String, dynamic> json) {
    return JobApplication(
      id: json['id'],
      jobId: json['jobId'],
      applicantId: json['applicantId'],
      applicantName: json['applicantName'],
      applicantEmail: json['applicantEmail'],
      applicantProfileImage: json['applicantProfileImage'],
      coverLetter: json['coverLetter'],
      resumeUrl: json['resumeUrl'],
      status: json['status'],
      applicationDate: DateTime.parse(json['applicationDate']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'jobId': jobId,
      'applicantId': applicantId,
      'applicantName': applicantName,
      'applicantEmail': applicantEmail,
      'applicantProfileImage': applicantProfileImage,
      'coverLetter': coverLetter,
      'resumeUrl': resumeUrl,
      'status': status,
      'applicationDate': applicationDate.toIso8601String(),
    };
  }
}
