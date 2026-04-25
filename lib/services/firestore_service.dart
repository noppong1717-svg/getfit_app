import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ----------------------------------------------------------------------
  // 👤 User Profile Management
  // ----------------------------------------------------------------------

  // บันทึกข้อมูลส่วนตัวนักเรียน
  static Future<void> saveStudentProfile({
    required String uid,
    required String name,
    required int age,
    required String gender,
    required double weight,
    required double height,
    required String goal,
    required String activityLevel,
    required int targetCalories,
  }) async {
    await _db.collection('students').doc(uid).set({
      'name': name,
      'age': age,
      'gender': gender,
      'weight': weight,
      'height': height,
      'goal': goal,
      'activityLevel': activityLevel,
      'targetCalories': targetCalories,
      'role': 'student',
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // ดึงข้อมูลโปรไฟล์นักเรียน
  static Future<Map<String, dynamic>?> getStudentProfile(String uid) async {
    try {
      DocumentSnapshot doc = await _db.collection('students').doc(uid).get();
      if (doc.exists) {
        return doc.data() as Map<String, dynamic>;
      }
    } catch (e) {
      print("Error getting profile: $e");
    }
    return null;
  }

  // ----------------------------------------------------------------------
  // ⚖️ Weight Tracking
  // ----------------------------------------------------------------------

  // เพิ่มประวัติน้ำหนัก
  static Future<void> addWeightRecord(String uid, double weight) async {
    final today = DateTime.now();
    final dateStr = "${today.year}-${today.month}-${today.day}";

    // 1. อัปเดตน้ำหนักปัจจุบันใน Profile
    await _db.collection('students').doc(uid).update({'weight': weight});

    // 2. เก็บลง History
    await _db
        .collection('students')
        .doc(uid)
        .collection('weight_history')
        .doc(dateStr)
        .set({
      'weight': weight,
      'date': Timestamp.now(),
    });
  }

  // ดึงประวัติน้ำหนักทั้งหมด
  static Future<List<Map<String, dynamic>>> getWeightHistory(String uid) async {
    try {
      QuerySnapshot snapshot = await _db
          .collection('students')
          .doc(uid)
          .collection('weight_history')
          .orderBy('date', descending: true)
          .limit(30)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return {
          'weight': (data['weight'] as num).toDouble(),
          'date': (data['date'] as Timestamp).toDate(),
        };
      }).toList();
    } catch (e) {
      print("Error getting weight history: $e");
      return [];
    }
  }

  // ----------------------------------------------------------------------
  // 📝 Daily Report & Coach Interaction (แก้ไขแล้ว! ✅)
  // ----------------------------------------------------------------------

  // ส่งรายงานประจำวันหาโค้ช (Student Use)
  static Future<void> submitReport({
    required String uid,
    required String name,
    required int calories,
    required int protein,
    required double weight,
    required List<Map<String, dynamic>> foodLog,
  }) async {
    await _db.collection('daily_reports').add({
      'studentId': uid,
      // ✅ แก้ที่ 1: ใช้คีย์ 'name' เพื่อให้ Dashboard อ่านเจอ
      'name': name, 
      // ✅ แก้ที่ 2: ใช้คีย์ 'timestamp' เพื่อให้ Dashboard อ่านเวลาเจอ
      'timestamp': FieldValue.serverTimestamp(), 
      'calories': calories,
      'protein': protein,
      'weight': weight,
      'foodLog': foodLog,
      'status': 'pending',
    });
  }

  // Stream ดึงรายการรายงานทั้งหมด (Coach Use)
  static Stream<QuerySnapshot> getReportsStream() {
    return _db
        .collection('daily_reports')
        .orderBy('timestamp', descending: true) // เรียงตาม timestamp ล่าสุด
        .snapshots();
  }

  // ส่ง Feedback กลับไปให้นักเรียน (Coach Use)
  static Future<void> sendFeedback(String reportId, String message, String studentUid) async {
    // 1. อัปเดตสถานะ Report เป็น 'reviewed' และใส่ feedback
    await _db.collection('daily_reports').doc(reportId).update({
      'status': 'reviewed',
      'feedback': message,
      'reviewedAt': FieldValue.serverTimestamp(),
    });

    // 2. ส่ง Notification ให้นักเรียน
    await _db.collection('students').doc(studentUid).collection('notifications').add({
      'title': 'Coach replied to your report 💬',
      'message': message,
      'timestamp': FieldValue.serverTimestamp(),
      'isRead': false,
      'type': 'feedback',
      'relatedReportId': reportId,
    });
  }

  // ----------------------------------------------------------------------
  // 🔔 Notifications
  // ----------------------------------------------------------------------

  // Stream สำหรับดึงแจ้งเตือนแบบ Real-time
  static Stream<QuerySnapshot> getUserNotifications(String uid) {
    return _db
        .collection('students')
        .doc(uid)
        .collection('notifications')
        .orderBy('timestamp', descending: true)
        .limit(20)
        .snapshots();
  }

  // ทำเครื่องหมายว่าอ่านแล้ว
  static Future<void> markNotificationAsRead(String uid, String notiId) async {
    await _db
        .collection('students')
        .doc(uid)
        .collection('notifications')
        .doc(notiId)
        .update({'isRead': true});
  }

  // ----------------------------------------------------------------------
  // 📊 Analytics
  // ----------------------------------------------------------------------

  // ดึงข้อมูลโภชนาการย้อนหลัง 7 วัน
  static Future<List<Map<String, dynamic>>> getWeeklyNutritionData(String uid) async {
    List<Map<String, dynamic>> history = [];
    DateTime now = DateTime.now();

    for (int i = 6; i >= 0; i--) {
      DateTime date = now.subtract(Duration(days: i));
      String dateStr = "${date.year}-${date.month}-${date.day}";

      try {
        DocumentSnapshot doc = await _db
            .collection('students')
            .doc(uid)
            .collection('daily_logs')
            .doc(dateStr)
            .get();

        if (doc.exists && doc.data() != null) {
          Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
          
          int totalCal = 0;
          int totalProtein = 0;
          int totalCarbs = 0;
          int totalFat = 0;

          void addNutrients(List<dynamic>? meals) {
            if (meals == null) return;
            for (var m in meals) {
              totalCal += (m['calories'] as num).toInt();
              totalProtein += (m['protein'] as num).toInt();
              totalCarbs += (m['carbs'] as num).toInt();
              totalFat += (m['fat'] as num).toInt();
            }
          }

          addNutrients(data['breakfast']);
          addNutrients(data['lunch']);
          addNutrients(data['dinner']);
          addNutrients(data['snack']);

          history.add({
            'day': _getDayName(date.weekday),
            'date': date,
            'calories': totalCal,
            'protein': totalProtein,
            'carbs': totalCarbs,
            'fat': totalFat,
          });
        } else {
          history.add({
            'day': _getDayName(date.weekday),
            'date': date,
            'calories': 0,
            'protein': 0,
            'carbs': 0,
            'fat': 0,
          });
        }
      } catch (e) {
        print("Error fetching day $dateStr: $e");
      }
    }
    return history;
  }

  static String _getDayName(int weekday) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[weekday - 1];
  }
}