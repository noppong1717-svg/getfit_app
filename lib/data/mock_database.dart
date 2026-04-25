// lib/data/mock_database.dart

class MockDatabase {
  // ข้อมูลนักเรียนทั้งหมด (จำลองว่าเป็น Database)
  static List<Map<String, dynamic>> students = [
    {
      'id': 0,
      'name': 'น้องเอ (ลดไขมัน)',
      'status': 'pending', // สถานะเริ่มต้น: ยังไม่ส่ง
      'calories': 0,       // แคลอรี่ที่กินไปวันนี้
      'target': 1500,
      'protein': 0,
      'weight': 65.5,
      'avatar': 0xFFBBDEFB, // สีฟ้า (Blue.shade100)
      'foodLog': [],       // รายการอาหารที่กิน
    },
    {
      'id': 1,
      'name': 'พี่บี (เพิ่มกล้าม)',
      'status': 'submitted', // คนนี้ส่งแล้ว (สมมติ)
      'calories': 2100,
      'target': 2500,
      'protein': 160,
      'weight': 78.2,
      'avatar': 0xFFC8E6C9, // สีเขียว
      'foodLog': [
        {'menu': 'อกไก่ปั่น', 'kcal': 300, 'time': '08:00'},
        {'menu': 'สเต็กเนื้อ', 'kcal': 800, 'time': '12:00'},
      ],
    },
    {
      'id': 2,
      'name': 'คุณซี (รักษาน้ำหนัก)',
      'status': 'pending',
      'calories': 0,
      'target': 1800,
      'protein': 0,
      'weight': 55.0,
      'avatar': 0xFFFFE0B2, // สีส้ม
      'foodLog': [],
    },
  ];

  // ฟังก์ชันสำหรับนักเรียนกดส่งการบ้าน
  static void submitReport(int studentId, int totalCalories, int totalProtein, List<dynamic> foods) {
    // หาตัวนักเรียนคนนั้นในลิสต์
    final index = students.indexWhere((s) => s['id'] == studentId);
    if (index != -1) {
      students[index]['status'] = 'submitted';
      students[index]['calories'] = totalCalories;
      students[index]['protein'] = totalProtein;
      students[index]['foodLog'] = foods;
      print("บันทึกข้อมูลสำเร็จ: ${students[index]['name']} ส่งการบ้านแล้ว!");
    }
  }
}