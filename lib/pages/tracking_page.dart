import 'package:flutter/material.dart';
import '../services/firestore_service.dart';

// ✅ Helper Class สำหรับข้อมูลน้ำหนัก (รวมไว้ที่นี่เพื่อให้เรียกใช้ง่าย)
class WeightRecord {
  final DateTime date;
  final double weight;
  WeightRecord({required this.date, required this.weight});
}

class TrackingPage extends StatefulWidget {
  final List<WeightRecord> records;
  final double currentWeight;
  final Function(double) onAddWeight;
  final String studentId;
  final String studentName;

  const TrackingPage({
    super.key,
    required this.records,
    required this.currentWeight,
    required this.onAddWeight,
    required this.studentId,
    required this.studentName,
  });

  @override
  State<TrackingPage> createState() => _TrackingPageState();
}

class _TrackingPageState extends State<TrackingPage> {
  int _selectedTab = 0; // 0 = Weight, 1 = Nutrition
  List<Map<String, dynamic>> _nutritionHistory = [];
  bool _isLoadingNutrition = false;

  // 🎨 Premium Color Palette
  final Color _primaryColor = const Color(0xFF5B4BFF);
  final Color _accentColor = const Color(0xFF7F7FD5);
  final Color _bgColor = const Color(0xFFF8F9FD);
  final Color _darkText = const Color(0xFF1E293B);
  final Color _greyText = const Color(0xFF94A3B8);

  @override
  void initState() {
    super.initState();
    _loadNutritionData();
  }

