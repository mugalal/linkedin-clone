import 'package:equatable/equatable.dart';

class Folder extends Equatable {
  final String id;
  final String name;
  final int unreadCount;

  const Folder({required this.id, required this.name, this.unreadCount = 0});

  factory Folder.fromJson(Map<String, dynamic> json) {
    return Folder(
      id: json['id'] as String,
      name: json['name'] as String,
      unreadCount: json['unreadCount'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'unreadCount': unreadCount};
  }

  Folder copyWith({String? id, String? name, int? unreadCount}) {
    return Folder(
      id: id ?? this.id,
      name: name ?? this.name,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }

  @override
  List<Object?> get props => [id, name, unreadCount];
}
