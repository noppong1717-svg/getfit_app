import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Haptic Feedback
import 'package:google_generative_ai/google_generative_ai.dart';
import 'dart:convert';
import 'dart:ui'; // Glassmorphism
import '../models/food_item.dart';
import '../utils/app_localizations.dart';

class FoodSearchPage extends StatefulWidget {
  final String mealType;
  const FoodSearchPage({super.key, required this.mealType});

  @override
  State<FoodSearchPage> createState() => _FoodSearchPageState();
}

class _FoodSearchPageState extends State<FoodSearchPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";
  String _selectedCategory = "ทั้งหมด";

  late final GenerativeModel _model;
  // 🔑 API Key
  static const String _apiKey = "AIzaSyAX15wBNN8bNKSnti13Xs7BjZczJ7X4khQ"; 
  
  bool _isSearchingAI = false;
  FoodItem? _aiResult;
  String? _aiError;

  // 🎨 Premium Theme Colors (ชุดเดียวกับ Dashboard)
  final Color _primaryColor = const Color(0xFF5B4BFF);
  final Color _secondaryColor = const Color(0xFF8B7FFF);
  final Color _bgColor = const Color(0xFFF6F8FA); // พื้นหลังสีเทาอมฟ้าจางๆ
  final Color _darkText = const Color(0xFF1E293B);
  final Color _greyText = const Color(0xFF94A3B8);

  // 🥘 ฐานข้อมูลอาหาร (ชุดใหญ่)
  final Map<String, List<FoodItem>> _foodDatabase = {
    "อาหารจานเดียว": [
      FoodItem(name: "ข้าวกะเพราหมูสับไข่ดาว", calories: 630, protein: 25, carbs: 70, fat: 30),
      FoodItem(name: "ข้าวมันไก่ (อกไม่หนัง)", calories: 590, protein: 28, carbs: 65, fat: 20),
      FoodItem(name: "ข้าวมันไก่ทอด", calories: 695, protein: 22, carbs: 70, fat: 35),
      FoodItem(name: "ข้าวหมูแดง", calories: 540, protein: 20, carbs: 75, fat: 18),
      FoodItem(name: "ข้าวขาหมู", calories: 690, protein: 22, carbs: 60, fat: 35),
      FoodItem(name: "ข้าวผัดหมู", calories: 550, protein: 18, carbs: 65, fat: 22),
      FoodItem(name: "ข้าวผัดกุ้ง", calories: 590, protein: 20, carbs: 65, fat: 25),
      FoodItem(name: "ข้าวผัดอเมริกัน", calories: 790, protein: 25, carbs: 80, fat: 40),
      FoodItem(name: "ข้าวไข่เจียวหมูสับ", calories: 650, protein: 22, carbs: 50, fat: 45),
      FoodItem(name: "ผัดไทยกุ้งสด", calories: 580, protein: 20, carbs: 70, fat: 25),
      FoodItem(name: "หอยทอด", calories: 650, protein: 18, carbs: 55, fat: 40),
      FoodItem(name: "สุกี้น้ำไก่", calories: 350, protein: 28, carbs: 40, fat: 8),
      FoodItem(name: "สุกี้แห้งไก่", calories: 420, protein: 28, carbs: 45, fat: 15),
      FoodItem(name: "ข้าวหน้าเป็ด", calories: 480, protein: 20, carbs: 60, fat: 18),
      FoodItem(name: "ข้าวหมกไก่", calories: 590, protein: 25, carbs: 65, fat: 25),
    ],
    "อาหารนานาชาติ": [
      FoodItem(name: "สเต็กอกไก่พริกไทยดำ", calories: 450, protein: 40, carbs: 15, fat: 10),
      FoodItem(name: "สเต็กเนื้อ (Sirloin)", calories: 650, protein: 45, carbs: 0, fat: 40),
      FoodItem(name: "สเต็กปลาแซลมอน", calories: 500, protein: 35, carbs: 5, fat: 30),
      FoodItem(name: "สปาเก็ตตี้คาโบนาร่า", calories: 750, protein: 25, carbs: 70, fat: 40),
      FoodItem(name: "สปาเก็ตตี้ผัดขี้เมา", calories: 500, protein: 20, carbs: 65, fat: 18),
      FoodItem(name: "ซูชิแซลมอน (1 คำ)", calories: 50, protein: 4, carbs: 8, fat: 1),
      FoodItem(name: "ข้าวหน้าปลาไหล (Unagi Don)", calories: 650, protein: 25, carbs: 80, fat: 20),
      FoodItem(name: "ราเมงหมูชาบู", calories: 600, protein: 25, carbs: 70, fat: 25),
      FoodItem(name: "เบอร์เกอร์หมู", calories: 550, protein: 25, carbs: 45, fat: 30),
      FoodItem(name: "พิซซ่า (1 ชิ้น)", calories: 300, protein: 12, carbs: 35, fat: 12),
      FoodItem(name: "ไก่ทอด (1 น่อง)", calories: 250, protein: 15, carbs: 10, fat: 15),
      FoodItem(name: "เฟรนช์ฟรายส์ (กลาง)", calories: 350, protein: 4, carbs: 45, fat: 18),
      FoodItem(name: "สลัดซีซาร์", calories: 450, protein: 15, carbs: 15, fat: 35),
      FoodItem(name: "กิมจิ (1 ถ้วย)", calories: 40, protein: 2, carbs: 8, fat: 0),
      FoodItem(name: "ข้าวยำเกาหลี (Bibimbap)", calories: 600, protein: 20, carbs: 80, fat: 15),
    ],
    "เมนูเส้น": [
      FoodItem(name: "ก๋วยเตี๋ยวเรือหมูน้ำตก", calories: 450, protein: 20, carbs: 55, fat: 15),
      FoodItem(name: "บะหมี่เกี๊ยวหมูแดง", calories: 480, protein: 18, carbs: 60, fat: 18),
      FoodItem(name: "บะหมี่แห้งหมูแดง", calories: 520, protein: 18, carbs: 65, fat: 22),
      FoodItem(name: "ราดหน้าหมูหมัก", calories: 400, protein: 15, carbs: 50, fat: 12),
      FoodItem(name: "ผัดซีอิ๊วหมู", calories: 680, protein: 22, carbs: 65, fat: 35),
      FoodItem(name: "ขนมจีนน้ำยาแกงไก่", calories: 380, protein: 15, carbs: 45, fat: 15),
      FoodItem(name: "ก๋วยจั๊บน้ำข้น", calories: 420, protein: 20, carbs: 50, fat: 15),
      FoodItem(name: "ผัดมาม่าหมูสับ", calories: 550, protein: 15, carbs: 60, fat: 25),
      FoodItem(name: "เย็นตาโฟ", calories: 450, protein: 18, carbs: 60, fat: 12),
    ],
    "กับข้าว/แกง": [
      FoodItem(name: "ต้มยำกุ้ง (น้ำข้น)", calories: 320, protein: 25, carbs: 10, fat: 20),
      FoodItem(name: "แกงเขียวหวานไก่", calories: 480, protein: 20, carbs: 15, fat: 38),
      FoodItem(name: "แกงส้มชะอมกุ้ง", calories: 280, protein: 22, carbs: 15, fat: 12),
      FoodItem(name: "พะแนงหมู", calories: 450, protein: 25, carbs: 10, fat: 35),
      FoodItem(name: "มัสมั่นไก่", calories: 600, protein: 25, carbs: 30, fat: 40),
      FoodItem(name: "หมูทอดกระเทียม", calories: 450, protein: 25, carbs: 5, fat: 35),
      FoodItem(name: "ผัดผักบุ้งไฟแดง", calories: 180, protein: 3, carbs: 10, fat: 15),
      FoodItem(name: "ส้มตำไทย", calories: 120, protein: 3, carbs: 20, fat: 2),
      FoodItem(name: "ลาบหมู", calories: 150, protein: 18, carbs: 8, fat: 6),
      FoodItem(name: "น้ำตกหมู", calories: 180, protein: 20, carbs: 8, fat: 10),
      FoodItem(name: "ไก่ย่าง (1 น่อง)", calories: 160, protein: 18, carbs: 0, fat: 10),
      FoodItem(name: "คอหมูย่าง", calories: 350, protein: 20, carbs: 2, fat: 30),
      FoodItem(name: "ไข่พะโล้ (1 ถ้วย)", calories: 280, protein: 14, carbs: 12, fat: 18),
    ],
    "สายคลีน/สุขภาพ": [
      FoodItem(name: "อกไก่ย่าง (100g)", calories: 165, protein: 31, carbs: 0, fat: 3),
      FoodItem(name: "อกไก่นึ่งสมุนไพร", calories: 150, protein: 30, carbs: 0, fat: 2),
      FoodItem(name: "ไข่ต้ม (1 ฟอง)", calories: 70, protein: 6, carbs: 1, fat: 5),
      FoodItem(name: "ไข่ตุ๋น", calories: 120, protein: 10, carbs: 2, fat: 8),
      FoodItem(name: "สลัดผักทูน่า", calories: 180, protein: 25, carbs: 10, fat: 5),
      FoodItem(name: "สลัดอกไก่", calories: 250, protein: 30, carbs: 15, fat: 8),
      FoodItem(name: "ข้าวกล้อง (1 ทัพพี)", calories: 80, protein: 2, carbs: 18, fat: 1),
      FoodItem(name: "ข้าวไรซ์เบอร์รี่ (1 ทัพพี)", calories: 85, protein: 2, carbs: 19, fat: 1),
      FoodItem(name: "มันนึ่ง (1 หัวกลาง)", calories: 120, protein: 1, carbs: 28, fat: 0),
      FoodItem(name: "ฟักทองนึ่ง (1 ชิ้น)", calories: 80, protein: 2, carbs: 18, fat: 0),
      FoodItem(name: "ปลาแซลมอนย่าง (100g)", calories: 200, protein: 22, carbs: 0, fat: 12),
      FoodItem(name: "ปลากะพงนึ่งมะนาว", calories: 150, protein: 25, carbs: 5, fat: 2),
      FoodItem(name: "นมจืด (1 กล่อง)", calories: 130, protein: 8, carbs: 10, fat: 7),
      FoodItem(name: "น้ำเต้าหู้ (หวานน้อย)", calories: 100, protein: 8, carbs: 10, fat: 3),
      FoodItem(name: "กรีกโยเกิร์ต", calories: 120, protein: 10, carbs: 8, fat: 0),
    ],
    "ของหวาน/ผลไม้": [
      FoodItem(name: "ข้าวเหนียวมะม่วง", calories: 450, protein: 5, carbs: 80, fat: 12),
      FoodItem(name: "บัวลอยไข่หวาน", calories: 380, protein: 4, carbs: 60, fat: 15),
      FoodItem(name: "ลอดช่องน้ำกะทิ", calories: 300, protein: 2, carbs: 50, fat: 10),
      FoodItem(name: "ไอศกรีมกะทิ", calories: 200, protein: 2, carbs: 25, fat: 10),
      FoodItem(name: "เค้กช็อกโกแลต (1 ชิ้น)", calories: 400, protein: 5, carbs: 50, fat: 20),
      FoodItem(name: "กล้วยหอม (1 ลูก)", calories: 120, protein: 1, carbs: 27, fat: 0),
      FoodItem(name: "ฝรั่ง (1 ลูก)", calories: 60, protein: 2, carbs: 14, fat: 0),
      FoodItem(name: "แอปเปิ้ล (1 ลูก)", calories: 52, protein: 0, carbs: 14, fat: 0),
      FoodItem(name: "แตงโม (1 ชิ้น)", calories: 30, protein: 0, carbs: 8, fat: 0),
      FoodItem(name: "มะละกอสุก (1 ชิ้น)", calories: 50, protein: 1, carbs: 12, fat: 0),
      FoodItem(name: "ทุเรียน (1 พู)", calories: 160, protein: 1, carbs: 30, fat: 5),
    ],
    "เครื่องดื่ม": [
      FoodItem(name: "น้ำเปล่า", calories: 0, protein: 0, carbs: 0, fat: 0),
      FoodItem(name: "กาแฟดำ (ไม่หวาน)", calories: 10, protein: 0, carbs: 2, fat: 0),
      FoodItem(name: "เอสเพรสโซ่เย็น", calories: 180, protein: 2, carbs: 25, fat: 8),
      FoodItem(name: "ลาเต้เย็น (หวานน้อย)", calories: 150, protein: 5, carbs: 15, fat: 8),
      FoodItem(name: "ชาไทยเย็น", calories: 320, protein: 2, carbs: 45, fat: 15),
      FoodItem(name: "ชาเขียวนม", calories: 300, protein: 4, carbs: 40, fat: 12),
      FoodItem(name: "ชานมไข่มุก", calories: 350, protein: 2, carbs: 60, fat: 10),
      FoodItem(name: "น้ำส้มคั้น", calories: 120, protein: 1, carbs: 28, fat: 0),
      FoodItem(name: "โค้ก (1 กระป๋อง)", calories: 140, protein: 0, carbs: 35, fat: 0),
      FoodItem(name: "โค้กซีโร่", calories: 0, protein: 0, carbs: 0, fat: 0),
    ],
  };

  List<FoodItem> get _allFoodsFlat {
    List<FoodItem> all = [];
    _foodDatabase.forEach((key, value) => all.addAll(value));
    return all;
  }

  List<FoodItem> get _displayFoods {
    List<FoodItem> source = _selectedCategory == "ทั้งหมด" 
        ? _allFoodsFlat 
        : _foodDatabase[_selectedCategory] ?? [];
    
    if (_searchQuery.isEmpty) return source;
    return source.where((f) => f.name.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
  }

  List<String> get _categories => ["ทั้งหมด", ..._foodDatabase.keys];

  @override
  void initState() {
    super.initState();
    _model = GenerativeModel(model: 'gemini-2.5-flash', apiKey: _apiKey);
  }

  // 1. AI Search Logic
  Future<void> _searchWithAI() async {
    if (_searchQuery.trim().isEmpty) return;
    setState(() { _isSearchingAI = true; _aiResult = null; _aiError = null; });
    try {
      final prompt = """Analyze nutrition for "$_searchQuery". Return JSON: {"name": "food name", "calories": 0, "protein": 0, "carbs": 0, "fat": 0}""";
      final response = await _model.generateContent([Content.text(prompt)]);
      final text = response.text;
      if (text != null) {
        String cleanJson = text.replaceAll('```json', '').replaceAll('```', '').trim();
        int startIndex = cleanJson.indexOf('{');
        int endIndex = cleanJson.lastIndexOf('}');
        if (startIndex != -1 && endIndex != -1) {
          final data = jsonDecode(cleanJson.substring(startIndex, endIndex + 1));
          setState(() {
            _aiResult = FoodItem(
              name: data['name'] ?? _searchQuery,
              calories: _toInt(data['calories']),
              protein: _toInt(data['protein']),
              carbs: _toInt(data['carbs']),
              fat: _toInt(data['fat']),
            );
          });
        }
      }
    } catch (e) {
      setState(() => _aiError = "AI Busy");
    } finally {
      setState(() => _isSearchingAI = false);
    }
  }

  // 2. Custom Food Dialog (Style Update)
  void _showAddCustomFoodDialogFull() {
    final nameCtrl = TextEditingController();
    final calCtrl = TextEditingController();
    final pCtrl = TextEditingController();
    final cCtrl = TextEditingController();
    final fCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        elevation: 10,
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: _primaryColor.withOpacity(0.1), shape: BoxShape.circle),
                    child: Icon(Icons.edit_note_rounded, color: _primaryColor),
                  ),
                  const SizedBox(width: 12),
                  Text("Custom Food", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: _darkText)),
                ],
              ),
              const SizedBox(height: 24),
              _buildPremiumTextField(nameCtrl, "Food Name", Icons.restaurant_menu_rounded, isNumber: false),
              const SizedBox(height: 16),
              _buildPremiumTextField(calCtrl, "Calories", Icons.local_fire_department_rounded, suffix: "kcal"),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(child: _buildMacroInput(pCtrl, "Protein", "g", Colors.blue)),
                const SizedBox(width: 12),
                Expanded(child: _buildMacroInput(cCtrl, "Carbs", "g", Colors.orange)),
                const SizedBox(width: 12),
                Expanded(child: _buildMacroInput(fCtrl, "Fat", "g", Colors.purple)),
              ]),
              const SizedBox(height: 32),
              Row(children: [
                Expanded(child: TextButton(onPressed: () => Navigator.pop(context), style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)), child: Text("Cancel", style: TextStyle(color: _greyText, fontWeight: FontWeight.w700)))),
                const SizedBox(width: 12),
                Expanded(child: Container(decoration: BoxDecoration(gradient: LinearGradient(colors: [_primaryColor, _secondaryColor]), borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: _primaryColor.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))]), child: ElevatedButton(onPressed: () { if (nameCtrl.text.isEmpty || calCtrl.text.isEmpty) return; final newFood = FoodItem(name: nameCtrl.text, calories: int.tryParse(calCtrl.text) ?? 0, protein: int.tryParse(pCtrl.text) ?? 0, carbs: int.tryParse(cCtrl.text) ?? 0, fat: int.tryParse(fCtrl.text) ?? 0); Navigator.pop(context); Navigator.pop(context, newFood); }, style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))), child: const Text("Add", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)))))
              ])
            ],
          ),
        ),
      ),
    );
  }

  // 3. Premium Detail Sheet
  void _showFoodDetailSheet(FoodItem food) {
    final Map<String, double> units = {
      'จาน (Plate)': 1.0, 'ชาม (Bowl)': 1.2, 'ถ้วย (Cup)': 0.5,
      'ชิ้น (Piece)': 0.3, 'ทัพพี (Ladle)': 0.2, 'คำ (Bite)': 0.05, 'กล่อง (Box)': 1.0,
      'แก้ว (Glass)': 1.0, 'ขวด (Bottle)': 1.5,
    };
    String selectedUnit = 'จาน (Plate)';
    
    // Smart Select
    if (_selectedCategory == "เครื่องดื่ม") selectedUnit = 'แก้ว (Glass)';
    if (_selectedCategory.contains("หวาน") && (food.name.contains("ลูก") || food.name.contains("ผล"))) selectedUnit = 'คำ (Bite)'; // หรือตามบริบท
    
    double unitMultiplier = units[selectedUnit]!;
    double quantity = 1.0;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            double totalMultiplier = unitMultiplier * quantity;
            int cal = (food.calories * totalMultiplier).round();
            int p = (food.protein * totalMultiplier).round();
            int c = (food.carbs * totalMultiplier).round();
            int f = (food.fat * totalMultiplier).round();

            return Container(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 34),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(35)),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 40, spreadRadius: 10)],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)))),
                  const SizedBox(height: 24),
                  Text(food.name, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: _darkText, letterSpacing: -0.5), textAlign: TextAlign.center),
                  const SizedBox(height: 32),
                  Row(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Padding(padding: const EdgeInsets.only(bottom: 8), child: Icon(Icons.local_fire_department_rounded, color: Colors.orange.shade400, size: 32)),
                    const SizedBox(width: 8),
                    Text("$cal", style: TextStyle(fontSize: 64, fontWeight: FontWeight.w900, color: _primaryColor, height: 1)),
                    Padding(padding: const EdgeInsets.only(bottom: 12, left: 6), child: Text("kcal", style: TextStyle(color: _greyText, fontWeight: FontWeight.w700, fontSize: 16))),
                  ]),
                  const SizedBox(height: 32),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [_buildPremiumMacroPill("Protein", "${p}g", Colors.blue), _buildPremiumMacroPill("Carbs", "${c}g", Colors.orange), _buildPremiumMacroPill("Fats", "${f}g", Colors.redAccent)]),
                  const SizedBox(height: 30),
                  
                  // Unit Selector Card (Same Premium Style)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: const Color(0xFFF8F9FD), borderRadius: BorderRadius.circular(24), border: Border.all(color: Colors.grey.shade200)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text("SERVING SIZE", style: TextStyle(color: _greyText, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1)),
                      const SizedBox(height: 12),
                      Row(children: [
                        Expanded(flex: 4, child: Container(padding: const EdgeInsets.symmetric(horizontal: 12), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.grey.shade200, blurRadius: 4, offset: const Offset(0, 2))]), child: DropdownButtonHideUnderline(child: DropdownButton<String>(value: selectedUnit, icon: Icon(Icons.keyboard_arrow_down_rounded, color: _primaryColor), style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: _darkText), borderRadius: BorderRadius.circular(20), dropdownColor: Colors.white, elevation: 8, isExpanded: true, items: units.keys.map((String unit) { return DropdownMenuItem<String>(value: unit, child: Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Text(unit, overflow: TextOverflow.ellipsis))); }).toList(), onChanged: (String? newValue) { if (newValue != null) { HapticFeedback.lightImpact(); setSheetState(() { selectedUnit = newValue; unitMultiplier = units[newValue]!; }); } })))),
                        const SizedBox(width: 12),
                        Expanded(flex: 5, child: Container(padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.grey.shade200, blurRadius: 4, offset: const Offset(0, 2))]), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [_buildPortionButton(Icons.remove, () { if (quantity > 0.5) { HapticFeedback.selectionClick(); setSheetState(() => quantity -= 0.5); } }), Text("x ${quantity % 1 == 0 ? quantity.toInt() : quantity}", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: _primaryColor)), _buildPortionButton(Icons.add, () { HapticFeedback.selectionClick(); setSheetState(() => quantity += 0.5); })])))
                      ])
                    ]),
                  ),
                  const SizedBox(height: 32),
                  Container(width: double.infinity, decoration: BoxDecoration(gradient: LinearGradient(colors: [_primaryColor, _secondaryColor]), borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: _primaryColor.withOpacity(0.4), blurRadius: 12, offset: const Offset(0, 6))]), child: ElevatedButton(onPressed: () { HapticFeedback.mediumImpact(); String finalName = "${quantity % 1 == 0 ? quantity.toInt() : quantity} $selectedUnit - ${food.name}"; final adjustedFood = FoodItem(name: finalName, calories: cal, protein: p, carbs: c, fat: f); Navigator.pop(context); Navigator.pop(context, adjustedFood); }, style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent, padding: const EdgeInsets.symmetric(vertical: 18), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))), child: const Text("Add to Diary", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)))),
                ],
              ),
            );
          },
        );
      },
    );
  }

  int _toInt(dynamic val) { if (val is int) return val; if (val is double) return val.round(); if (val is String) return int.tryParse(val) ?? 0; return 0; }

  @override
  Widget build(BuildContext context) {
    // tr (Translation)
    final tr = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: _bgColor, // พื้นหลังสีเดียวกับ Dashboard
      body: SafeArea(
        child: Column(
          children: [
            // ================= Header Section (Premium) =================
            Container(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 10))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Bar: Back | Title | Add Custom
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildHeaderButton(Icons.arrow_back_ios_new, () => Navigator.pop(context)),
                      Text("Add ${widget.mealType}", style: TextStyle(color: _darkText, fontWeight: FontWeight.w900, fontSize: 20)),
                      _buildHeaderButton(Icons.add_rounded, _showAddCustomFoodDialogFull, isPrimary: true),
                    ],
                  ),
                  const SizedBox(height: 24),
                  
                  // Search Bar
                  TextField(
                    controller: _searchController,
                    onChanged: (val) { setState(() { _searchQuery = val; _aiResult = null; }); },
                    style: TextStyle(fontWeight: FontWeight.w600, color: _darkText),
                    decoration: InputDecoration(
                      hintText: "Search Thai food...",
                      hintStyle: TextStyle(color: Colors.grey.shade400, fontWeight: FontWeight.w500),
                      prefixIcon: Icon(Icons.search_rounded, color: _primaryColor),
                      filled: true, fillColor: _bgColor,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                  // Category Chips (Horizontal Scroll)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    child: Row(
                      children: _categories.map((category) {
                        final isSelected = _selectedCategory == category;
                        return Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: InkWell(
                            onTap: () {
                              HapticFeedback.lightImpact();
                              setState(() => _selectedCategory = category);
                            },
                            borderRadius: BorderRadius.circular(30),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                              decoration: BoxDecoration(
                                gradient: isSelected ? LinearGradient(colors: [_primaryColor, _secondaryColor]) : null,
                                color: isSelected ? null : Colors.white,
                                borderRadius: BorderRadius.circular(30),
                                border: Border.all(color: isSelected ? Colors.transparent : Colors.grey.shade200),
                                boxShadow: isSelected 
                                  ? [BoxShadow(color: _primaryColor.withOpacity(0.4), blurRadius: 8, offset: const Offset(0, 4))]
                                  : [],
                              ),
                              child: Text(
                                category,
                                style: TextStyle(
                                  color: isSelected ? Colors.white : _greyText,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),

            // ================= Food List Section =================
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(24),
                physics: const BouncingScrollPhysics(),
                children: [
                  if (_searchQuery.isNotEmpty && !_isSearchingAI && _aiResult == null) _buildAskAIButton(),
                  
                  if (_isSearchingAI) 
                    Center(child: Padding(padding: const EdgeInsets.all(32), child: CircularProgressIndicator(color: _primaryColor))),
                  
                  if (_aiResult != null) ...[
                    Padding(padding: const EdgeInsets.only(bottom: 12), child: Row(children: [Icon(Icons.auto_awesome, size: 18, color: _primaryColor), const SizedBox(width: 8), Text("AI Suggestion", style: TextStyle(color: _primaryColor, fontWeight: FontWeight.w800))])),
                    _buildFoodCard(_aiResult!, tr, isAi: true),
                    const Divider(height: 40),
                  ],

                  if (_displayFoods.isEmpty && _aiResult == null && !_isSearchingAI)
                    Center(child: Padding(padding: const EdgeInsets.only(top: 60), child: Column(children: [
                      Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.grey.shade100, blurRadius: 10)]), child: Icon(Icons.search_off_rounded, size: 40, color: Colors.grey.shade300)),
                      const SizedBox(height: 16), 
                      Text("No menu found", style: TextStyle(color: Colors.grey.shade400, fontWeight: FontWeight.w600)), 
                      const SizedBox(height: 8),
                      TextButton(onPressed: _showAddCustomFoodDialogFull, child: Text("Create custom food +", style: TextStyle(color: _primaryColor, fontWeight: FontWeight.w800)))
                    ])))
                  else
                    ..._displayFoods.map((food) => _buildFoodCard(food, tr)).toList(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Widget Components ---

  Widget _buildHeaderButton(IconData icon, VoidCallback onTap, {bool isPrimary = false}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isPrimary ? _primaryColor.withOpacity(0.1) : _bgColor,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(icon, color: isPrimary ? _primaryColor : Colors.black, size: 22),
      ),
    );
  }

  Widget _buildAskAIButton() {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      child: InkWell(
        onTap: () { HapticFeedback.mediumImpact(); _searchWithAI(); },
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(gradient: LinearGradient(colors: [_primaryColor, _secondaryColor]), borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: _primaryColor.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 6))]),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [const Icon(Icons.auto_awesome, color: Colors.white), const SizedBox(width: 12), Expanded(child: Text("Ask AI to analyze '$_searchQuery' ✨", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15), overflow: TextOverflow.ellipsis))]),
        ),
      ),
    );
  }

  Widget _buildFoodCard(FoodItem food, AppLocalizations tr, {bool isAi = false}) {
    IconData icon = Icons.restaurant_menu_rounded;
    Color iconColor = Colors.orange;
    
    if (_selectedCategory == "เครื่องดื่ม" || _selectedCategory.contains("หวาน") || food.name.contains("น้ำ") || food.name.contains("นม") || food.name.contains("กาแฟ")) { icon = Icons.local_drink_rounded; iconColor = Colors.blue; }
    else if (_selectedCategory == "เมนูเส้น") { icon = Icons.ramen_dining_rounded; iconColor = Colors.amber; }
    else if (_selectedCategory.contains("นานาชาติ")) { icon = Icons.fastfood_rounded; iconColor = Colors.redAccent; }
    else if (_selectedCategory.contains("คลีน")) { icon = Icons.spa_rounded; iconColor = Colors.green; }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: isAi ? Border.all(color: _primaryColor, width: 2) : null,
        boxShadow: [BoxShadow(color: Colors.grey.shade100, blurRadius: 10, offset: const Offset(0, 4))]
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () => _showFoodDetailSheet(food),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 56, height: 56,
                  decoration: BoxDecoration(
                    color: isAi ? _primaryColor.withOpacity(0.1) : iconColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(isAi ? Icons.auto_awesome : icon, color: isAi ? _primaryColor : iconColor, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(food.name, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: _darkText)),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          _badge("${food.calories} kcal", Colors.red),
                          const SizedBox(width: 6),
                          Text("P:${food.protein} C:${food.carbs} F:${food.fat}", style: TextStyle(fontSize: 11, color: _greyText, fontWeight: FontWeight.w600)),
                        ],
                      )
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: _primaryColor.withOpacity(0.1), shape: BoxShape.circle),
                  child: Icon(Icons.add_rounded, color: _primaryColor, size: 24),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _badge(String text, Color color) { return Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: color.withOpacity(0.08), borderRadius: BorderRadius.circular(8)), child: Text(text, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700))); }
  Widget _buildPremiumTextField(TextEditingController ctrl, String label, IconData icon, {bool isNumber = true, String? suffix}) { return Container(decoration: BoxDecoration(color: _bgColor, borderRadius: BorderRadius.circular(18)), child: TextField(controller: ctrl, keyboardType: isNumber ? TextInputType.number : TextInputType.text, style: TextStyle(fontWeight: FontWeight.w700, color: _darkText), decoration: InputDecoration(labelText: label, labelStyle: TextStyle(color: Colors.grey.shade500, fontWeight: FontWeight.w500), prefixIcon: Icon(icon, color: _primaryColor.withOpacity(0.5), size: 22), suffixText: suffix, suffixStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey), border: InputBorder.none, contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16)))); }
  Widget _buildMacroInput(TextEditingController ctrl, String label, String suffix, Color color) { return Container(decoration: BoxDecoration(color: color.withOpacity(0.05), borderRadius: BorderRadius.circular(18), border: Border.all(color: color.withOpacity(0.1))), child: Column(children: [TextField(controller: ctrl, textAlign: TextAlign.center, keyboardType: TextInputType.number, style: TextStyle(fontWeight: FontWeight.w900, color: color, fontSize: 18), decoration: InputDecoration(hintText: "0", hintStyle: TextStyle(color: color.withOpacity(0.3)), border: InputBorder.none, contentPadding: const EdgeInsets.only(top: 14, bottom: 4), isDense: true)), Padding(padding: const EdgeInsets.only(bottom: 14), child: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color.withOpacity(0.6))))])); }
  Widget _buildPortionButton(IconData icon, VoidCallback onTap) { return InkWell(onTap: onTap, borderRadius: BorderRadius.circular(12), child: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: _primaryColor.withOpacity(0.1), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: _primaryColor, size: 20))); }
  Widget _buildPremiumMacroPill(String label, String value, Color color) { return Expanded(child: Container(margin: const EdgeInsets.symmetric(horizontal: 6), padding: const EdgeInsets.symmetric(vertical: 16), decoration: BoxDecoration(color: color.withOpacity(0.08), borderRadius: BorderRadius.circular(20)), child: Column(children: [Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: color)), const SizedBox(height: 4), Text(label, style: TextStyle(fontSize: 12, color: color.withOpacity(0.8), fontWeight: FontWeight.w700))]))); }
}