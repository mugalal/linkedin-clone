// lib/models/follower.dart

class Follower {
  final String id;
  final String name;
  final String avatarUrl;

  Follower({required this.id, required this.name, required this.avatarUrl});

  factory Follower.fromJson(Map<String, dynamic> json) {
    return Follower(
      id: json['id'],
      name: json['name'],
      avatarUrl: json['avatarUrl'] ?? '',
    );
  }
  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'avatarUrl': avatarUrl};
  }
}
