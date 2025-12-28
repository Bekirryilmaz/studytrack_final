import 'package:cloud_firestore/cloud_firestore.dart';

class StudySession {
  final String id;
  final String userId;
  final String lessonName;
  final int durationMin;
  final DateTime date;

  StudySession({
    required this.id,
    required this.userId,
    required this.lessonName,
    required this.durationMin,
    required this.date,
  });

  factory StudySession.fromMap(Map<String, dynamic> map, String docId) {
    return StudySession(
      id: docId,
      userId: map['userId'] ?? '',
      lessonName: map['lessonName'] ?? '',
      durationMin: map['durationMin'] ?? 0,
      date: (map['date'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'lessonName': lessonName,
      'durationMin': durationMin,
      'date': Timestamp.fromDate(date),
    };
  }
}
