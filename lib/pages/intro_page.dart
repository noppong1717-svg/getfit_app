// lib/pages/intro_page.dart
import 'package:flutter/material.dart';
import '../utils/app_localizations.dart';
import 'result_page.dart';

class IntroPage extends StatefulWidget {
  const IntroPage({super.key});

  @override
  State<IntroPage> createState() => _IntroPageState();
}

class _IntroPageState extends State<IntroPage> {
  int _currentStep = 0;
  
  // Data Variables
  String _gender = 'male';
  double _weight = 60;
  double _height = 170;
  int _age = 25;
  
  // ✅ เพิ่มตัวแปรสัดส่วนร่างกาย (หน่วย cm)
  double _waist = 80; 
  double _neck = 35;
  double _hip = 90;

  // ✅ คำนวณจำนวน Step ตามเพศ (ผู้หญิงต้องกรอกสะโพกเพิ่ม)
  int get _totalSteps => _gender == 'male' ? 6 : 7;

  @override
  Widget build(BuildContext context) {
    final tr = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // 1. Header & Progress Bar
            _buildHeader(context),

            // 2. Main Content (Dynamic)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 30),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Title
                    Text(
                      _getStepTitle(tr),
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Colors.black, letterSpacing: -0.5),
                      textAlign: TextAlign.center,
                    ),
                    
