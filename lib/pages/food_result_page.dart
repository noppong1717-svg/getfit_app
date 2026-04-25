import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart'; // ✅ ต้อง Import อันนี้
import 'dart:io'; 
import 'package:flutter/foundation.dart'; // ✅ ใช้เช็คว่าเป็น Web ไหม
import '../models/food_item.dart';

class FoodResultPage extends StatefulWidget {
  final XFile imageFile; // ✅ เปลี่ยนจาก File เป็น XFile เพื่อให้รับค่าจากหน้าแรกได้
  final FoodItem food;
  final List<String> ingredients;
  final String prepTime;
  final List<String> tags;
  final Function(String, FoodItem) onAdd;

  const FoodResultPage({
    super.key,
    required this.imageFile,
    required this.food,
    required this.ingredients,
    required this.prepTime,
    required this.tags,
    required this.onAdd,
  });

  @override
  State<FoodResultPage> createState() => _FoodResultPageState();
}

class _FoodResultPageState extends State<FoodResultPage> {
  double _portion = 1.0;

  final Color _accentColor = const Color(0xFF00C9A7);
  final Color _darkText = const Color(0xFF1A1A1A);
  final Color _softGrey = const Color(0xFFF4F6F8);

  int get _cal => (widget.food.calories * _portion).round();
  int get _prot => (widget.food.protein * _portion).round();
  int get _carbs => (widget.food.carbs * _portion).round();
  int get _fat => (widget.food.fat * _portion).round();

  void _updatePortion(bool increase) {
    setState(() {
      if (increase) {
        _portion += 0.5;
      } else {
        if (_portion > 0.5) _portion -= 0.5;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // 1. Image Header (ปรับให้รองรับทั้ง Web และ Mobile)
          Positioned(
            top: 0, left: 0, right: 0,
            height: MediaQuery.of(context).size.height * 0.55,
            child: kIsWeb 
                ? Image.network(widget.imageFile.path, fit: BoxFit.cover) // ✅ Web ใช้แบบนี้
                : Image.file(File(widget.imageFile.path), fit: BoxFit.cover), // ✅ Mobile ใช้แบบนี้
          ),
          
          // Back Button
          Positioned(
            top: 60, left: 24,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10)],
                ),
                child: Icon(Icons.arrow_back_ios_new, color: _darkText, size: 20),
              ),
            ),
          ),

          // 2. Content Sheet
          Positioned(
            top: MediaQuery.of(context).size.height * 0.5,
            left: 0, right: 0, bottom: 0,
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
                  
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(30, 24, 30, 120),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Tags
                          Wrap(
                            spacing: 8,
                            children: widget.tags.map((tag) => _buildModernTag(tag)).toList(),
                          ),
                          const SizedBox(height: 16),

                          // Title
                          Text(
                            widget.food.name,
                            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: _darkText, height: 1.2),
                          ),
                          const SizedBox(height: 24),

                          // Portion Control
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildModernPortionControl(),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text("Total Calories", style: TextStyle(fontSize: 12, color: Colors.grey.shade600, fontWeight: FontWeight.w600)),
                                  Text("$_cal kcal", style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: _darkText)),
                                ],
                              )
                            ],
                          ),
                          
                          const SizedBox(height: 32),
                          
                          // Nutrition Rings
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _buildPremiumMacroRing("Protein", "$_prot", "g", const Color(0xFF4E9AF1)),
                              _buildPremiumMacroRing("Carbs", "$_carbs", "g", const Color(0xFFF2C94C)),
                              _buildPremiumMacroRing("Fat", "$_fat", "g", const Color(0xFFEB5757)),
                            ],
                          ),

                          const SizedBox(height: 32),
                          Divider(color: Colors.grey.shade200),
                          const SizedBox(height: 24),
                          
                          _buildInfoSection("Ingredients", widget.ingredients.join(", ")),
                          const SizedBox(height: 24),
                          _buildInfoSection("Prep Time", widget.prepTime),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 3. Add Button
          Positioned(
            left: 30, right: 30, bottom: 40,
            child: ElevatedButton(
              onPressed: () => _showMealSelector(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: _accentColor,
                foregroundColor: _darkText,
                padding: const EdgeInsets.symmetric(vertical: 20),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                elevation: 10,
                shadowColor: _accentColor.withOpacity(0.5),
              ),
              child: const Text("Add to Diary", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
            ),
          ),
        ],
      ),
    );
  }

  // --- Widgets ย่อย ---

  Widget _buildModernTag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(color: _softGrey, borderRadius: BorderRadius.circular(20)),
      child: Text(text.toUpperCase(), style: TextStyle(color: Colors.grey.shade700, fontWeight: FontWeight.bold, fontSize: 10, letterSpacing: 0.5)),
    );
  }

  Widget _buildModernPortionControl() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      decoration: BoxDecoration(color: _softGrey, borderRadius: BorderRadius.circular(30)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _portionBtn(Icons.remove, () => _updatePortion(false)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Text(_portion % 1 == 0 ? "${_portion.toInt()}" : "$_portion", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: _darkText)),
          ),
          _portionBtn(Icons.add, () => _updatePortion(true)),
          const SizedBox(width: 8),
           Text("Serving", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.grey.shade600)),
           const SizedBox(width: 8),
        ],
      ),
    );
  }

  Widget _portionBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(padding: const EdgeInsets.all(8), decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle), child: Icon(icon, size: 18, color: _darkText)),
    );
  }

  Widget _buildPremiumMacroRing(String label, String value, String unit, Color color) {
    return Column(
      children: [
        SizedBox(
          width: 80, height: 80,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CircularProgressIndicator(value: 1.0, valueColor: AlwaysStoppedAnimation(color.withOpacity(0.15)), strokeWidth: 6),
              CircularProgressIndicator(value: 1.0, valueColor: AlwaysStoppedAnimation(color), strokeWidth: 6, strokeCap: StrokeCap.round),
              Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: _darkText, height: 1)), Text(unit, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey.shade500))]))
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey.shade700)),
      ],
    );
  }

  Widget _buildInfoSection(String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: _darkText)),
        const SizedBox(height: 8),
        Text(content, style: TextStyle(fontSize: 14, color: Colors.grey.shade600, height: 1.5)),
      ],
    );
  }

  void _showMealSelector(BuildContext context) {
    showModalBottomSheet(
      context: context, backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(30),
        decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(40))),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Add to Meal", style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
            const SizedBox(height: 24),
            Wrap(spacing: 12, runSpacing: 12, children: ["Breakfast", "Lunch", "Dinner", "Snack"].map((meal) => _mealButton(meal, ctx)).toList()),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _mealButton(String meal, BuildContext ctx) {
    return GestureDetector(
      onTap: () {
        final adjustedFood = FoodItem(name: widget.food.name, calories: _cal, protein: _prot, carbs: _carbs, fat: _fat);
        widget.onAdd(meal, adjustedFood);
        Navigator.pop(ctx);
        Navigator.pop(context);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        decoration: BoxDecoration(color: _softGrey, borderRadius: BorderRadius.circular(20)),
        child: Text(meal, style: TextStyle(fontWeight: FontWeight.w800, color: _darkText, fontSize: 16)),
      ),
    );
  }
}