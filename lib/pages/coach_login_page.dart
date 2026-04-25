// lib/pages/coach_login_page.dart
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../utils/app_localizations.dart'; // ✅ เรียกใช้พจนานุกรม
import 'coach_dashboard_page.dart';

class CoachLoginPage extends StatefulWidget {
  const CoachLoginPage({super.key});

  @override
  State<CoachLoginPage> createState() => _CoachLoginPageState();
}

class _CoachLoginPageState extends State<CoachLoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  void _handleLogin() async {
    FocusScope.of(context).unfocus();
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please fill all fields"), backgroundColor: Colors.red));
      return;
    }
    
    setState(() => _isLoading = true);
    
    // จำลองการ Login (หรือใช้ AuthService.signIn ถ้าต้องการระบบจริงจัง)
    // ในที่นี้เราใช้ระบบง่ายๆ คือถ้าล็อกอินได้ ก็เข้าเลย
    try {
      final user = await AuthService.signIn(_emailController.text.trim(), _passwordController.text.trim());
      if (user != null) {
        if (mounted) {
           Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const CoachDashboardPage()));
        }
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Access Denied: ${e.toString().split(']').last}"), backgroundColor: Colors.red));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tr = AppLocalizations.of(context);
    // ธีมสีดำสำหรับโค้ช (Black Theme)
    final primaryColor = const Color(0xFF1C1C1E); 
    final accentColor = const Color(0xFF2C2C2E);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FA),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // 1. Header ส่วนบน (Dark Gradient)
            Container(
              height: 260,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [primaryColor, Colors.black],
                ),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(40),
                  bottomRight: Radius.circular(40),
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: 50, left: 16,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  Positioned(
                    bottom: 60, left: 32,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(20)),
                          child: const Text("ADMIN ONLY", style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1)),
                        ),
                        const SizedBox(height: 12),
                        // ใช้คำแปล coach_login_title
                        Text(tr.get('coach_login_title'), style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        const Text("Authorized personnel only", style: TextStyle(color: Colors.white54, fontSize: 14)),
                      ],
                    ),
                  ),
                  // Icon ตกแต่ง
                  Positioned(
                    right: -20, bottom: -40,
                    child: Icon(Icons.admin_panel_settings, size: 180, color: Colors.white.withOpacity(0.05)),
                  )
                ],
              ),
            ),

            // 2. Form Card
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Transform.translate(
                offset: const Offset(0, -40), // ดันขึ้นไปเกย Header
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 10))],
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.security, size: 40, color: Colors.black87),
                      const SizedBox(height: 20),
                      
                      _buildCoachTextField(
                        controller: _emailController, 
                        label: tr.get('email'), 
                        icon: Icons.email_outlined
                      ),
                      const SizedBox(height: 20),
                      _buildCoachTextField(
                        controller: _passwordController, 
                        label: tr.get('password'), 
                        icon: Icons.lock_outline, 
                        obscureText: true
                      ),
                      
                      const SizedBox(height: 30),
                      
                      SizedBox(
                        width: double.infinity, height: 60,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black, // ปุ่มสีดำ
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                            elevation: 8,
                            shadowColor: Colors.black.withOpacity(0.5),
                          ),
                          onPressed: _isLoading ? null : _handleLogin,
                          child: _isLoading 
                            ? const CircularProgressIndicator(color: Colors.white) 
                            // ใช้คำแปล enter_dashboard
                            : Text(tr.get('enter_dashboard'), style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),
            
            // Footer text
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                "Access Denied: The supplied auth credential is incorrect, malformed or has expired.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade400, fontSize: 10),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget ช่องกรอกข้อมูล (ธีมสีดำ)
  Widget _buildCoachTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool obscureText = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      style: const TextStyle(fontWeight: FontWeight.bold),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.grey.shade500),
        prefixIcon: Icon(icon, color: Colors.black87),
        filled: true,
        fillColor: Colors.grey.shade50,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.black, width: 2), // ขอบสีดำตอนกด
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
      ),
    );
  }
}