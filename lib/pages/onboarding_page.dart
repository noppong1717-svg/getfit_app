// lib/pages/onboarding_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/app_localizations.dart';
import '../providers/locale_provider.dart';
import 'landing_page.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  @override
  Widget build(BuildContext context) {
    final tr = AppLocalizations.of(context);
    final localeProv = Provider.of<LocaleProvider>(context);
    final isThai = localeProv.locale.languageCode == 'th';

    // ข้อมูลสไลด์
    final List<Map<String, dynamic>> slides = [
      {
        "title": "onboard_title_1",
        "desc": "onboard_desc_1",
        "icon": Icons.auto_awesome, 
        "color": const Color(0xFF5B4BFF) // สีม่วงธีมหลัก
      },
      {
        "title": "onboard_title_2",
        "desc": "onboard_desc_2",
        "icon": Icons.pie_chart_outline,
        "color": const Color(0xFFFF8C42) // สีส้ม
      },
      {
        "title": "onboard_title_3",
        "desc": "onboard_desc_3",
        "icon": Icons.chat_bubble_outline_rounded,
        "color": const Color(0xFF00BFA6) // สีเขียว
      },
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // 1. ส่วนเนื้อหา (PageView)
          PageView.builder(
            controller: _controller,
            onPageChanged: (index) => setState(() => _currentPage = index),
            itemCount: slides.length,
            itemBuilder: (context, index) {
              final slide = slides[index];
              return _buildSlide(
                title: tr.get(slide['title']),
                desc: tr.get(slide['desc']),
                icon: slide['icon'],
                color: slide['color'],
              );
            },
          ),

          // 2. ปุ่มเปลี่ยนภาษา (มุมขวาบน)
          Positioned(
            top: 50,
            right: 24,
            child: GestureDetector(
              onTap: () => localeProv.toggleLocale(),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))
                  ],
                  border: Border.all(color: Colors.grey.shade100),
                ),
                child: Row(
                  children: [
                    Text(isThai ? "🇹🇭 TH" : "🇬🇧 EN", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black, fontSize: 12)),
                    const SizedBox(width: 6),
                    const Icon(Icons.language, color: Colors.grey, size: 16),
                  ],
                ),
              ),
            ),
          ),

          // 3. ส่วนควบคุมด้านล่าง (Dots + Buttons)
          Positioned(
            bottom: 40,
            left: 24,
            right: 24,
            child: Column(
              children: [
                // จุดไข่ปลา (Dots)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(slides.length, (index) => _buildDot(index, slides[index]['color'])),
                ),
                const SizedBox(height: 32),

                // ปุ่ม Next / Get Started
                SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF5B4BFF),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      elevation: 8,
                      shadowColor: const Color(0xFF5B4BFF).withOpacity(0.3),
                    ),
                    onPressed: () {
                      if (_currentPage < slides.length - 1) {
                        _controller.nextPage(duration: const Duration(milliseconds: 500), curve: Curves.easeOutQuint);
                      } else {
                        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LandingPage()));
                      }
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _currentPage == slides.length - 1 ? tr.get('get_started') : tr.get('next'),
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                        if (_currentPage < slides.length - 1) ...[
                          const SizedBox(width: 8),
                          const Icon(Icons.arrow_forward_rounded, color: Colors.white)
                        ]
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // ปุ่ม Skip (แบบ TextButton)
                if (_currentPage < slides.length - 1)
                  TextButton(
                    onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LandingPage())),
                    child: Text(tr.get('skip'), style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w600)),
                  )
                else
                  const SizedBox(height: 48), // กินที่ให้เท่าปุ่ม Skip เพื่อไม่ให้ UI ขยับ
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Widget สร้างหน้าสไลด์แต่ละหน้า
  Widget _buildSlide({required String title, required String desc, required IconData icon, required Color color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Spacer(flex: 2), // ดันลงมาหน่อย
          
          // รูปภาพประกอบ (วงกลมซ้อนกันสวยๆ)
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 280, height: 280,
                decoration: BoxDecoration(color: color.withOpacity(0.05), shape: BoxShape.circle),
              ),
              Container(
                width: 220, height: 220,
                decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
              ),
              Container(
                width: 160, height: 160,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color.withOpacity(0.8), color],
                    begin: Alignment.topLeft, end: Alignment.bottomRight
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: color.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10))]
                ),
                child: Icon(icon, size: 80, color: Colors.white),
              ),
            ],
          ),
          
          const SizedBox(height: 60),
          
          // ข้อความ
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.black, letterSpacing: -0.5),
          ),
          const SizedBox(height: 16),
          Text(
            desc,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, color: Colors.grey, height: 1.6),
          ),
          
          const Spacer(flex: 3), // ดันขึ้นจากข้างล่าง
        ],
      ),
    );
  }

  // Widget จุดไข่ปลา (Animated Dot)
  Widget _buildDot(int index, Color color) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      height: 8,
      width: _currentPage == index ? 32 : 8, // ยืดขยายเมื่อ active
      decoration: BoxDecoration(
        color: _currentPage == index ? color : Colors.grey.shade200,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}