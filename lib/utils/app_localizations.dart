import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'; // เพิ่มบรรทัดนี้เพื่อให้ SynchronousFuture ทำงานได้

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  // ✅ เพิ่มบรรทัดนี้ครับ (ที่ขาดไป) เพื่อให้ main.dart เรียกใช้ได้
  static const LocalizationsDelegate<AppLocalizations> delegate = AppLocalizationsDelegate();

  // 🔥 พจนานุกรมคำศัพท์
  static final Map<String, Map<String, String>> _localizedValues = {
    'en': {
      // --- Landing Page ---
      'welcome': 'Welcome to Getfit',
      'choose_role': 'Choose your role to continue',
      'student_btn': 'I am a Student',
      'student_desc': 'Start your journey & track progress',
      'coach_btn': 'I am a Coach',
      'coach_desc': 'Login to manage students',

      // --- Intro Page (Quiz) ---
      'tell_us': 'Tell us about you',
      'gender': 'Gender',
      'male': 'Male',
      'female': 'Female',
      'weight': 'Weight (kg)',
      'height': 'Height (cm)',
      'age': 'Age (years)',
      'next': 'Next',
      'calculate': 'Calculate Plan',
      'fill_error': 'Please fill in all information',

      // --- Result Page ---
      'analysis': 'Your Analysis',
      'bmi_score': 'BMI Score',
      'daily_target': 'Daily Target',
      'ai_insight': 'AI Coach Insight',
      'login_save': 'Login to Save Result 🔒',
      'private_only': 'For Private Program Customers Only',

      // --- Login Page ---
      'student_login': 'Student Login',
      'email': 'Email',
      'password': 'Password',
      'login_btn': 'Login & Save',
      'contact_coach': 'Contact your coach to activate account',
      'no_account': 'No account yet?',
      'coach_login_title': 'Coach Access',
      'enter_dashboard': 'Enter Dashboard',

      // --- Dashboard ---
      'todays_plan': "Today's Plan",
      'dashboard': 'Dashboard',
      'send_report': 'Send Daily Report',
      'send_desc': 'Submit to coach',
      'submit': 'Submit',
      'cal_macros': 'Calories & Macros',
      'edit_targets': 'Edit Targets',
      'kcal_left': 'kcal left',
      'carbs': 'Carbs',
      'protein': 'Protein',
      'fat': 'Fat',
      'water': 'Water Intake',
      'glasses': 'Glasses',
      'meals': 'Meals',
      'breakfast': 'Breakfast',
      'lunch': 'Lunch',
      'dinner': 'Dinner',
      'snack': 'Snack',
      'no_food': 'No food added yet',

      // --- Food Logging ---
      'search_food': 'Search for food...',
      'recent': 'Recent',
      'favorites': 'Favorites',
      'all': 'All',
      'thai': 'Thai',
      'healthy': 'Healthy',
      'drinks': 'Drinks',
      'add': 'Add',

      // --- Tracking ---
      'progress': 'Progress',
      'weight_tracker': 'Weight Tracker',
      'current_weight': 'Current Weight',
      'history': 'History',
      'update_weight': 'Update Weight',
      'notify_coach': 'Notify Coach (Send Report)',
      'cancel': 'Cancel',
      'update': 'Update',
      'save': 'Save',

      // --- Profile ---
      'body_stats': 'Body Stats',
      'nutrition_targets': 'Nutrition Targets',
      'total_cal': 'Total Calories',
      'logout': 'Log Out',
      'logout_confirm': 'Are you sure you want to log out?',
      'edit': 'Edit',

      // --- Onboarding ---
      'onboard_title_1': 'AI Personal Coach',
      'onboard_desc_1': 'Get personalized nutrition and workout plans tailored just for you.',
      'onboard_title_2': 'Track Calories',
      'onboard_desc_2': 'Easily log your meals and track your daily calorie intake.',
      'onboard_title_3': 'Real-time Feedback',
      'onboard_desc_3': 'Send reports to your coach and get feedback instantly.',
      'get_started': 'Get Started',
      'skip': 'Skip',
    },
    'th': {
      // --- Landing Page ---
      'welcome': 'ยินดีต้อนรับสู่ Getfit',
      'choose_role': 'เลือกสถานะของคุณเพื่อดำเนินการต่อ',
      'student_btn': 'ฉันเป็นนักเรียน',
      'student_desc': 'เริ่มเข้าคอร์สและติดตามผล',
      'coach_btn': 'ฉันเป็นโค้ช',
      'coach_desc': 'เข้าสู่ระบบเพื่อดูแลนักเรียน',

      // --- Intro Page (Quiz) ---
      'tell_us': 'ข้อมูลของคุณ',
      'gender': 'เพศ',
      'male': 'ชาย',
      'female': 'หญิง',
      'weight': 'น้ำหนัก (กก.)',
      'height': 'ส่วนสูง (ซม.)',
      'age': 'อายุ (ปี)',
      'next': 'ถัดไป',
      'calculate': 'คำนวณแผนการลด',
      'fill_error': 'กรุณากรอกข้อมูลให้ครบ',

      // --- Result Page ---
      'analysis': 'ผลวิเคราะห์ร่างกาย',
      'bmi_score': 'ค่า BMI ของคุณ',
      'daily_target': 'เป้าหมายต่อวัน',
      'ai_insight': 'คำแนะนำจาก AI Coach',
      'login_save': 'เข้าสู่ระบบเพื่อบันทึกผล 🔒',
      'private_only': 'สำหรับลูกค้า Private Program เท่านั้น',

      // --- Login Page ---
      'student_login': 'เข้าสู่ระบบนักเรียน',
      'email': 'อีเมล',
      'password': 'รหัสผ่าน',
      'login_btn': 'เข้าสู่ระบบ & บันทึก',
      'contact_coach': 'ติดต่อโค้ชเพื่อเปิดบัญชี',
      'no_account': 'ยังไม่มีบัญชี?',
      'coach_login_title': 'เข้าสู่ระบบโค้ช',
      'enter_dashboard': 'เข้าสู่แดชบอร์ด',

      // --- Dashboard ---
      'todays_plan': "แผนวันนี้",
      'dashboard': 'แดชบอร์ด',
      'send_report': 'ส่งการบ้าน',
      'send_desc': 'ส่งให้โค้ชตรวจ',
      'submit': 'ส่งเลย',
      'cal_macros': 'แคลอรี่ & สารอาหาร',
      'edit_targets': 'แก้ไขเป้าหมาย',
      'kcal_left': 'เหลืออีก (kcal)',
      'carbs': 'คาร์บ',
      'protein': 'โปรตีน',
      'fat': 'ไขมัน',
      'water': 'ดื่มน้ำ',
      'glasses': 'แก้ว',
      'meals': 'มื้ออาหาร',
      'breakfast': 'มื้อเช้า',
      'lunch': 'มื้อเที่ยง',
      'dinner': 'มื้อเย็น',
      'snack': 'ของว่าง',
      'no_food': 'ยังไม่ได้บันทึกอาหาร',

      // --- Tracking ---
      'progress': 'ความคืบหน้า',
      'weight_tracker': 'ติดตามน้ำหนัก',
      'current_weight': 'น้ำหนักปัจจุบัน',
      'history': 'ประวัติย้อนหลัง',
      'update_weight': 'อัปเดตน้ำหนัก',
      'notify_coach': 'แจ้งเตือนโค้ช (ส่งรายงาน)',
      'cancel': 'ยกเลิก',
      'update': 'อัปเดต',
      'save': 'บันทึก',

      // --- Profile ---
      'body_stats': 'สัดส่วนร่างกาย',
      'nutrition_targets': 'เป้าหมายโภชนาการ',
      'total_cal': 'แคลอรี่รวม',
      'logout': 'ออกจากระบบ',
      'logout_confirm': 'คุณต้องการออกจากระบบใช่ไหม?',
      'edit': 'แก้ไข',

      // --- Onboarding ---
      'onboard_title_1': 'AI โค้ชส่วนตัว',
      'onboard_desc_1': 'รับแผนโภชนาการและการออกกำลังกายที่ออกแบบมาเพื่อคุณโดยเฉพาะ',
      'onboard_title_2': 'ติดตามแคลอรี่',
      'onboard_desc_2': 'บันทึกอาหารและตรวจสอบแคลอรี่ที่คุณได้รับในแต่ละวันได้ง่ายๆ',
      'onboard_title_3': 'รับคำแนะนำทันที',
      'onboard_desc_3': 'ส่งรายงานให้โค้ชของคุณและรับคำแนะนำกลับมาได้อย่างรวดเร็ว',
      'get_started': 'เริ่มต้นใช้งาน',
      'skip': 'ข้าม',

      // --- Food Logging ---
      'search_food': 'ค้นหาเมนูอาหาร...',
      'recent': 'ล่าสุด',
      'favorites': 'รายการโปรด',
      'all': 'ทั้งหมด',
      'thai': 'อาหารไทย',
      'healthy': 'อาหารคลีน',
      'drinks': 'เครื่องดื่ม',
      'add': 'เพิ่ม',
    },
  };

  String get(String key) {
    return _localizedValues[locale.languageCode]?[key] ?? key;
  }
}

// Delegate
class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['en', 'th'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(AppLocalizations(locale));
  }

  @override
  bool shouldReload(AppLocalizationsDelegate old) => false;
}