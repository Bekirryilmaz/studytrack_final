class AppUser {
  final String id;
  final String name;
  final String email;
  final String? profilePic;
  final int dailyGoalMin;
  final int weeklyGoalMin;
  final String? department;
  final String? grade;
  final Map<String, int>? subjectGoals; 
  AppUser({
    required this.id,
    required this.name,
    required this.email,
    this.profilePic,
    this.dailyGoalMin = 120,
    this.weeklyGoalMin = 600,
    this.department,
    this.grade,
    this.subjectGoals,
  });

  
  factory AppUser.fromMap(Map<String, dynamic> map, String docId) {
    return AppUser(
      id: docId,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      profilePic: map['profilePic'],
      dailyGoalMin: map['dailyGoalMin'] ?? 120,
      weeklyGoalMin: map['weeklyGoalMin'] ?? 600,
      department: map['department'],
      grade: map['grade'],
      subjectGoals: map['subjectGoals'] != null 
          ? Map<String, int>.from(map['subjectGoals'])
          : null,
    );
  }

  
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'profilePic': profilePic,
      'dailyGoalMin': dailyGoalMin,
      'weeklyGoalMin': weeklyGoalMin,
      'department': department,
      'grade': grade,
      'subjectGoals': subjectGoals,
    };
  }

  AppUser copyWith({
    String? id,
    String? name,
    String? email,
    String? profilePic,
    int? dailyGoalMin,
    int? weeklyGoalMin,
    String? department,
    String? grade,
    Map<String, int>? subjectGoals,
  }) {
    return AppUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      profilePic: profilePic ?? this.profilePic,
      dailyGoalMin: dailyGoalMin ?? this.dailyGoalMin,
      weeklyGoalMin: weeklyGoalMin ?? this.weeklyGoalMin,
      department: department ?? this.department,
      grade: grade ?? this.grade,
      subjectGoals: subjectGoals ?? this.subjectGoals,
    );
  }
}
