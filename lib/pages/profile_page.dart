import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:ui'; // จำเป็นสำหรับ Glassmorphism
import '../utils/calculator.dart';
import '../services/auth_service.dart';
import '../utils/app_localizations.dart'; 
import 'welcome_page.dart';

class ProfilePage extends StatefulWidget {
  // ข้อมูลพื้นฐาน
  final double weight;
  final double height;
  final int age;
  final String gender;
  final String username;
  
  // ข้อมูลโภชนาการ
  final int targetProtein;
  final int targetCarbs;
  final int targetFat;
  final double targetWeight; // ✅ เพิ่มตัวนี้ (แก้ Error image_d41583)

  // สัดส่วนร่างกาย (Optional)
  final double waist;
  final double neck;
  final double hip;

  // Callbacks Functions
  final Function(double, double) onUpdateStats;
  final Function(int, int, int) onUpdateMacros;
  final Function(double) onUpdateTargetWeight; // ✅ เพิ่มตัวนี้
  final Function(double, double, double)? onUpdateMeasurements; // ✅ เพิ่มตัวนี้ (ใส่ ? เผื่อ null)
  final VoidCallback? onSubmitReport; // ✅ เพิ่มตัวนี้ (ใส่ ? เผื่อ null)

  const ProfilePage({
    super.key,
    required this.weight,
    required this.height,
    required this.age,
    required this.gender,
    required this.username,
    required this.targetProtein,
    required this.targetCarbs,
    required this.targetFat,
    required this.targetWeight, // ✅ รับค่า
    required this.onUpdateStats,
    required this.onUpdateMacros,
    required this.onUpdateTargetWeight, // ✅ รับค่า
    this.onSubmitReport, // ✅ รับค่า (Optional)
    this.waist = 0,
    this.neck = 0,
    this.hip = 0,
    this.onUpdateMeasurements, // ✅ รับค่า (Optional)
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final Color _primaryColor = const Color(0xFF5B4BFF);
  final Color _bgColor = const Color(0xFFF0F3F8);
  final Color _protColor = const Color(0xFF64B5F6);
  final Color _carbColor = const Color(0xFFFFB74D);
  final Color _fatColor = const Color(0xFFE57373);

  void _handleLogout(AppLocalizations tr) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 5, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10))),
            const SizedBox(height: 32),
            Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: Colors.red.shade50, shape: BoxShape.circle), child: Icon(Icons.logout_rounded, color: Colors.red.shade400, size: 40)),
            const SizedBox(height: 24),
            Text(tr.get('logout'), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            Text(tr.get('logout_confirm'), textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade600, fontSize: 16, fontWeight: FontWeight.w500)),
            const SizedBox(height: 32),
            Row(children: [
              Expanded(child: TextButton(onPressed: () => Navigator.pop(ctx), style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))), child: Text(tr.get('cancel'), style: TextStyle(color: Colors.grey.shade700, fontWeight: FontWeight.bold, fontSize: 16)))),
              const SizedBox(width: 16),
              Expanded(child: ElevatedButton(onPressed: () async { await AuthService.signOut(); if (mounted) Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const WelcomePage()), (route) => false); }, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF4757), padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), elevation: 8, shadowColor: const Color(0xFFFF4757).withOpacity(0.4)), child: Text(tr.get('logout'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)))),
            ])
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tr = AppLocalizations.of(context);
    final bmi = HealthCalculator.bmi(widget.weight, widget.height);
    final bmiStatus = _getBMIStatus(bmi);
    final bmiColor = _getStatusColor(bmi);

    double bodyFat = HealthCalculator.calculateBodyFat(
      gender: widget.gender, 
      waist: widget.waist, 
      neck: widget.neck, 
      height: widget.height, 
      hip: widget.hip
    );
    double lbm = (bodyFat > 0) ? HealthCalculator.calculateLBM(widget.weight, bodyFat) : 0;
    
    double bmr = HealthCalculator.bmr(
      gender: widget.gender, 
      weight: widget.weight, 
      height: widget.height, 
      age: widget.age
    );
    int metabolicAge = HealthCalculator.calculateMetabolicAge(bmr, widget.age);
    
    return Scaffold(
      backgroundColor: _bgColor,
      extendBodyBehindAppBar: true,
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            // --- Header ---
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(height: 380, width: double.infinity, decoration: BoxDecoration(gradient: LinearGradient(colors: [_primaryColor, const Color(0xFF2A2A72)], begin: Alignment.topLeft, end: Alignment.bottomRight), borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(50), bottomRight: Radius.circular(50)))),
                Positioned(top: -100, right: -100, child: Container(width: 300, height: 300, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.05)))),
                Positioned(top: 100, left: -50, child: Container(width: 150, height: 150, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.05)))),
                Column(children: [
                  const SizedBox(height: 60),
                  Container(decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: [BoxShadow(color: _primaryColor.withOpacity(0.5), blurRadius: 20, spreadRadius: 5)], border: Border.all(color: Colors.white, width: 3)), child: CircleAvatar(radius: 50, backgroundColor: Colors.white, child: Text(widget.username.isNotEmpty ? widget.username[0].toUpperCase() : "U", style: TextStyle(fontSize: 40, fontWeight: FontWeight.w900, color: _primaryColor)))),
                  const SizedBox(height: 16),
                  Text(widget.username, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
                  const SizedBox(height: 4),
                  Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4), decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(20)), child: Text("${widget.gender.toUpperCase()}  •  ${widget.age} YEARS", style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1))),
                  const SizedBox(height: 30),

                  // --- Stats Card ---
                  Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: ClipRRect(borderRadius: BorderRadius.circular(30), child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10), child: Container(padding: const EdgeInsets.all(24), decoration: BoxDecoration(color: Colors.white.withOpacity(0.9), borderRadius: BorderRadius.circular(30), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 30, offset: const Offset(0, 10))]), child: Column(children: [
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text("BMI Score", style: TextStyle(color: Colors.grey.shade600, fontSize: 12, fontWeight: FontWeight.bold)), Row(children: [Text(bmi.toStringAsFixed(1), style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: _primaryColor)), const SizedBox(width: 8), Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), decoration: BoxDecoration(color: bmiColor.withOpacity(0.15), borderRadius: BorderRadius.circular(8)), child: Text(bmiStatus, style: TextStyle(color: bmiColor, fontWeight: FontWeight.bold, fontSize: 11)))])]),
                      Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                        Text("Metabolic Age", style: TextStyle(color: Colors.grey.shade600, fontSize: 12, fontWeight: FontWeight.bold)),
                        Text("$metabolicAge", style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: metabolicAge < widget.age ? Colors.green : Colors.orange)),
                        Text("YEARS OLD", style: TextStyle(color: Colors.grey.shade400, fontSize: 10, fontWeight: FontWeight.bold))
                      ]),
                    ]),
                    const Divider(height: 30),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                      _buildStatItem("WEIGHT", "${widget.weight}", "kg", Icons.monitor_weight_rounded, Colors.blue, () => _showEditDialog(context, "Weight", widget.weight, (val) => widget.onUpdateStats(val, widget.height), tr)),
                      Container(width: 1, height: 40, color: Colors.grey.shade200),
                      _buildStatItem("HEIGHT", "${widget.height.toInt()}", "cm", Icons.height_rounded, Colors.orange, () => _showEditDialog(context, "Height", widget.height, (val) => widget.onUpdateStats(widget.weight, val), tr)),
                      Container(width: 1, height: 40, color: Colors.grey.shade200),
                      _buildStatItem("BODY FAT", bodyFat > 0 ? bodyFat.toStringAsFixed(1) : "-", "%", Icons.accessibility_new_rounded, Colors.purple, () => _showMeasurementDialog(context, tr)),
                    ])
                  ]))))), 
                ]),
              ],
            ),

            const SizedBox(height: 24),

            // Body Composition
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  const Text("Body Composition", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                  IconButton(onPressed: () => _showMeasurementDialog(context, tr), icon: const Icon(Icons.edit_note_rounded, color: Colors.grey))
                ]),
                const SizedBox(height: 12),
                Row(children: [
                  _buildDetailCard("Lean Mass", lbm > 0 ? "${lbm.toStringAsFixed(1)} kg" : "-", Icons.accessibility_new_rounded, Colors.teal),
                  const SizedBox(width: 12),
                  _buildDetailCard("Fat Mass", bodyFat > 0 ? "${(widget.weight - lbm).toStringAsFixed(1)} kg" : "-", Icons.opacity_rounded, Colors.orange),
                ]),
              ]),
            ),

            const SizedBox(height: 24),

            // Macros Layout
            Padding(padding: const EdgeInsets.symmetric(horizontal: 24), child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(tr.get('nutrition_targets'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)), const Icon(Icons.tune_rounded, size: 20, color: Colors.grey)]),
              const SizedBox(height: 16),
              Row(children: [
                _buildMacroVerticalCard("Protein", "${widget.targetProtein}g", _protColor, () => _showEditMacroDialog(context, "Protein", widget.targetProtein, tr)),
                const SizedBox(width: 12),
                _buildMacroVerticalCard("Carbs", "${widget.targetCarbs}g", _carbColor, () => _showEditMacroDialog(context, "Carbs", widget.targetCarbs, tr)),
                const SizedBox(width: 12),
                _buildMacroVerticalCard("Fat", "${widget.targetFat}g", _fatColor, () => _showEditMacroDialog(context, "Fat", widget.targetFat, tr)),
              ]),
            ])),

            const SizedBox(height: 40),
            TextButton(onPressed: () => _handleLogout(tr), child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.logout, color: Colors.red.shade300, size: 20), const SizedBox(width: 8), Text(tr.get('logout'), style: TextStyle(color: Colors.red.shade300, fontWeight: FontWeight.bold))])),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  // --- Helper Widgets ---
  Widget _buildStatItem(String label, String value, String unit, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(onTap: onTap, child: Column(children: [Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(icon, size: 16, color: color), const SizedBox(width: 4), Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey))]), const SizedBox(height: 4), RichText(text: TextSpan(children: [TextSpan(text: value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Colors.black)), TextSpan(text: " $unit", style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey))]))]));
  }

  Widget _buildDetailCard(String title, String value, IconData icon, Color color) {
    return Expanded(child: Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.grey.shade100, blurRadius: 10, offset: const Offset(0, 4))]), child: Row(children: [
      Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle), child: Icon(icon, color: color, size: 20)),
      const SizedBox(width: 12),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)), Text(title, style: TextStyle(fontSize: 12, color: Colors.grey.shade500, fontWeight: FontWeight.bold))])
    ])));
  }

  Widget _buildMacroVerticalCard(String title, String value, Color color, VoidCallback onTap) {
    return Expanded(child: InkWell(onTap: () { HapticFeedback.lightImpact(); onTap(); }, borderRadius: BorderRadius.circular(20), child: Container(padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.grey.shade100, blurRadius: 10, offset: const Offset(0, 4))], border: Border.all(color: Colors.grey.shade50)), child: Column(children: [Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle), child: Icon(Icons.pie_chart_rounded, color: color, size: 20)), const SizedBox(height: 12), Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)), const SizedBox(height: 4), Text(title, style: TextStyle(fontSize: 12, color: Colors.grey.shade600, fontWeight: FontWeight.bold)), const SizedBox(height: 8), Container(height: 4, width: 30, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)))]))));
  }

  String _getBMIStatus(double bmi) { if (bmi < 18.5) return "Underweight"; if (bmi < 25) return "Normal"; if (bmi < 30) return "Overweight"; return "Obese"; }
  Color _getStatusColor(double bmi) { if (bmi < 18.5) return Colors.blue; if (bmi < 25) return const Color(0xFF00C9A7); if (bmi < 30) return Colors.orange; return Colors.red; }

  // --- Dialogs ---
  void _showEditDialog(BuildContext context, String title, double currentValue, Function(double) onSave, AppLocalizations tr) { 
    final controller = TextEditingController(text: currentValue.toString()); 
    showModalBottomSheet(isScrollControlled: true, backgroundColor: Colors.transparent, context: context, builder: (ctx) => Container(padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.of(ctx).viewInsets.bottom + 24), decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(32))), child: Column(mainAxisSize: MainAxisSize.min, children: [Text("Edit $title", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)), const SizedBox(height: 24), TextField(controller: controller, keyboardType: const TextInputType.numberWithOptions(decimal: true), textAlign: TextAlign.center, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: _primaryColor), decoration: InputDecoration(fillColor: _bgColor, filled: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none))), const SizedBox(height: 24), SizedBox(width: double.infinity, child: ElevatedButton(style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), backgroundColor: _primaryColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))), onPressed: () { final val = double.tryParse(controller.text); if (val != null) { onSave(val); Navigator.pop(ctx); } }, child: Text(tr.get('save'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16))))]))); 
  }
  
  void _showEditMacroDialog(BuildContext context, String type, int currentValue, AppLocalizations tr) { 
    final controller = TextEditingController(text: currentValue.toString()); 
    showModalBottomSheet(isScrollControlled: true, backgroundColor: Colors.transparent, context: context, builder: (ctx) => Container(padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.of(ctx).viewInsets.bottom + 24), decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(32))), child: Column(mainAxisSize: MainAxisSize.min, children: [Text("Target $type", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)), const SizedBox(height: 24), TextField(controller: controller, keyboardType: TextInputType.number, textAlign: TextAlign.center, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: _primaryColor), decoration: InputDecoration(fillColor: _bgColor, filled: true, suffixText: "g", border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none))), const SizedBox(height: 24), SizedBox(width: double.infinity, child: ElevatedButton(style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), backgroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))), onPressed: () { final val = int.tryParse(controller.text); if (val != null) { int newP = type == "Protein" ? val : widget.targetProtein; int newC = type == "Carbs" ? val : widget.targetCarbs; int newF = type == "Fat" ? val : widget.targetFat; widget.onUpdateMacros(newP, newC, newF); Navigator.pop(ctx); } }, child: Text(tr.get('update'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16))))]))); 
  }

  // ✅ Dialog สำหรับแก้ไขสัดส่วน
  void _showMeasurementDialog(BuildContext context, AppLocalizations tr) {
    // ถ้า onUpdateMeasurements เป็น null ให้ return ไปเลย ไม่ต้องโชว์
    if (widget.onUpdateMeasurements == null) return;

    final waistCtrl = TextEditingController(text: widget.waist > 0 ? widget.waist.toString() : "");
    final neckCtrl = TextEditingController(text: widget.neck > 0 ? widget.neck.toString() : "");
    final hipCtrl = TextEditingController(text: widget.hip > 0 ? widget.hip.toString() : "");

    showModalBottomSheet(
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      context: context,
      builder: (ctx) => Container(
        padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
        decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Body Measurements (cm)", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
            const SizedBox(height: 24),
            _buildInputRow("Waist (รอบเอว)", waistCtrl),
            const SizedBox(height: 16),
            _buildInputRow("Neck (รอบคอ)", neckCtrl),
            if (widget.gender.toLowerCase() == 'female') ...[
              const SizedBox(height: 16),
              _buildInputRow("Hip (สะโพก)", hipCtrl),
            ],
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), backgroundColor: _primaryColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                onPressed: () {
                  double w = double.tryParse(waistCtrl.text) ?? 0;
                  double n = double.tryParse(neckCtrl.text) ?? 0;
                  double h = double.tryParse(hipCtrl.text) ?? 0;
                  // ✅ เรียก callback (มี check null แล้ว)
                  widget.onUpdateMeasurements!(w, n, h);
                  Navigator.pop(ctx);
                },
                child: Text(tr.get('save'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16))
              )
            )
          ],
        ),
      ),
    );
  }

  Widget _buildInputRow(String label, TextEditingController ctrl) {
    return TextField(
      controller: ctrl,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      style: const TextStyle(fontWeight: FontWeight.bold),
      decoration: InputDecoration(
        labelText: label,
        filled: true, fillColor: _bgColor,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        suffixText: "cm"
      ),
    );
  }
}