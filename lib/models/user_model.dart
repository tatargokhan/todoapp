class UserModel {
  final String name;
  final DateTime lastAccessed;

  UserModel({
    required this.name,
    required this.lastAccessed,
  });

  UserModel copyWith({
    String? name,
    DateTime? lastAccessed,
  }) {
    return UserModel(
      name: name ?? this.name,
      lastAccessed: lastAccessed ?? this.lastAccessed,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'lastAccessed': lastAccessed.toIso8601String(),
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      name: json['name'] as String,
      lastAccessed: DateTime.parse(json['lastAccessed'] as String),
    );
  }
}