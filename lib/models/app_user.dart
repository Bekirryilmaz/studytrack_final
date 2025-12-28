class AppUser {
  final String id;
  final String name;
  final String email;
  final String? profilePic;
  final int dailyGoalMin;

  AppUser({
    required this.id,
    required this.name,
    required this.email,
    this.profilePic,
    this.dailyGoalMin = 120,
  });

  
  factory AppUser.fromMap(Map<String, dynamic> map, String docId) {
    return AppUser(
      id: docId,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      profilePic: map['profilePic'],
      dailyGoalMin: map['dailyGoalMin'] ?? 120,
    );
  }

  
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'profilePic': profilePic,
      'dailyGoalMin': dailyGoalMin,
    };
  }

  AppUser copyWith({
    String? id,
    String? name,
    String? email,
    String? profilePic,
    int? dailyGoalMin,
  }) {
    return AppUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      profilePic: profilePic ?? this.profilePic,
      dailyGoalMin: dailyGoalMin ?? this.dailyGoalMin,
    );
  }
}
