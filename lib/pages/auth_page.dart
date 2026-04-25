import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'welcome_page.dart'; // ✅ 1. เปลี่ยนมา import หน้านี้แทน login_page.dart
import 'main_scaffold.dart';

class AuthPage extends StatelessWidget {
  const AuthPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          // ถ้า Login แล้ว -> ไปหน้าหลัก (MainScaffold)
          if (snapshot.hasData) {
            return MainScaffold(studentId: snapshot.data!.uid);
          } 
          // ถ้ายังไม่ Login -> ให้ไปหน้าแรกสุดของ Flow (WelcomePage)
          else {
            return const WelcomePage(); // ✅ 2. แก้ตรงนี้ครับ จาก LoginPage() เป็น WelcomePage()
          }
        },
      ),
    );
  }
}