// lib/pages/body_analysis_stepper_page.dart
// ปรับดีไซน์ Slider ให้ดูพรีเมียม ทันสมัย

import 'package:flutter/material.dart';
import 'result_page.dart';

class BodyAnalysisStepperPage extends StatefulWidget {
  const BodyAnalysisStepperPage({super.key});

  @override
  State<BodyAnalysisStepperPage> createState() => _BodyAnalysisStepperPageState();
}

class _BodyAnalysisStepperPageState extends State<BodyAnalysisStepperPage>
    with SingleTickerProviderStateMixin {
  final PageController _pageController = PageController();

  int currentPage = 0;

  String gender = 'female';
  int age = 25;
  double weight = 60.0;
  double height = 165.0;
  String goal = 'ลดไขมัน';

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );
    _fadeController.forward();
  }

  void nextPage() {
    _fadeController.reset();
    _fadeController.forward();

    if (currentPage < 4) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOutCubic,
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ResultPage(
            gender: gender,
            age: age,
            weight: weight,
            height: height,
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff6f7fb),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 16),
            // Progress Bar ด้านบน
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: (currentPage + 1) / 5,
                  minHeight: 6,
                  backgroundColor: Colors.grey.shade200,
                  color: const Color(0xff5b4bff),
                ),
              ),
            ),
            
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (index) => setState(() => currentPage = index),
                children: [
                  fadePage(genderPage()),
                  fadePage(agePage()),
                  fadePage(weightPage()),
                  fadePage(heightPage()),
                  fadePage(goalPage()),
                ],
              ),
            ),
            
            // ปุ่ม Next ด้านล่าง
            Padding(
              padding: const EdgeInsets.all(32),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff5b4bff),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    elevation: 8,
                    shadowColor: const Color(0xff5b4bff).withOpacity(0.4),
                  ),
                  onPressed: nextPage,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: Text(
                      currentPage == 4 ? 'คำนวณผลลัพธ์' : 'ถัดไป',
                      key: ValueKey(currentPage),
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget fadePage(Widget child) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: child,
    );
  }

  Widget basePage(String title, Widget child) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        children: [
          const SizedBox(height: 40),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.black,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 40),
          Expanded(child: Center(child: child)),
        ],
      ),
    );
  }

  // --- หน้าเลือกเพศ ---
  Widget genderPage() {
    return basePage(
      'เพศของคุณคืออะไร?',
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          genderCard('ผู้หญิง', 'female', Icons.female),
          const SizedBox(width: 20),
          genderCard('ผู้ชาย', 'male', Icons.male),
        ],
      ),
    );
  }

  Widget genderCard(String label, String value, IconData icon) {
    final selected = gender == value;
    return GestureDetector(
      onTap: () => setState(() => gender = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: 140,
        height: 180,
        decoration: BoxDecoration(
          color: selected ? const Color(0xff5b4bff) : Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: selected
                  ? const Color(0xff5b4bff).withOpacity(0.4)
                  : Colors.grey.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
          border: Border.all(
             color: selected ? Colors.transparent : Colors.grey.shade100,
             width: 2
          )
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 50, color: selected ? Colors.white : Colors.grey),
            const SizedBox(height: 16),
            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : Colors.black87,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- หน้าอายุ ---
  Widget agePage() {
    return basePage(
      'อายุของคุณ',
      premiumSliderBlock(
        value: age.toDouble(),
        min: 10,
        max: 90,
        unit: 'ปี',
        isInt: true,
        onChanged: (v) => setState(() => age = v.toInt()),
      ),
    );
  }

  // --- หน้าน้ำหนัก ---
  Widget weightPage() {
    return basePage(
      'น้ำหนักปัจจุบัน',
      premiumSliderBlock(
        value: weight,
        min: 30,
        max: 150,
        unit: 'kg',
        onChanged: (v) => setState(() => weight = v),
      ),
    );
  }

  // --- หน้าส่วนสูง ---
  Widget heightPage() {
    return basePage(
      'ส่วนสูงของคุณ',
      premiumSliderBlock(
        value: height,
        min: 100,
        max: 220,
        unit: 'cm',
        isInt: true,
        onChanged: (v) => setState(() => height = v),
      ),
    );
  }

  // 🔥 Slider แบบพรีเมียม (เปลี่ยนจาก sliderBlock เดิม)
  Widget premiumSliderBlock({
    required double value,
    required double min,
    required double max,
    required String unit,
    required Function(double) onChanged,
    bool isInt = false,
  }) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // 1. ส่วนแสดงตัวเลขขนาดใหญ่
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              isInt ? value.toStringAsFixed(0) : value.toStringAsFixed(1),
              style: const TextStyle(
                fontSize: 64,
                fontWeight: FontWeight.bold,
                color: Color(0xff5b4bff),
                height: 1, // ลดช่องว่างบรรทัด
              ),
            ),
            const SizedBox(width: 8),
            Text(
              unit,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
        
        const SizedBox(height: 50),

        // 2. Slider และปุ่ม +/-
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            children: [
              _circleButton(Icons.remove, () {
                double step = isInt ? 1 : 0.5;
                if (value - step >= min) onChanged(value - step);
              }),
              
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: const Color(0xff5b4bff),
                    inactiveTrackColor: Colors.grey.shade200,
                    trackHeight: 8.0, // เส้นหนาขึ้น
                    thumbColor: Colors.white,
                    // หัวหมุดใหญ่มีเงา
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 16.0, 
                      elevation: 6,
                    ),
                    overlayColor: const Color(0xff5b4bff).withOpacity(0.1),
                    overlayShape: const RoundSliderOverlayShape(overlayRadius: 28.0),
                  ),
                  child: Slider(
                    min: min,
                    max: max,
                    value: value,
                    onChanged: onChanged,
                  ),
                ),
              ),
              
              _circleButton(Icons.add, () {
                double step = isInt ? 1 : 0.5;
                if (value + step <= max) onChanged(value + step);
              }),
            ],
          ),
        ),
      ],
    );
  }

  Widget _circleButton(IconData icon, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8),
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Icon(icon, color: Colors.black87),
      ),
    );
  }

  // --- หน้าเป้าหมาย ---
  Widget goalPage() {
    return basePage(
      'เป้าหมายของคุณ',
      Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          goalCard('ลดไขมัน', 'เน้นการเผาผลาญและคุมแคลอรี่'),
          goalCard('รักษาน้ำหนัก', 'ดูแลสุขภาพให้แข็งแรงสม่ำเสมอ'),
          goalCard('เพิ่มกล้ามเนื้อ', 'เน้นโปรตีนและการเวทเทรนนิ่ง'),
        ],
      ),
    );
  }

  Widget goalCard(String text, String subtitle) {
    final selected = goal == text;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(20),
      width: double.infinity,
      decoration: BoxDecoration(
        color: selected ? const Color(0xff5b4bff) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
           color: selected ? Colors.transparent : Colors.grey.shade100, 
           width: 2
        ),
        boxShadow: [
          BoxShadow(
            color: selected
                ? const Color(0xff5b4bff).withOpacity(0.3)
                : Colors.grey.withOpacity(0.05),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => setState(() => goal = text),
        child: Row(
          children: [
            // Radio Circle
            Container(
              width: 24, height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? Colors.white : Colors.grey.shade300,
                  width: 2
                ),
                color: selected ? Colors.white : Colors.transparent,
              ),
              child: selected 
                  ? Center(child: Container(width: 10, height: 10, decoration: const BoxDecoration(color: Color(0xff5b4bff), shape: BoxShape.circle))) 
                  : null,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    text,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: selected ? Colors.white : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 14,
                      color: selected ? Colors.white.withOpacity(0.9) : Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}