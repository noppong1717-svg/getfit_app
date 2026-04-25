// lib/utils/calculator.dart
import 'dart:math';

class HealthCalculator {
  
  // --- 1. Basic Stats ---

  static double bmi(double weight, double heightCm) {
    final heightM = heightCm / 100;
    return weight / (heightM * heightM);
  }

  static double bmr({
    required String gender,
    required double weight,
    required double height,
    required int age,
  }) {
    if (gender.toLowerCase() == 'male') {
      return 10 * weight + 6.25 * height - 5 * age + 5;
    } else {
      return 10 * weight + 6.25 * height - 5 * age - 161;
    }
  }

  static double tdee(double bmr) {
    return bmr * 1.375; // ค่าเฉลี่ย Activity ปานกลาง
  }

  static double fatLossCalories(double tdee) {
    return tdee - 500; // ลด 500 kcal เพื่อลดน้ำหนัก
  }

  // --- 2. 🔥 Advanced Body Composition (US Navy Method) ---

  static double calculateBodyFat({
    required String gender,
    required double waist, // รอบเอว (cm)
    required double neck,  // รอบคอ (cm)
    required double height,
    double hip = 0, // สะโพก (cm) - ใช้เฉพาะผู้หญิง
  }) {
    // ถ้ายังไม่กรอกสัดส่วน ให้ return 0
    if (waist == 0 || neck == 0 || height == 0) return 0.0;

    if (gender.toLowerCase() == 'male') {
      // สูตรผู้ชาย: 495 / (1.0324 - 0.19077(log(waist-neck)) + 0.15456(log(height))) - 450
      return 495 / (1.0324 - 0.19077 * (log(waist - neck) / ln10) + 0.15456 * (log(height) / ln10)) - 450;
    } else {
      // สูตรผู้หญิง: ต้องใช้สะโพกด้วย
      if (hip == 0) return 0.0;
      return 495 / (1.29579 - 0.35004 * (log(waist + hip - neck) / ln10) + 0.22100 * (log(height) / ln10)) - 450;
    }
  }

  // 💪 คำนวณมวลกล้ามเนื้อ (LBM - Lean Body Mass)
  static double calculateLBM(double weight, double bodyFatPercentage) {
    if (bodyFatPercentage <= 0) return 0.0;
    // น้ำหนักตัว - น้ำหนักไขมัน = น้ำหนักกล้ามเนื้อ+กระดูก+น้ำ
    return weight * (1 - (bodyFatPercentage / 100));
  }

  // 🧬 คำนวณอายุเซลล์ (Metabolic Age)
  static int calculateMetabolicAge(double bmr, int realAge) {
    // สูตรประมาณการ: ถ้า BMR สูงกว่ามาตรฐานคนทั่วไปในวัยเดียวกัน = อายุเซลล์เด็กกว่า
    double standardBMR = 1500; 
    // ปรับ Logic ให้ดูสมจริงขึ้น
    if (bmr > standardBMR) {
      // ยิ่งเผาผลาญดี อายุยิ่งลด (ลดได้สูงสุด 15 ปีจากอายุจริง)
      int ageDiff = ((bmr - standardBMR) / 50).round();
      return max(18, realAge - ageDiff);
    } else {
      // เผาผลาญแย่ อายุเพิ่ม
      int ageDiff = ((standardBMR - bmr) / 50).round();
      return realAge + ageDiff;
    }
  }

  // --- 3. 🥗 Nutrition Breakdown (Macros) ---
  
  // คืนค่าเป็น Map {protein, carbs, fat} หน่วยเป็นกรัม (g)
  // สูตร: Protein 30%, Carbs 40%, Fat 30% (Standard Diet)
  static Map<String, int> calculateMacros(double targetCalories) {
    return {
      "protein": ((targetCalories * 0.30) / 4).round(), // 1g Protein = 4 kcal
      "carbs": ((targetCalories * 0.40) / 4).round(),   // 1g Carb = 4 kcal
      "fat": ((targetCalories * 0.30) / 9).round(),     // 1g Fat = 9 kcal
    };
  }

  // --- 4. AI Analysis ---
  static String aiAnalysis({required double bmi, required double targetCalories}) {
    if (bmi < 18.5) {
      return 'น้ำหนักค่อนข้างต่ำ แนะนำเพิ่มโปรตีนและเวทเทรนนิ่งเพื่อสร้างกล้ามเนื้อ';
    } else if (bmi < 23) {
      return 'รูปร่างสมส่วน! คุมอาหารตามเป้าหมาย ${targetCalories.toStringAsFixed(0)} kcal และออกกำลังกายสม่ำเสมอ';
    } else if (bmi < 25) {
      return 'เริ่มมีไขมันสะสมเล็กน้อย แนะนำลดของหวาน/มัน และเพิ่มการเดินวันละ 30 นาที';
    } else {
      return 'แนะนำเข้าโปรแกรมลดไขมันจริงจัง เน้นทานโปรตีนสูงและทำ IF เพื่อผลลัพธ์ที่ดีที่สุด';
    }
  }
}