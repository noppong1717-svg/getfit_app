import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'main_scaffold.dart';

class LoginPage extends StatefulWidget {
  final double? pendingWeight;
  final double? pendingHeight;
  final int? pendingAge;
  final String? pendingGender;
  final double? pendingTargetCalories;
  
  // ✅ เพิ่มตัวแปรรับค่าสัดส่วน
  final double? pendingWaist;
  final double? pendingNeck;
  final double? pendingHip;

  const LoginPage({
    super.key,
    this.pendingWeight,
    this.pendingHeight,
    this.pendingAge,
    this.pendingGender,
    this.pendingTargetCalories,
    this.pendingWaist,
    this.pendingNeck,
    this.pendingHip,
  });

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  // ฟังก์ชันช่วยบันทึกข้อมูลลง Firestore (กล่อง students)
  Future<void> _saveUserData(User user) async {
    // 1. สร้างชื่อจาก Email (เช่น nopgook@gmail.com -> Nopgook)
    String rawName = _emailController.text.split('@')[0];
    String displayName = rawName.isNotEmpty 
        ? rawName[0].toUpperCase() + rawName.substring(1) 
        : "Student";

    // 2. ข้อมูลที่จะบันทึก
    final dataToSave = {
      'uid': user.uid,
      'name': displayName,
      'email': user.email,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    // 3. ถ้ามีข้อมูลสุขภาพจากหน้า Result ให้เติมเข้าไปด้วย
    if (widget.pendingWeight != null) {
      dataToSave.addAll({
        'weight': widget.pendingWeight!,
        'height': widget.pendingHeight!,
        'age': widget.pendingAge!,
        'gender': widget.pendingGender!,
        'targetCalories': widget.pendingTargetCalories!,
        // ✅ บันทึกค่าสัดส่วนใหม่ลง Firestore
        'waist': widget.pendingWaist ?? 0,
        'neck': widget.pendingNeck ?? 0,
        'hip': widget.pendingHip ?? 0,
      });
    }

    // 4. บันทึกลง collection 'students'
    await FirebaseFirestore.instance
        .collection('students')
        .doc(user.uid)
        .set(dataToSave, SetOptions(merge: true));
  }

  Future<void> _handleAuth() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("กรุณากรอกอีเมลและรหัสผ่าน")));
      return;
    }

    setState(() => _isLoading = true);
    
    try {
      UserCredential userCredential;
      
      try {
        // 1. ลอง Login ก่อน
        userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );
      } on FirebaseAuthException catch (e) {
        // 2. ถ้ายังไม่มีบัญชี (user-not-found) -> ให้สมัครสมาชิกเลย
        if (e.code == 'user-not-found') {
          userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
            email: _emailController.text.trim(),
            password: _passwordController.text.trim(),
          );
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("สร้างบัญชีใหม่สำเร็จ! กำลังเข้าสู่ระบบ..."), backgroundColor: Colors.green));
          }
        } else {
          rethrow;
        }
      }

      // 3. เมื่อได้ User มาแล้ว -> บันทึกข้อมูล
      if (userCredential.user != null) {
        await _saveUserData(userCredential.user!);
        
        // 4. ไปหน้าหลัก
        if (mounted) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (context) => MainScaffold(studentId: userCredential.user!.uid),
            ),
            (route) => false,
          );
        }
      }
      
    } on FirebaseAuthException catch (e) {
      String msg = "เกิดข้อผิดพลาด: ${e.code}";
      if (e.code == 'wrong-password') msg = "รหัสผ่านไม่ถูกต้อง";
      if (e.code == 'email-already-in-use') msg = "อีเมลนี้มีผู้ใช้งานแล้ว";
      if (e.code == 'invalid-email') msg = "รูปแบบอีเมลไม่ถูกต้อง";
      if (e.code == 'weak-password') msg = "รหัสผ่านต้องมีความยาว 6 ตัวขึ้นไป";

      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = const Color(0xFF5B4BFF);
    final secondaryColor = const Color(0xFF9D8FFF);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FA),
      body: Stack(
        children: [
          Container(
            height: 300,
            decoration: BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [primaryColor, secondaryColor]),
              borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(40), bottomRight: Radius.circular(40)),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IconButton(icon: const Icon(Icons.arrow_back_ios, color: Colors.white), onPressed: () => Navigator.pop(context)),
                    const SizedBox(height: 20),
                    const Text("Welcome Back!", style: TextStyle(fontSize: 18, color: Colors.white70, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    const Text("Student Login", style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1)),
                    const SizedBox(height: 40),
                    Container(
                      padding: const EdgeInsets.all(30),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 10))]),
                      child: Column(
                        children: [
                          _buildTextField(controller: _emailController, label: "Email", icon: Icons.email_outlined),
                          const SizedBox(height: 20),
                          _buildTextField(controller: _passwordController, label: "Password", icon: Icons.lock_outline, isPassword: true),
                          const SizedBox(height: 30),
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: Container(
                              decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), gradient: LinearGradient(colors: [primaryColor, secondaryColor]), boxShadow: [BoxShadow(color: primaryColor.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 6))]),
                              child: ElevatedButton(
                                onPressed: _isLoading ? null : _handleAuth,
                                style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                                child: _isLoading 
                                  ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) 
                                  : Text(widget.pendingWeight != null ? "Login / Register & Save" : "Login", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({required TextEditingController controller, required String label, required IconData icon, bool isPassword = false}) {
    return Container(
      decoration: BoxDecoration(color: const Color(0xFFF5F6FA), borderRadius: BorderRadius.circular(16)),
      child: TextField(
        controller: controller,
        obscureText: isPassword,
        decoration: InputDecoration(labelText: label, labelStyle: TextStyle(color: Colors.grey[500]), prefixIcon: Icon(icon, color: const Color(0xFF5B4BFF).withOpacity(0.5)), border: InputBorder.none, contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16)),
      ),
    );
  }
}