import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/app_user.dart';
import '../models/study_session.dart';
import '../models/post.dart';

class DatabaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<AppUser?> getUser(String userId) async {
    try {
      DocumentSnapshot doc =
          await _firestore.collection('users').doc(userId).get();

      if (doc.exists) {
        return AppUser.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }
      return null;
    } catch (e) {
      print('Kullanıcı getirme hatası: $e');
      return null;
    }
  }

  Future<String?> updateUser(String userId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('users').doc(userId).update(data);
      return null;
    } catch (e) {
      return 'Güncelleme hatası: $e';
    }
  }

  Future<String?> updateDailyGoal(String userId, int goalMin) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'dailyGoalMin': goalMin,
      });
      return null;
    } catch (e) {
      return 'Hedef güncelleme hatası: $e';
    }
  }

  Future<String?> saveStudySession(StudySession session) async {
    try {
      await _firestore.collection('study_sessions').add(session.toMap());
      print(
          'Oturum kaydedildi: ${session.lessonName} - ${session.durationMin} dk');
      return null;
    } catch (e) {
      print('Oturum kaydetme hatası: $e');
      return 'Oturum kaydedilemedi: $e';
    }
  }

  Future<int> getTodayStudyMinutes(String userId) async {
    try {
      DateTime now = DateTime.now();
      DateTime startOfDay = DateTime(now.year, now.month, now.day);

      QuerySnapshot snapshot = await _firestore
          .collection('study_sessions')
          .where('userId', isEqualTo: userId)
          .get();

      int totalMinutes = 0;
      for (var doc in snapshot.docs) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        DateTime sessionDate = (data['date'] as Timestamp).toDate();

        if (sessionDate.isAfter(startOfDay) ||
            (sessionDate.year == startOfDay.year &&
                sessionDate.month == startOfDay.month &&
                sessionDate.day == startOfDay.day)) {
          totalMinutes += data['durationMin'] as int;
        }
      }

      return totalMinutes;
    } catch (e) {
      print('Bugünün çalışma süresi hatası: $e');
      return 0;
    }
  }

  Future<List<StudySession>> getLast7DaysSessions(String userId) async {
    try {
      DateTime now = DateTime.now();
      DateTime startDate = DateTime(now.year, now.month, now.day)
          .subtract(const Duration(days: 6));

      QuerySnapshot snapshot = await _firestore
          .collection('study_sessions')
          .where('userId', isEqualTo: userId)
          .get();

      List<StudySession> sessions = [];
      for (var doc in snapshot.docs) {
        StudySession session =
            StudySession.fromMap(doc.data() as Map<String, dynamic>, doc.id);

        if (session.date.isAfter(startDate) ||
            (session.date.year == startDate.year &&
                session.date.month == startDate.month &&
                session.date.day == startDate.day)) {
          sessions.add(session);
        }
      }

      sessions.sort((a, b) => b.date.compareTo(a.date));

      print('Bulunan oturum sayısı: ${sessions.length}');
      return sessions;
    } catch (e) {
      print('Son 7 gün verisi hatası: $e');
      return [];
    }
  }

  Future<Map<String, int>> getLast7DaysTotal(String userId) async {
    try {
      List<StudySession> sessions = await getLast7DaysSessions(userId);
      Map<String, int> dailyTotals = {};

      Map<int, String> dayNames = {
        1: 'Pzt',
        2: 'Sal',
        3: 'Çar',
        4: 'Per',
        5: 'Cum',
        6: 'Cmt',
        7: 'Paz',
      };

      Map<String, String> dateKeyMap = {};
      for (int i = 6; i >= 0; i--) {
        DateTime date = DateTime.now().subtract(Duration(days: i));
        String dayName = dayNames[date.weekday]!;
        String displayKey = '$dayName\n${date.day}/${date.month}';
        String dateKey = '${date.year}-${date.month}-${date.day}';
        dailyTotals[displayKey] = 0;
        dateKeyMap[dateKey] = displayKey;
      }

      for (var session in sessions) {
        DateTime sessionDate = session.date;
        String dateKey =
            '${sessionDate.year}-${sessionDate.month}-${sessionDate.day}';

        if (dateKeyMap.containsKey(dateKey)) {
          String displayKey = dateKeyMap[dateKey]!;
          dailyTotals[displayKey] =
              dailyTotals[displayKey]! + session.durationMin;
        }
      }

      print('Günlük toplamlar: $dailyTotals');
      return dailyTotals;
    } catch (e) {
      print('Günlük toplam hatası: $e');
      return {};
    }
  }

  Stream<List<Post>> getPosts() {
    return _firestore
        .collection('posts')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Post.fromMap(doc.data(), doc.id))
            .toList());
  }

  Future<String?> addPost(Post post) async {
    try {
      await _firestore.collection('posts').add(post.toMap());
      return null;
    } catch (e) {
      return 'Post eklenemedi: $e';
    }
  }

  Future<String?> deletePost(String postId) async {
    try {
      await _firestore.collection('posts').doc(postId).delete();
      return null;
    } catch (e) {
      return 'Post silinemedi: $e';
    }
  }
}
