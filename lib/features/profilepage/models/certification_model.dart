class CertificationModel {
  final String? id;
  final String name;
  final String issuedBy; // Changed from "issuingOrganization" to "issuedBy"
  final DateTime issueDate;
  final DateTime? expirationDate;

  CertificationModel({
    this.id,
    required this.name,
    required this.issuedBy,
    required this.issueDate,
    this.expirationDate,
  });

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'issuedBy': issuedBy, // Updated to match API
      'issueDate': issueDate.toIso8601String(),
      if (expirationDate != null)
        'expirationDate': expirationDate!.toIso8601String(),
    };
  }

  factory CertificationModel.fromJson(Map<String, dynamic> json) {
    return CertificationModel(
      id: json['id'],
      name: json['name'],
      issuedBy: json['issuedBy'], // Updated to match API
      issueDate: DateTime.parse(json['issueDate']),
      expirationDate:
          json['expirationDate'] != null
              ? DateTime.parse(json['expirationDate'])
              : null,
    );
  }
}