  void _loadNutritionData() async {
    setState(() => _isLoadingNutrition = true);
    final data = await FirestoreService.getWeeklyNutritionData(widget.studentId);
    if (mounted) {
      setState(() {
        _nutritionHistory = data;
        _isLoadingNutrition = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ✨ Premium Header (Updated) ✨
              Row(
                children: [
                  // 1. The Hero Icon Container
                  Container(
                    height: 64,
                    width: 64,
                    decoration: BoxDecoration(
                      color: _primaryColor.withOpacity(0.1), // พื้นหลังสีม่วงอ่อนจางๆ
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: _primaryColor.withOpacity(0.15),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        )
                      ],
                    ),
                    child: Icon(Icons.insights_rounded, color: _primaryColor, size: 32),
                  ),
                  const SizedBox(width: 16),
                  
                  // 2. The Text Column
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Your Progress",
                          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: _darkText, letterSpacing: -0.5, height: 1.1),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "Track your journey, achieve your goals.",
                          style: TextStyle(color: _greyText, fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // 1. Premium Tab Switcher
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: Colors.grey.shade100, blurRadius: 10, offset: const Offset(0, 4))],
                ),
                child: Row(
                  children: [
                    _buildTabBtn("Weight Log", 0),
                    _buildTabBtn("Nutrition Stats", 1),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // 2. Content Area with Animation
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                transitionBuilder: (Widget child, Animation<double> animation) {
                  return FadeTransition(opacity: animation, child: SlideTransition(position: Tween<Offset>(begin: const Offset(0.05, 0), end: Offset.zero).animate(animation), child: child));
                },
                child: _selectedTab == 0 ? _buildWeightView() : _buildNutritionView(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabBtn(String label, int index) {
    final isSelected = _selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTab = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: isSelected ? _primaryColor : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            boxShadow: isSelected ? [BoxShadow(color: _primaryColor.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 6))] : [],
          ),
          alignment: Alignment.center,
          child: Text(label, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: isSelected ? Colors.white : _greyText)),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 🏋️‍♂️ Weight View (Premium Timeline Style)
  // ---------------------------------------------------------------------------
  Widget _buildWeightView() {
    return Column(
      key: const ValueKey(0),
      children: [
        // ✨ Hero Card: Current Weight
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [_primaryColor, const Color(0xFF8B7FFF)], begin: Alignment.topLeft, end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(color: _primaryColor.withOpacity(0.4), blurRadius: 25, offset: const Offset(0, 10), spreadRadius: -5),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.monitor_weight_rounded, color: Colors.white, size: 14),
                        SizedBox(width: 6),
                        Text("CURRENT WEIGHT", style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text("${widget.currentWeight}", style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w900, color: Colors.white, height: 1)),
                      const Padding(
                        padding: EdgeInsets.only(bottom: 8.0, left: 4),
                        child: Text("kg", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white70)),
                      ),
                    ],
                  ),
                ],
              ),
              // Add Button
              GestureDetector(
                onTap: _showAddWeightDialog,
                child: Container(
                  width: 50, height: 50,
                  decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4))]),
                  child: Icon(Icons.add_rounded, color: _primaryColor, size: 28),
                ),
              )
            ],
          ),
        ),
        const SizedBox(height: 32),

        // ✨ History Timeline Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("History Journey", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: _darkText)),
            Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(color: _primaryColor.withOpacity(0.05), borderRadius: BorderRadius.circular(20)), child: Text("${widget.records.length} Entries", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: _primaryColor))),
          ],
        ),
        const SizedBox(height: 20),

        // ✨ Timeline List
        if (widget.records.isEmpty)
          Container(
            padding: const EdgeInsets.all(40),
            alignment: Alignment.center,
            child: Column(children: [Icon(Icons.history_toggle_off_rounded, size: 48, color: Colors.grey.shade300), const SizedBox(height: 12), Text("No history yet", style: TextStyle(color: _greyText, fontWeight: FontWeight.w600))]),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: widget.records.length,
            itemBuilder: (context, index) {
              final record = widget.records[widget.records.length - 1 - index]; // Newest first
              final isFirst = index == 0;
              final isLast = index == widget.records.length - 1;

              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 1. Date Column
                    SizedBox(
                      width: 60,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(_getMonth(record.date), style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: _greyText)),
                          Text("${record.date.day}", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: _darkText)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    
                    // 2. Timeline Line & Dot
                    Column(
                      children: [
                        Container(width: 2, height: 10, color: isFirst ? Colors.transparent : Colors.grey.shade200),
                        Container(
                          width: 12, height: 12,
                          decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, border: Border.all(color: _primaryColor, width: 3), boxShadow: [BoxShadow(color: _primaryColor.withOpacity(0.2), blurRadius: 6)]),
                        ),
                        Expanded(child: Container(width: 2, color: isLast ? Colors.transparent : Colors.grey.shade200)),
                      ],
                    ),
                    const SizedBox(width: 16),

                    // 3. Card Content
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 20),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.grey.shade100, blurRadius: 8, offset: const Offset(0, 4))]),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("Weight Logged", style: TextStyle(color: _greyText, fontWeight: FontWeight.w600, fontSize: 13)),
                            RichText(text: TextSpan(children: [
                              TextSpan(text: "${record.weight}", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: _darkText)),
                              TextSpan(text: " kg", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: _greyText)),
                            ])),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 🍎 Nutrition View (Clean Bar Chart)
  // ---------------------------------------------------------------------------
  Widget _buildNutritionView() {
    if (_isLoadingNutrition) return Padding(padding: const EdgeInsets.all(40), child: Center(child: CircularProgressIndicator(color: _primaryColor)));
    if (_nutritionHistory.isEmpty) return Padding(padding: const EdgeInsets.all(40), child: Center(child: Text("No nutrition data available", style: TextStyle(color: _greyText))));

    // Calculate Max for scaling
    int maxCal = 0;
    for (var d in _nutritionHistory) {
      if ((d['calories'] as int) > maxCal) maxCal = d['calories'] as int;
    }
    if (maxCal == 0) maxCal = 2000;

    // Calculate Averages
    int avgP = 0, avgC = 0, avgF = 0, count = 0;
    for (var d in _nutritionHistory) {
      if ((d['calories'] as int) > 0) {
        avgP += d['protein'] as int; avgC += d['carbs'] as int; avgF += d['fat'] as int; count++;
      }
    }
    if (count > 0) { avgP ~/= count; avgC ~/= count; avgF ~/= count; }

    return Column(
      key: const ValueKey(1),
      children: [
        // 📊 Weekly Chart
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(32), boxShadow: [BoxShadow(color: Colors.grey.shade100, blurRadius: 15, offset: const Offset(0, 8))]),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text("Calorie Intake", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: _darkText)),
                  Text("Last 7 Days", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: _greyText)),
                ]),
                Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: _primaryColor.withOpacity(0.1), shape: BoxShape.circle), child: Icon(Icons.bar_chart_rounded, color: _primaryColor, size: 20)),
              ]),
              const SizedBox(height: 32),
              SizedBox(
                height: 180,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: _nutritionHistory.map((data) {
                    double heightPct = (data['calories'] as int) / maxCal;
                    if (heightPct > 1.0) heightPct = 1.0;
                    if (heightPct < 0.05) heightPct = 0.05;
                    bool isToday = (data['date'] as DateTime).day == DateTime.now().day;
                    
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if(isToday) Container(margin: const EdgeInsets.only(bottom: 6), padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: _darkText, borderRadius: BorderRadius.circular(4)), child: const Text("Today", style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold))),
                        
                        // Animated Bar
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: heightPct),
                          duration: const Duration(milliseconds: 1000),
                          curve: Curves.easeOutQuart,
                          builder: (context, value, child) => Container(
                            width: 16,
                            height: 140 * value,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(colors: isToday ? [_primaryColor, _accentColor] : [Colors.grey.shade300, Colors.grey.shade200], begin: Alignment.bottomCenter, end: Alignment.topCenter),
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(data['day'], style: TextStyle(fontSize: 11, color: isToday ? _primaryColor : _greyText, fontWeight: FontWeight.w700)),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // 🥗 Average Macros Card
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(32), boxShadow: [BoxShadow(color: Colors.grey.shade100, blurRadius: 15, offset: const Offset(0, 8))]),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Weekly Average", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: _darkText)),
              const SizedBox(height: 20),
              Row(
                children: [
                  _buildMacroStat("Protein", "${avgP}g", Colors.blue),
                  Container(width: 1, height: 40, color: Colors.grey.shade200, margin: const EdgeInsets.symmetric(horizontal: 24)),
                  _buildMacroStat("Carbs", "${avgC}g", Colors.orange),
                  Container(width: 1, height: 40, color: Colors.grey.shade200, margin: const EdgeInsets.symmetric(horizontal: 24)),
                  _buildMacroStat("Fat", "${avgF}g", Colors.redAccent),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMacroStat(String label, String value, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: _darkText)),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(width: 6, height: 6, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
              const SizedBox(width: 6),
              Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: _greyText)),
            ],
          )
        ],
      ),
    );
  }

  // Helper: Get Short Month Name
  String _getMonth(DateTime date) {
    const months = ['JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN', 'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'];
    return months[date.month - 1];
  }

  void _showAddWeightDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(28.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: _primaryColor.withOpacity(0.1), shape: BoxShape.circle), child: Icon(Icons.monitor_weight_rounded, color: _primaryColor, size: 28)),
              const SizedBox(height: 20),
              Text("Update Weight", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: _darkText)),
              const SizedBox(height: 8),
              Text("Enter your current weight to track progress.", textAlign: TextAlign.center, style: TextStyle(color: _greyText, fontSize: 13)),
              const SizedBox(height: 24),
              TextField(
                controller: controller,
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                style: TextStyle(fontWeight: FontWeight.bold, color: _darkText, fontSize: 18),
                textAlign: TextAlign.center,
                decoration: InputDecoration(
                  hintText: "0.0",
                  suffixText: "kg",
                  suffixStyle: TextStyle(color: _greyText, fontWeight: FontWeight.bold),
                  filled: true,
                  fillColor: _bgColor,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                  contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                ),
              ),
              const SizedBox(height: 28),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                      child: Text("Cancel", style: TextStyle(color: _greyText, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: _primaryColor, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), elevation: 0),
                      onPressed: () {
                        final val = double.tryParse(controller.text);
                        if (val != null) {
                          widget.onAddWeight(val);
                          Navigator.pop(context);
                        }
                      },
                      child: const Text("Save", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}