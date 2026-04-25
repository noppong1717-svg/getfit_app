// lib/pages/result_page.dart
import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../utils/calculator.dart';
import '../utils/app_localizations.dart';
import 'login_page.dart';

class ResultPage extends StatelessWidget {
  final String gender;
  final int age;
  final double weight;
  final double height;
  
  // ✅ รับค่าเพิ่ม (สัดส่วน)
  final double waist;
  final double neck;
  final double hip;

  const ResultPage({
    super.key,
    required this.gender,
    required this.age,
    required this.weight,
    required this.height,
    this.waist = 0,
    this.neck = 0,
    this.hip = 0,
  });

  @override
  Widget build(BuildContext context) {
    final tr = AppLocalizations.of(context);

    // 1. คำนวณค่าต่างๆ
    final bmi = HealthCalculator.bmi(weight, height);
    final bmr = HealthCalculator.bmr(gender: gender, weight: weight, height: height, age: age);
    final tdee = HealthCalculator.tdee(bmr);
    final targetCalories = HealthCalculator.fatLossCalories(tdee);
    
    // ✅ คำนวณค่าพิเศษ (Body Fat & Age)
    final bodyFat = HealthCalculator.calculateBodyFat(gender: gender, waist: waist, neck: neck, height: height, hip: hip);
    final metabolicAge = HealthCalculator.calculateMetabolicAge(bmr, age);
    
    // ✅ คำนวณสารอาหาร (Macros)
    final macros = HealthCalculator.calculateMacros(targetCalories);

    final aiText = HealthCalculator.aiAnalysis(bmi: bmi, targetCalories: targetCalories);
    String bmiStatus = bmi < 18.5 ? 'Underweight' : (bmi < 25 ? 'Normal' : (bmi < 30 ? 'Overweight' : 'Obese'));

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FA),
      appBar: AppBar(
        title: Text(tr.get('analysis'), style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black)
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            // 1. BMI Gauge (Premium Style)
            _buildBMIGauge(bmi, bmiStatus, tr.get('bmi_score')),
            const SizedBox(height: 20),

            // 2. Body Composition Grid (Body Fat & Age)
            Row(
              children: [
                Expanded(child: _buildInfoCard("Body Fat", "${bodyFat.toStringAsFixed(1)}%", Icons.accessibility_new_rounded, Colors.purple)),
                const SizedBox(width: 16),
                Expanded(child: _buildInfoCard("Metabolic Age", "$metabolicAge", Icons.access_time_filled_rounded, metabolicAge < age ? Colors.green : Colors.orange)),
              ],
            ),
            const SizedBox(height: 16),
            
            // 3. Calories Target (Main Card)
            _buildTargetCard(targetCalories, tr.get('daily_target')),
            const SizedBox(height: 16),

            // ✅ 4. Nutrition Breakdown (เพิ่มใหม่! แสดงสารอาหาร)
            Row(
              children: [
                _buildMacroCard("Protein", "${macros['protein']}g", const Color(0xFF64B5F6)), // ฟ้า
                const SizedBox(width: 12),
                _buildMacroCard("Carbs", "${macros['carbs']}g", const Color(0xFFFFB74D)),   // ส้ม
                const SizedBox(width: 12),
                _buildMacroCard("Fat", "${macros['fat']}g", const Color(0xFFE57373)),       // แดง/ชมพู
              ],
            ),
            const SizedBox(height: 24),
            
            // 5. AI Insight
            _buildAICard(aiText, tr.get('ai_insight')),
            const SizedBox(height: 40),

            // 6. Login to Save Button
            SizedBox(
              width: double.infinity, height: 60,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF5B4BFF),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  elevation: 8,
                  shadowColor: const Color(0xFF5B4BFF).withOpacity(0.4)
                ),
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => LoginPage(
                    pendingWeight: weight, pendingHeight: height, pendingAge: age, pendingGender: gender, pendingTargetCalories: targetCalories,
                    // ส่งค่าสัดส่วนไปบันทึก
                    pendingWaist: waist, pendingNeck: neck, pendingHip: hip,
                  )));
                },
                child: Text(tr.get('login_save'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),
            const SizedBox(height: 16),
            Text(tr.get('private_only'), style: const TextStyle(color: Colors.grey, fontSize: 12)),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // --- Widgets ---

  // การ์ดแสดง Macro (Protein/Carb/Fat)
  Widget _buildMacroCard(String title, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.grey.shade100, blurRadius: 8, offset: const Offset(0, 4))],
        ),
        child: Column(
          children: [
            Text(title, style: TextStyle(color: Colors.grey[600], fontSize: 12, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(value, style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            Container(height: 4, width: 20, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
          ],
        ),
      ),
    );
  }

  Widget _buildBMIGauge(double bmi, String status, String title) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(32), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20, offset: const Offset(0, 10))]),
      child: Column(children: [
        Text(title, style: const TextStyle(color: Colors.grey, fontSize: 14)),
        const SizedBox(height: 20), 
        Stack(alignment: Alignment.bottomCenter, children: [
          CustomPaint(size: const Size(200, 100), painter: GaugePainter(bmi)), 
          Column(mainAxisSize: MainAxisSize.min, children: [
            Text(bmi.toStringAsFixed(1), style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Colors.black, height: 1)), 
            const SizedBox(height: 4), 
            Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4), decoration: BoxDecoration(color: _getStatusColor(bmi).withOpacity(0.1), borderRadius: BorderRadius.circular(20)), child: Text(status, style: TextStyle(color: _getStatusColor(bmi), fontWeight: FontWeight.bold, fontSize: 14)))
          ])
        ])
      ]),
    );
  }

  Widget _buildInfoCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: Colors.grey.shade100, blurRadius: 10, offset: const Offset(0, 5))]),
      child: Column(
        children: [
          Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle), child: Icon(icon, color: color, size: 24)),
          const SizedBox(height: 12),
          Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: color)),
          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildTargetCard(double target, String title) {
    return Container(
      width: double.infinity, 
      padding: const EdgeInsets.all(24), 
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF5B4BFF), Color(0xFF8B7FFF)], begin: Alignment.topLeft, end: Alignment.bottomRight), 
        borderRadius: BorderRadius.circular(24), 
        boxShadow: [BoxShadow(color: const Color(0xFF5B4BFF).withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 8))]
      ), 
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween, 
        children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(color: Colors.white70, fontSize: 14)), 
            const SizedBox(height: 8), 
            Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(target.toStringAsFixed(0), style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold)), 
              const SizedBox(width: 8), 
              const Padding(padding: EdgeInsets.only(bottom: 6), child: Text("kcal", style: TextStyle(color: Colors.white70, fontSize: 16)))
            ])
          ]), 
          Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle), child: const Icon(Icons.track_changes, color: Colors.white, size: 32))
        ]
      )
    );
  }

  Widget _buildAICard(String text, String title) {
    return Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: const Color(0xFFF0FDF4), borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFDCFCE7))), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [const Icon(Icons.auto_awesome, color: Color(0xFF00BFA6), size: 24), const SizedBox(width: 16), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF065F46))), const SizedBox(height: 8), Text(text, style: const TextStyle(color: Color(0xFF1F2937), height: 1.5, fontSize: 14))]))]));
  }

  Color _getStatusColor(double bmi) {
    if (bmi < 18.5) return Colors.blue;
    if (bmi < 25) return const Color(0xFF00BFA6);
    if (bmi < 30) return Colors.orange;
    return Colors.red;
  }
}

class GaugePainter extends CustomPainter {
  final double bmi;
  GaugePainter(this.bmi);
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height);
    final radius = size.width / 2;
    const strokeWidth = 20.0;
    final bgPaint = Paint()..color = Colors.grey.shade100..style = PaintingStyle.stroke..strokeWidth = strokeWidth..strokeCap = StrokeCap.round;
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), math.pi, math.pi, false, bgPaint);
    double progress = (bmi - 15) / (40 - 15);
    progress = progress.clamp(0.0, 1.0);
    final activePaint = Paint()..shader = const LinearGradient(colors: [Colors.blue, Color(0xFF00BFA6), Colors.orange, Colors.red]).createShader(Rect.fromCircle(center: center, radius: radius))..style = PaintingStyle.stroke..strokeWidth = strokeWidth..strokeCap = StrokeCap.round;
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), math.pi, math.pi * progress, false, activePaint);
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}