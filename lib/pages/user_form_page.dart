// lib/pages/user_form_page.dart
import 'package:flutter/material.dart';
import '../utils/calculator.dart'; // เรียกใช้สูตรคำนวณ
import 'profile_page.dart';

class UserFormPage extends StatefulWidget {
  const UserFormPage({super.key});

  @override
  State<UserFormPage> createState() => _UserFormPageState();
}

class _UserFormPageState extends State<UserFormPage> {
  // Theme Colors
  final Color _primaryColor = const Color(0xFF5B4BFF);
  final Color _bgColor = const Color(0xFFF8F9FD);
  final Color _activeColor = const Color(0xFF1E1E2C);

  // Form Values
  String _gender = 'male';
  int _age = 25;
  double _height = 170;
  double _weight = 60;
  
  // Advanced Values (สำหรับคำนวณไขมัน)
  double _waist = 0; 
  double _neck = 0;  
  double _hip = 0;   

  final TextEditingController _waistCtrl = TextEditingController();
  final TextEditingController _neckCtrl = TextEditingController();
  final TextEditingController _hipCtrl = TextEditingController();

  void _submitData() {
    _waist = double.tryParse(_waistCtrl.text) ?? 0;
    _neck = double.tryParse(_neckCtrl.text) ?? 0;
    _hip = double.tryParse(_hipCtrl.text) ?? 0;

    // 1. คำนวณค่าพลังงานพื้นฐานก่อน
    double bmr = HealthCalculator.bmr(gender: _gender, weight: _weight, height: _height, age: _age);
    double tdee = HealthCalculator.tdee(bmr);
    double targetCal = HealthCalculator.fatLossCalories(tdee);

    // 2. คำนวณ Macros (Protein/Carb/Fat) อัตโนมัติ
    Map<String, int> macros = HealthCalculator.calculateMacros(targetCal);

    // 3. ส่งข้อมูลทั้งหมดไปหน้า ProfilePage
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => ProfilePage(
          username: "Noppong", // ในอนาคตดึงจาก Login
          gender: _gender,
          age: _age,
          weight: _weight,
          height: _height,
          
          // ส่งค่า Macros ที่คำนวณได้
          targetProtein: macros['protein']!,
          targetCarbs: macros['carbs']!,
          targetFat: macros['fat']!,
          targetWeight: _weight - 5, // ✅ ส่ง targetWeight (สมมติว่าลด 5kg)
          
          // ส่งค่าสัดส่วนร่างกาย
          waist: _waist,
          neck: _neck,
          hip: _hip,
          
          // ใส่ Placeholder Function กัน Error
          onUpdateStats: (w, h) {}, 
          onUpdateMacros: (p, c, f) {}, 
          onUpdateTargetWeight: (w) {}, // ✅ ใส่ Placeholder
          onUpdateMeasurements: (w, n, h) {},
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const BackButton(color: Colors.black),
        title: const Text("Personalize Plan", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Let's get to know you!", style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            const Text("This data helps us calculate your Body Fat % and Metabolic Age.", style: TextStyle(color: Colors.grey, fontSize: 14)),
            const SizedBox(height: 32),

            // 1. Gender Selector
            const Text("Gender", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _buildGenderCard("Male", Icons.male, _gender == 'male')),
                const SizedBox(width: 16),
                Expanded(child: _buildGenderCard("Female", Icons.female, _gender == 'female')),
              ],
            ),

            const SizedBox(height: 32),

            // 2. Basic Stats Slider
            _buildSliderInput("Age", _age.toDouble(), 10, 100, "years", (val) => setState(() => _age = val.toInt())),
            const SizedBox(height: 24),
            _buildSliderInput("Height", _height, 100, 250, "cm", (val) => setState(() => _height = val)),
            const SizedBox(height: 24),
            _buildSliderInput("Weight", _weight, 30, 200, "kg", (val) => setState(() => _weight = val)),

            const SizedBox(height: 40),
            
            // 3. Advanced Measurements (Highlight ว่าสำคัญ)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: _primaryColor.withOpacity(0.3), width: 1.5),
                boxShadow: [BoxShadow(color: _primaryColor.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 5))]
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: _primaryColor.withOpacity(0.1), shape: BoxShape.circle), child: Icon(Icons.straighten, color: _primaryColor)),
                      const SizedBox(width: 12),
                      const Expanded(child: Text("Body Measurements", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text("Required for Body Fat Calculation (cm)", style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  
                  // Inputs
                  Row(
                    children: [
                      Expanded(child: _buildOutlineInput("Neck (รอบคอ)", _neckCtrl)),
                      const SizedBox(width: 16),
                      Expanded(child: _buildOutlineInput("Waist (รอบเอว)", _waistCtrl)),
                    ],
                  ),
                  if (_gender == 'female') ...[
                    const SizedBox(height: 16),
                    _buildOutlineInput("Hip (สะโพก)", _hipCtrl),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 40),

            // Submit Button
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: _submitData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _activeColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  elevation: 8,
                  shadowColor: _activeColor.withOpacity(0.4),
                ),
                child: const Text("Calculate My Result", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // --- Widgets ---

  Widget _buildGenderCard(String label, IconData icon, bool isSelected) {
    return GestureDetector(
      onTap: () => setState(() => _gender = label.toLowerCase()),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: isSelected ? _primaryColor : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? Colors.transparent : Colors.grey.shade200),
          boxShadow: isSelected ? [BoxShadow(color: _primaryColor.withOpacity(0.4), blurRadius: 12, offset: const Offset(0, 6))] : [],
        ),
        child: Column(
          children: [
            Icon(icon, size: 32, color: isSelected ? Colors.white : Colors.grey),
            const SizedBox(height: 8),
            Text(label, style: TextStyle(fontWeight: FontWeight.bold, color: isSelected ? Colors.white : Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildSliderInput(String label, double value, double min, double max, String unit, Function(double) onChanged) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Text("${value.toInt()} $unit", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: _primaryColor)),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: _primaryColor,
              inactiveTrackColor: _primaryColor.withOpacity(0.1),
              thumbColor: _primaryColor,
              overlayColor: _primaryColor.withOpacity(0.1),
              trackHeight: 6,
            ),
            child: Slider(
              value: value,
              min: min,
              max: max,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOutlineInput(String label, TextEditingController ctrl) {
    return TextField(
      controller: ctrl,
      keyboardType: TextInputType.number,
      style: const TextStyle(fontWeight: FontWeight.bold),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.grey, fontSize: 14),
        suffixText: "cm",
        filled: true,
        fillColor: _bgColor,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      ),
    );
  }
}