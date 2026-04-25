import 'package:flutter/material.dart';
import '../utils/app_localizations.dart';
import 'onboarding_page.dart';
import 'login_page.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final tr = AppLocalizations.of(context);
    
    // ✅ กำหนดสีธีมหลัก (สีม่วง) ให้เหมือนหน้าอื่นๆ
    const Color primaryColor = Color(0xFF5B4BFF); 
    const Color secondaryColor = Color(0xFF8B7FFF); // สีม่วงอ่อนสำหรับ Gradient

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(flex: 1), 

              // --------------------------------------------------
              // 🔹 ส่วนโลโก้ (แบบเดิม)
              // --------------------------------------------------
              Transform.translate(
                offset: const Offset(0, 30), 
                child: Image.asset(
                  'assets/logo.png', 
                  width: 300,  
                  height: 300, 
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(Icons.fitness_center, size: 200, color: primaryColor);
                  },
                ),
              ),
              
              // --------------------------------------------------
              // 🔹 ส่วนข้อความ (แบบเดิม)
              // --------------------------------------------------
              Text(
                tr.get('welcome'), // "Welcome to Getfit"
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                tr.get('onboard_desc_1'), // คำอธิบาย
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                  height: 1.5,
                ),
              ),

              const Spacer(flex: 3),

              // --------------------------------------------------
              // 🔹 ปุ่ม "เริ่มใช้งานครั้งแรก" (แก้เป็นสีม่วง Gradient)
              // --------------------------------------------------
              Container(
                width: double.infinity,
                height: 60,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  // ✅ ใช้ Gradient สีม่วง
                  gradient: const LinearGradient(
                    colors: [primaryColor, secondaryColor],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: primaryColor.withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const OnboardingPage()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                  child: Text(
                    tr.get('get_started'),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // --------------------------------------------------
              // 🔹 ปุ่ม "ฉันมีบัญชีอยู่แล้ว" (แก้ขอบเป็นสีม่วง)
              // --------------------------------------------------
              SizedBox(
                width: double.infinity,
                height: 60,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const LoginPage()),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: primaryColor, // ✅ สีตัวหนังสือม่วง
                    side: const BorderSide(color: primaryColor, width: 2), // ✅ สีขอบม่วง
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    backgroundColor: Colors.white,
                  ),
                  child: Text(
                    tr.get('already_have_account'),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}