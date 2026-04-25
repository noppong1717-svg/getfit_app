// lib/services/auth_service.dart
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  // ตัวจัดการหลักของ Firebase Auth
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // 📥 1. ฟังก์ชันล็อกอิน (Sign In)
  static Future<User?> signIn(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential.user; // ถ้าสำเร็จ ส่งข้อมูล User กลับไป
    } on FirebaseAuthException catch (e) {
      // ถ้ามี Error (เช่น รหัสผิด, ไม่มีอีเมลนี้) ให้โยน Error ออกไปบอกหน้าจอ
      throw e.message ?? "Login failed";
    }
  }

  // 📝 2. ฟังก์ชันสมัครสมาชิก (Sign Up)
  static Future<User?> signUp(String email, String password) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential.user;
    } on FirebaseAuthException catch (e) {
      throw e.message ?? "Registration failed";
    }
  }

  // 🚪 3. ฟังก์ชันออกจากระบบ (Sign Out)
  static Future<void> signOut() async {
    await _auth.signOut();
  }

  // 🔍 4. เช็คว่าตอนนี้ใครล็อกอินอยู่
  static User? get currentUser => _auth.currentUser;
}