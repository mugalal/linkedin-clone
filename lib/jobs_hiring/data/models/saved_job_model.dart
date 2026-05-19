class SavedJobModel {
  final String id;
  final String userId;
  final String jobId;
  final DateTime savedAt;

  SavedJobModel({
    required this.id,
    required this.userId,
    required this.jobId,
    required this.savedAt,
  });

  factory SavedJobModel.fromJson(Map<String, dynamic> json) {
    return SavedJobModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      jobId: json['job_id'] as String,
      savedAt: DateTime.parse(json['saved_at'] as String),
    );
  }
}
