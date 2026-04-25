import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/locale_provider.dart';
import '../utils/app_localizations.dart';
import 'intro_page.dart';
import 'coach_login_page.dart';

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    // 1. เรียกใช้ตัวช่วยแปลภาษา
    final tr = AppLocalizations.of(context);
    // 2. เรียกใช้ตัวเช็คภาษา (เพื่อเปลี่ยนธง)
    final localeProv = Provider.of<LocaleProvider>(context);
    final isThai = localeProv.locale.languageCode == 'th';

    return Scaffold(
      backgroundColor: Colors.white,
      // ✅ เพิ่มปุ่มเปลี่ยนภาษาด้านขวาบน
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: GestureDetector(
              onTap: () => localeProv.toggleLocale(), // กดปุ๊บเปลี่ยนภาษาปั๊บ
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Text(isThai ? "🇹🇭 TH" : "🇬🇧 EN", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black)),
                    const SizedBox(width: 4),
                    const Icon(Icons.language, color: Colors.grey, size: 18),
                  ],
                ),
              ),
            ),
          )
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // โลโก้
              Image.asset(
                'assets/logo.png',
                width: 280,
                height: 280,
                fit: BoxFit.contain,
              ),
              
              const SizedBox(height: 32),
              
              // ✅ ใช้ tr.get(...) แทนข้อความตายตัว
              Text(
                tr.get('welcome'),
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                tr.get('choose_role'),
                style: const TextStyle(color: Colors.grey, fontSize: 16),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 48),

              // ปุ่มนักเรียน
              _buildRoleButton(
                context,
                title: tr.get('student_btn'),
                subtitle: tr.get('student_desc'),
                icon: Icons.person_outline,
                color: const Color(0xFF5B4BFF),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const IntroPage())),
              ),

              const SizedBox(height: 20),

              // ปุ่มโค้ช
              _buildRoleButton(
                context,
                title: tr.get('coach_btn'),
                subtitle: tr.get('coach_desc'),
                icon: Icons.monitor_heart_outlined,
                color: Colors.black,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CoachLoginPage())),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRoleButton(BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }
}