                    // ✅ Show Hint for measurement steps
                    if (_currentStep >= 4) 
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          "Required for Body Fat % Calculation",
                          style: TextStyle(color: Colors.grey.shade500, fontSize: 14, fontWeight: FontWeight.bold),
                        ),
                      ),
                      
                    const SizedBox(height: 40),

                    // Dynamic Content Area
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 400),
                      transitionBuilder: (child, animation) {
                        return FadeTransition(opacity: animation, child: ScaleTransition(scale: animation, child: child));
                      },
                      child: _buildStepContent(tr),
                    ),
                  ],
                ),
              ),
            ),

            // 3. Bottom Button
            _buildBottomButton(tr, context),
          ],
        ),
      ),
    );
  }

  // --- Header ส่วนบน ---
  Widget _buildHeader(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios_new, size: 20),
                onPressed: () {
                  if (_currentStep > 0) {
                    setState(() => _currentStep--);
                  } else {
                    Navigator.pop(context);
                  }
                },
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(20)),
                child: Text(
                  "Step ${_currentStep + 1} / $_totalSteps",
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 12),
                ),
              ),
              const SizedBox(width: 40), 
            ],
          ),
        ),
        // Linear Progress Bar
        Container(
          height: 4,
          width: double.infinity,
          color: Colors.grey.shade100,
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: (_currentStep + 1) / _totalSteps,
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF5B4BFF), Color(0xFF8B7FFF)]),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // --- เนื้อหาแต่ละ Step ---
  Widget _buildStepContent(AppLocalizations tr) {
    switch (_currentStep) {
      case 0: return _buildGenderSelector(tr);
      case 1: return _buildWeightSelector(tr);
      case 2: return _buildHeightSelector(tr);
      case 3: return _buildAgeSelector(tr);
      // ✅ เพิ่ม Step สัดส่วน
      case 4: return _buildWaistSelector(tr);
      case 5: return _buildNeckSelector(tr);
      case 6: return _buildHipSelector(tr); // Only for female
      default: return const SizedBox.shrink();
    }
  }

  // Step 1: Gender
  Widget _buildGenderSelector(AppLocalizations tr) {
    return Row(
      key: const ValueKey('gender'),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _genderCard(tr.get('male'), Icons.male, 'male', Colors.blue),
        const SizedBox(width: 24),
        _genderCard(tr.get('female'), Icons.female, 'female', const Color(0xFFFF69B4)),
      ],
    );
  }

  // Step 2: Weight
  Widget _buildWeightSelector(AppLocalizations tr) {
    return _buildSlider(const ValueKey('weight'), _weight, 30, 150, "kg", (val) => setState(() => _weight = val));
  }

  // Step 3: Height
  Widget _buildHeightSelector(AppLocalizations tr) {
    return _buildSlider(const ValueKey('height'), _height, 100, 220, "cm", (val) => setState(() => _height = val));
  }

  // Step 4: Age
  Widget _buildAgeSelector(AppLocalizations tr) {
    return Column(
      key: const ValueKey('age'),
      children: [
        Text("$_age", style: const TextStyle(fontSize: 80, fontWeight: FontWeight.w900, color: Color(0xFF5B4BFF), height: 1)),
        const SizedBox(height: 40),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _circleButton(Icons.remove, () => setState(() { if (_age > 10) _age--; })),
            const SizedBox(width: 40),
            _circleButton(Icons.add, () => setState(() { if (_age < 100) _age++; })),
          ],
        ),
      ],
    );
  }

  // ✅ Step 5: Waist
  Widget _buildWaistSelector(AppLocalizations tr) {
    return _buildSlider(const ValueKey('waist'), _waist, 40, 150, "cm", (val) => setState(() => _waist = val));
  }

  // ✅ Step 6: Neck
  Widget _buildNeckSelector(AppLocalizations tr) {
    return _buildSlider(const ValueKey('neck'), _neck, 20, 60, "cm", (val) => setState(() => _neck = val));
  }

  // ✅ Step 7: Hip (Female Only)
  Widget _buildHipSelector(AppLocalizations tr) {
    return _buildSlider(const ValueKey('hip'), _hip, 50, 150, "cm", (val) => setState(() => _hip = val));
  }

  // --- Helper Widgets ---

  // Slider Component ที่ใช้ซ้ำได้
  Widget _buildSlider(Key key, double value, double min, double max, String unit, Function(double) onChanged) {
    return Column(
      key: key,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(value.toStringAsFixed(1), style: const TextStyle(fontSize: 72, fontWeight: FontWeight.w900, color: Color(0xFF5B4BFF), height: 1)),
            const SizedBox(width: 8),
            Text(unit, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.grey)),
          ],
        ),
        const SizedBox(height: 40),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 8,
            activeTrackColor: const Color(0xFF5B4BFF),
            inactiveTrackColor: const Color(0xFF5B4BFF).withOpacity(0.1),
            thumbColor: Colors.white,
            overlayColor: const Color(0xFF5B4BFF).withOpacity(0.2),
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 16, elevation: 4),
          ),
          child: Slider(
            value: value, min: min, max: max, divisions: ((max-min)*2).toInt(),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  Widget _genderCard(String label, IconData icon, String value, Color color) {
    bool isSelected = _gender == value;
    return GestureDetector(
      onTap: () => setState(() => _gender = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 140, height: 180,
        decoration: BoxDecoration(
          color: isSelected ? color : Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: isSelected ? Colors.transparent : Colors.grey.shade200, width: 2),
          boxShadow: isSelected 
            ? [BoxShadow(color: color.withOpacity(0.4), blurRadius: 20, offset: const Offset(0, 10))]
            : [BoxShadow(color: Colors.grey.shade100, blurRadius: 10, offset: const Offset(0, 5))],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 60, color: isSelected ? Colors.white : Colors.grey.shade400),
            const SizedBox(height: 20),
            Text(label, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isSelected ? Colors.white : Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _circleButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: Colors.grey.shade200, blurRadius: 15, offset: const Offset(0, 5))],
          border: Border.all(color: Colors.grey.shade100),
        ),
        child: Icon(icon, size: 32, color: Colors.black87),
      ),
    );
  }

  // ปุ่มด้านล่าง (Next/Calculate)
  Widget _buildBottomButton(AppLocalizations tr, BuildContext context) {
    bool isLastStep = _currentStep == _totalSteps - 1;
    return Padding(
      padding: const EdgeInsets.all(30),
      child: SizedBox(
        width: double.infinity,
        height: 64, // ปุ่มใหญ่ขึ้น
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF5B4BFF),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            elevation: 10,
            shadowColor: const Color(0xFF5B4BFF).withOpacity(0.4),
          ),
          onPressed: () {
            if (!isLastStep) {
              setState(() => _currentStep++);
            } else {
              // ✅ ส่งข้อมูลครบชุด (รวมสัดส่วน) ไปหน้า ResultPage
              Navigator.push(context, MaterialPageRoute(builder: (_) => ResultPage(
                gender: _gender, 
                age: _age, 
                weight: _weight, 
                height: _height,
                waist: _waist,
                neck: _neck,
                hip: _hip,
              )));
            }
          },
          child: Text(
            isLastStep ? tr.get('calculate') : tr.get('next'),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ),
      ),
    );
  }

  // Helper ดึงหัวข้อตาม Step
  String _getStepTitle(AppLocalizations tr) {
    switch (_currentStep) {
      case 0: return tr.get('gender');
      case 1: return tr.get('weight');
      case 2: return tr.get('height');
      case 3: return tr.get('age');
      // ✅ หัวข้อใหม่
      case 4: return "Waist (รอบเอว)";
      case 5: return "Neck (รอบคอ)";
      case 6: return "Hip (สะโพก)";
      default: return "";
    }
  }
}