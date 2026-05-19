class CompanyUpdateModel {
  final String id;
  final String companyId;
  final String title;
  final String content;
  final String? mediaUrl;
  final DateTime createdAt;

  CompanyUpdateModel({
    required this.id,
    required this.companyId,
    required this.title,
    required this.content,
    this.mediaUrl,
    required this.createdAt,
  });

  factory CompanyUpdateModel.fromJson(Map<String, dynamic> json) {
    return CompanyUpdateModel(
      id: json['id'] ?? '',
      companyId: json['company_id'] ?? '',
      title: json['title'] ?? '',
      content: json['content'] ?? '',
      mediaUrl: json['media_url'],
      createdAt: DateTime.parse(
        json['created_at'] ?? DateTime.now().toIso8601String(),
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'company_id': companyId,
      'title': title,
      'content': content,
      if (mediaUrl != null) 'media_url': mediaUrl,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
