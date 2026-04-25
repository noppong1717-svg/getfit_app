import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:convert';
import 'dart:async';
import 'dart:ui'; // ✅ จำเป็นสำหรับ Glassmorphism

import '../models/food_item.dart';
import '../models/workout_item.dart';
import '../utils/calculator.dart';
import '../services/firestore_service.dart';
import '../utils/app_localizations.dart'; 
import '../utils/snackbar_helper.dart';
import 'food_search_page.dart';
import 'add_workout_page.dart';
import 'profile_page.dart'; 
import 'ai_chat_page.dart'; 
import 'tracking_page.dart'; 
import 'notification_page.dart'; 
import 'food_result_page.dart'; 

class MainScaffold extends StatefulWidget {
  final String studentId;

  const MainScaffold({
    super.key,
    required this.studentId,
  });

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _selectedIndex = 0;
  DateTime _selectedDate = DateTime.now();

  double _weight = 60.0;
  double _height = 170.0;
  double _targetWeight = 55.0; 

  int _age = 25;
  String _gender = 'male';
  double _targetCalories = 2000.0;
  
  double _waist = 0;
  double _neck = 0;
  double _hip = 0;
  
  late int _targetProtein, _targetCarbs, _targetFat;
  List<WeightRecord> _weightHistory = [];
  String _studentName = FirebaseAuth.instance.currentUser?.displayName ?? "Student";
  
  int _waterGlasses = 0;
  Timer? _hydrationTimer;

  List<FoodItem> _breakfastList = [];
  List<FoodItem> _lunchList = [];
  List<FoodItem> _dinnerList = [];
  List<FoodItem> _snackList = [];
  
  List<WorkoutItem> _workoutList = [];

  List<FoodItem> get _allFoods => [..._breakfastList, ..._lunchList, ..._dinnerList, ..._snackList];
  int get _eatenCalories => _allFoods.fold(0, (sum, item) => sum + item.calories);
  int get _eatenProtein => _allFoods.fold(0, (sum, item) => sum + item.protein);
  int get _eatenCarbs => _allFoods.fold(0, (sum, item) => sum + item.carbs);
  int get _eatenFat => _allFoods.fold(0, (sum, item) => sum + item.fat);
  
  int get _burnedCalories => _workoutList.fold(0, (sum, item) => sum + item.caloriesBurned);

  static const String _apiKey = "AIzaSyAX15wBNN8bNKSnti13Xs7BjZczJ7X4khQ"; 
  late final GenerativeModel _visionModel;
  final ImagePicker _picker = ImagePicker();
  bool _isScanning = false;
  bool _isLoadingData = false;

  @override
  void initState() {
    super.initState();
    _recalculateMacros();
    _loadUserData();
    _loadDailyData(_selectedDate);
    _startHydrationReminder();

    _visionModel = GenerativeModel(
      model: 'gemini-2.5-flash',
      apiKey: _apiKey,
    );
  }

  @override
  void dispose() {
    _hydrationTimer?.cancel();
    super.dispose();
  }

  void _startHydrationReminder() {
    _hydrationTimer = Timer.periodic(const Duration(hours: 1), (timer) {
      if (_waterGlasses < 8) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: const [
                  Icon(Icons.water_drop, color: Colors.white),
                  SizedBox(width: 12),
                  Expanded(child: Text("Time to drink water! 💧 Stay hydrated.")),
                ],
              ),
              backgroundColor: const Color(0xFF64B5F6),
              duration: const Duration(seconds: 5),
              action: SnackBarAction(
                label: "Drink",
                textColor: Colors.white,
                onPressed: () => _updateWater(true),
              ),
            ),
          );
        }
      }
    });
  }

  Future<void> _loadDailyData(DateTime date) async {
    setState(() => _isLoadingData = true);
    _breakfastList.clear();
    _lunchList.clear();
    _dinnerList.clear();
    _snackList.clear();
    _workoutList.clear();
    _waterGlasses = 0;

    try {
      final dateStr = "${date.year}-${date.month}-${date.day}";
      final doc = await FirebaseFirestore.instance
          .collection('students')
          .doc(widget.studentId)
          .collection('daily_logs')
          .doc(dateStr)
          .get();

      if (doc.exists && doc.data() != null) {
        final data = doc.data()!;
        List<FoodItem> parseList(String key) {
          return (data[key] as List<dynamic>? ?? []).map((x) => FoodItem(
            name: x['name'],
            calories: x['calories'],
            protein: x['protein'],
            carbs: x['carbs'],
            fat: x['fat'],
          )).toList();
        }
        List<WorkoutItem> parseWorkout(String key) {
          return (data[key] as List<dynamic>? ?? []).map((x) => WorkoutItem(
            name: x['name'],
            durationMins: x['duration'],
            caloriesBurned: x['calories'],
          )).toList();
        }

        if (mounted) {
          setState(() {
            _breakfastList = parseList('breakfast');
            _lunchList = parseList('lunch');
            _dinnerList = parseList('dinner');
            _snackList = parseList('snack');
            _workoutList = parseWorkout('workouts');
            _waterGlasses = data['water'] ?? 0;
          });
        }
      }
    } catch (e) {
      print("Error loading data: $e");
    } finally {
      if (mounted) setState(() => _isLoadingData = false);
    }
  }

  Future<void> _saveDailyData() async {
    final dateStr = "${_selectedDate.year}-${_selectedDate.month}-${_selectedDate.day}";
    List<Map<String, dynamic>> serializeList(List<FoodItem> list) {
      return list.map((f) => {
        'name': f.name,
        'calories': f.calories,
        'protein': f.protein,
        'carbs': f.carbs,
        'fat': f.fat,
      }).toList();
    }
    List<Map<String, dynamic>> serializeWorkout(List<WorkoutItem> list) {
      return list.map((w) => {
        'name': w.name,
        'duration': w.durationMins,
        'calories': w.caloriesBurned,
      }).toList();
    }

    try {
      await FirebaseFirestore.instance
          .collection('students')
          .doc(widget.studentId)
          .collection('daily_logs')
          .doc(dateStr)
          .set({
            'breakfast': serializeList(_breakfastList),
            'lunch': serializeList(_lunchList),
            'dinner': serializeList(_dinnerList),
            'snack': serializeList(_snackList),
            'workouts': serializeWorkout(_workoutList),
            'water': _waterGlasses,
            'updatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
    } catch (e) {
      print("Error saving data: $e");
    }
  }

  void _onDateSelected(DateTime date) {
    setState(() {
      _selectedDate = date;
    });
    _loadDailyData(date);
  }

  void _loadUserData() async {
    final profile = await FirestoreService.getStudentProfile(widget.studentId);
    if (profile != null && mounted) {
      setState(() {
        _studentName = profile['name'] ?? FirebaseAuth.instance.currentUser?.displayName ?? 'Student';
        _weight = (profile['weight'] ?? 60).toDouble();
        _height = (profile['height'] ?? 170).toDouble();
        _age = profile['age'] ?? 25;
        _gender = profile['gender'] ?? 'male';
        _targetWeight = (profile['targetWeight'] ?? (_weight - 5)).toDouble();
        _targetCalories = (profile['targetCalories'] ?? 2000).toDouble();
        _waist = (profile['waist'] ?? 0).toDouble();
        _neck = (profile['neck'] ?? 0).toDouble();
        _hip = (profile['hip'] ?? 0).toDouble();
        _recalculateMacros();
      });
    }

    final historyData = await FirestoreService.getWeightHistory(widget.studentId);
    final List<WeightRecord> loadedRecords = historyData.map((data) => WeightRecord(date: data['date'], weight: data['weight'])).toList();
    
    if (loadedRecords.isEmpty) {
      loadedRecords.add(WeightRecord(date: DateTime.now(), weight: _weight));
      FirestoreService.addWeightRecord(widget.studentId, _weight);
    }
    
    if (mounted) setState(() => _weightHistory = loadedRecords);
  }

  void _recalculateMacros() {
    setState(() {
      _targetProtein = (_targetCalories * 0.35 / 4).round();
      _targetCarbs = (_targetCalories * 0.35 / 4).round();
      _targetFat = (_targetCalories * 0.30 / 9).round();
    });
  }
  
  void _manualUpdateMacros(int p, int c, int f) {
    setState(() { _targetProtein = p; _targetCarbs = c; _targetFat = f; _targetCalories = (p * 4.0) + (c * 4.0) + (f * 9.0); });
  }

  void _updateMeasurements(double w, double n, double h) async {
    setState(() {
      _waist = w;
      _neck = n;
      _hip = h;
    });
    try {
      await FirebaseFirestore.instance.collection('students').doc(widget.studentId).set({
        'waist': w,
        'neck': n,
        'hip': h,
      }, SetOptions(merge: true));
    } catch (e) {
      print("Error updating measurements: $e");
    }
  }

  void _updateWeight(double newWeight) async {
    await FirestoreService.addWeightRecord(widget.studentId, newWeight);
    await FirestoreService.submitReport(
        uid: widget.studentId,
        name: _studentName,
        calories: _eatenCalories,
        protein: _eatenProtein,
        weight: newWeight,
        foodLog: _allFoods.map((f) => {'menu': f.name, 'kcal': f.calories, 'time': DateTime.now().toString()}).toList()
    );

    setState(() {
      _weight = newWeight;
      _weightHistory.add(WeightRecord(date: DateTime.now(), weight: newWeight));
      final bmr = HealthCalculator.bmr(gender: _gender, weight: _weight, height: _height, age: _age);
      final tdee = HealthCalculator.tdee(bmr);
      _targetCalories = HealthCalculator.fatLossCalories(tdee);
      _recalculateMacros();
    });
  }

  void _updateTargetWeight(double newTarget) {
    setState(() {
      _targetWeight = newTarget;
    });
  }

  void _updateStats(double newWeight, double newHeight) { 
    setState(() { 
      _height = newHeight; 
      if (_weight != newWeight) _updateWeight(newWeight); 
    }); 
  }
  
  void _addFood(String mealType, [FoodItem? directItem]) async {
    void addToState(FoodItem item) {
      setState(() {
        if (mealType == 'Breakfast') _breakfastList.add(item);
        if (mealType == 'Lunch') _lunchList.add(item);
        if (mealType == 'Dinner') _dinnerList.add(item);
        if (mealType == 'Snack') _snackList.add(item);
      });
      _saveDailyData();
    }

    if (directItem != null) {
      addToState(directItem);
      SnackBarHelper.showSuccess(context, "Added ${directItem.name} to $mealType");
      return;
    }

    final FoodItem? selectedFood = await Navigator.push(context, MaterialPageRoute(builder: (_) => FoodSearchPage(mealType: mealType)));
    if (selectedFood != null) {
      addToState(selectedFood);
    }
  }

  void _addWorkout() async {
    final WorkoutItem? result = await Navigator.push(context, MaterialPageRoute(builder: (_) => const AddWorkoutPage()));
    if (result != null) {
      setState(() {
        _workoutList.add(result);
      });
      _saveDailyData();
      SnackBarHelper.showSuccess(context, "Added workout: ${result.name}");
    }
  }

  void _removeFood(String mealType, FoodItem food) {
    setState(() {
      if (mealType == 'Breakfast') _breakfastList.remove(food);
      if (mealType == 'Lunch') _lunchList.remove(food);
      if (mealType == 'Dinner') _dinnerList.remove(food);
      if (mealType == 'Snack') _snackList.remove(food);
    });
    _saveDailyData();
  }

  void _removeWorkout(WorkoutItem workout) {
    setState(() {
      _workoutList.remove(workout);
    });
    _saveDailyData();
  }

  void _updateWater(bool add) { 
    setState(() { 
      if (add) { 
        if (_waterGlasses < 12) _waterGlasses++; 
      } else { 
        if (_waterGlasses > 0) _waterGlasses--; 
      } 
    }); 
    _saveDailyData();
  }

  void _submitReportToCoach() async {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Sending data... ☁️"), duration: Duration(seconds: 1)));
    try {
      String finalName = _studentName;
      if (finalName == "Student" || finalName.isEmpty) {
         final user = FirebaseAuth.instance.currentUser;
         if (user?.displayName != null) finalName = user!.displayName!;
      }

      await FirestoreService.submitReport(
        uid: widget.studentId,
        name: finalName,
        calories: _eatenCalories,
        protein: _eatenProtein,
        weight: _weight,
        foodLog: _allFoods.map((f) => {'menu': f.name, 'kcal': f.calories, 'time': DateTime.now().toString()}).toList()
      );
      if (mounted) SnackBarHelper.showSuccess(context, "ส่งรายงานให้โค้ชเรียบร้อยแล้ว!");
    } catch (e) {
      if (mounted) SnackBarHelper.showError(context, "เกิดข้อผิดพลาด: $e");
    }
  }

  Future<void> _scanFoodWithAI() async {
    try {
      final XFile? image = await showModalBottomSheet<XFile?>(
        context: context,
        backgroundColor: Colors.transparent,
        builder: (context) => Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("AI Food Scanner 📸", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildOptionBtn(Icons.camera_alt, "Camera", () async => Navigator.pop(context, await _picker.pickImage(source: ImageSource.camera))),
                  _buildOptionBtn(Icons.photo_library, "Gallery", () async => Navigator.pop(context, await _picker.pickImage(source: ImageSource.gallery))),
                ],
              )
            ],
          ),
        ),
      );

      if (image == null) return;

      setState(() => _isScanning = true);
      showDialog(context: context, barrierDismissible: false, builder: (c) => const Center(child: CircularProgressIndicator(color: Colors.white)));

      final bytes = await image.readAsBytes();
      final content = [
        Content.multi([
          TextPart("Analyze this food image. Identify the dish. Return ONLY a JSON object: {\"name\": \"Food Name\", \"calories\": 0, \"protein\": 0, \"carbs\": 0, \"fat\": 0, \"ingredients\": [\"ing1\", \"ing2\"], \"prep_time\": \"15m\", \"tags\": [\"Tag\"]}"),
          DataPart('image/jpeg', bytes),
        ])
      ];

      final response = await _visionModel.generateContent(content);
      Navigator.pop(context); 
      setState(() => _isScanning = false);

      final text = response.text;
      if (text != null) {
        final cleanJson = text.replaceAll('```json', '').replaceAll('```', '').trim();
        final startIndex = cleanJson.indexOf('{');
        final endIndex = cleanJson.lastIndexOf('}');
        if (startIndex != -1 && endIndex != -1) {
          final jsonStr = cleanJson.substring(startIndex, endIndex + 1);
          final data = jsonDecode(jsonStr);
          
          final food = FoodItem(
            name: data['name'] ?? 'Unknown',
            calories: (data['calories'] as num).toInt(),
            protein: (data['protein'] as num).toInt(),
            carbs: (data['carbs'] as num).toInt(),
            fat: (data['fat'] as num).toInt(),
          );

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => FoodResultPage(
                imageFile: image,
                food: food,
                ingredients: List<String>.from(data['ingredients'] ?? []),
                prepTime: data['prep_time'] ?? "N/A",
                tags: List<String>.from(data['tags'] ?? []),
                onAdd: _addFood,
              ),
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted && _isScanning) Navigator.pop(context);
      setState(() => _isScanning = false);
      SnackBarHelper.showError(context, "AI Error: $e");
    }
  }

  Widget _buildOptionBtn(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 100,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: const Color(0xFFF6F8FA), borderRadius: BorderRadius.circular(16)),
        child: Column(children: [Icon(icon, size: 40, color: const Color(0xFF5B4BFF)), const SizedBox(height: 8), Text(label, style: const TextStyle(fontWeight: FontWeight.bold))]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      _DashboardPage(
        studentName: _studentName, studentId: widget.studentId, 
        targetCalories: _targetCalories, targetProtein: _targetProtein, targetCarbs: _targetCarbs, targetFat: _targetFat, 
        eatenCalories: _eatenCalories, eatenProtein: _eatenProtein, eatenCarbs: _eatenCarbs, eatenFat: _eatenFat, 
        burnedCalories: _burnedCalories,
        workoutList: _workoutList,
        waterGlasses: _waterGlasses,
        currentWeight: _weight, 
        targetWeight: _targetWeight,
        onAddFood: _addFood, onRemoveFood: _removeFood, 
        onAddWorkout: _addWorkout, onRemoveWorkout: _removeWorkout,
        onUpdateMacros: _manualUpdateMacros, onUpdateWater: _updateWater,
        onUpdateTargetWeight: _updateTargetWeight, 
        onSubmitReport: _submitReportToCoach, 
        breakfastList: _breakfastList, lunchList: _lunchList, dinnerList: _dinnerList, snackList: _snackList,
        selectedDate: _selectedDate,
        onDateSelected: _onDateSelected,
        isLoading: _isLoadingData,
      ),
      TrackingPage(records: _weightHistory, currentWeight: _weight, onAddWeight: _updateWeight, studentId: widget.studentId, studentName: _studentName),
      const AiChatPage(), 
      // ✅ เรียก ProfilePage แบบเต็มสูบ (แก้ Error ทั้งหมด)
      ProfilePage(
        username: _studentName, 
        weight: _weight, 
        height: _height, 
        age: _age, 
        gender: _gender, 
        targetProtein: _targetProtein, 
        targetCarbs: _targetCarbs, 
        targetFat: _targetFat,
        targetWeight: _targetWeight, // ✅ ส่ง targetWeight
        onUpdateStats: _updateStats, 
        onUpdateMacros: _manualUpdateMacros,
        onUpdateTargetWeight: _updateTargetWeight, // ✅ ส่งฟังก์ชันอัปเดตน้ำหนักเป้าหมาย
        waist: _waist,
        neck: _neck,
        hip: _hip,
        onUpdateMeasurements: _updateMeasurements, 
        onSubmitReport: _submitReportToCoach, // ✅ ส่งฟังก์ชันส่งรายงาน (ถ้าต้องการให้กดจาก Profile ได้)
      ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FA),
      extendBody: true,
      body: Stack(children: [pages[_selectedIndex]]),
      
      floatingActionButton: Container(
        width: 70, height: 70,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(colors: [Color(0xFF7F7FD5), Color(0xFF5B4BFF)], begin: Alignment.topLeft, end: Alignment.bottomRight),
          boxShadow: [BoxShadow(color: const Color(0xFF5B4BFF).withOpacity(0.4), blurRadius: 15, offset: const Offset(0, 8))],
        ),
        child: FloatingActionButton(
          onPressed: _scanFoodWithAI,
          backgroundColor: Colors.transparent,
          elevation: 0,
          shape: const CircleBorder(),
          child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 32),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,

      bottomNavigationBar: Container(
        margin: const EdgeInsets.only(bottom: 20, left: 20, right: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 20, offset: const Offset(0, 10))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: BottomAppBar(
            elevation: 0,
            color: Colors.white,
            shape: const CircularNotchedRectangle(),
            notchMargin: 8,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            height: 70,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _navItem(Icons.grid_view_rounded, 0, "Home"),
                _navItem(Icons.show_chart_rounded, 1, "Track"),
                const SizedBox(width: 40),
                _navItem(Icons.auto_awesome, 2, "AI Chat"),
                _navItem(Icons.person_rounded, 3, "Profile"),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _navItem(IconData icon, int index, String label) {
    final isSelected = _selectedIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedIndex = index),
        borderRadius: BorderRadius.circular(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF5B4BFF).withOpacity(0.1) : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: isSelected ? const Color(0xFF5B4BFF) : Colors.grey.shade400, size: 26),
            ),
            if (isSelected)
              Padding(padding: const EdgeInsets.only(top: 2), child: Text(label, style: const TextStyle(color: Color(0xFF5B4BFF), fontSize: 10, fontWeight: FontWeight.bold))),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 🏠 Dashboard (Ultimate Fixed Version)
// ---------------------------------------------------------------------------
class _DashboardPage extends StatelessWidget {
  final String studentName;
  final String studentId;
  final double targetCalories;
  final int targetProtein, targetCarbs, targetFat, eatenCalories, eatenProtein, eatenCarbs, eatenFat, waterGlasses;
  
  final int burnedCalories;
  final List<WorkoutItem> workoutList;
  
  final double currentWeight;
  final double targetWeight;

  final Function(String, [FoodItem?]) onAddFood;
  final Function(String, FoodItem) onRemoveFood;
  final Function(int p, int c, int f) onUpdateMacros;
  final Function(bool) onUpdateWater;
  final Function(double) onUpdateTargetWeight; 
  final VoidCallback onSubmitReport;
  
  final VoidCallback onAddWorkout;
  final Function(WorkoutItem) onRemoveWorkout;

  final List<FoodItem> breakfastList, lunchList, dinnerList, snackList;
  final DateTime selectedDate;
  final Function(DateTime) onDateSelected;
  final bool isLoading;

  const _DashboardPage({
    super.key,
    required this.studentName, required this.studentId, required this.targetCalories, required this.targetProtein, required this.targetCarbs, required this.targetFat, required this.eatenCalories, required this.eatenProtein, required this.eatenCarbs, required this.eatenFat, required this.waterGlasses, required this.onAddFood, required this.onRemoveFood, required this.onUpdateMacros, required this.onUpdateWater, required this.onSubmitReport, required this.breakfastList, required this.lunchList, required this.dinnerList, required this.snackList, required this.selectedDate, required this.onDateSelected, this.isLoading = false,
    required this.burnedCalories,
    required this.workoutList,
    required this.onAddWorkout,
    required this.onRemoveWorkout,
    required this.currentWeight,
    required this.targetWeight,
    required this.onUpdateTargetWeight,
  });

  final Color _primaryColor = const Color(0xFF5B4BFF);
  final Color _bgColor = const Color(0xFFF8F9FD); 
  final Color _darkText = const Color(0xFF1E293B);
  final Color _greyText = const Color(0xFF94A3B8);
  
  final Color _carbColor = const Color(0xFFFFB74D);
  final Color _protColor = const Color(0xFF64B5F6);
  final Color _fatColor = const Color(0xFFE57373);

  @override
  Widget build(BuildContext context) {
    // โค้ดส่วน build dashboard ที่ยาวๆ (ผมรวมไว้ให้ครบแล้วในไฟล์นี้)
    // ...
    final tr = AppLocalizations.of(context);
    final caloriesLeft = (targetCalories + burnedCalories - eatenCalories).toInt();
    final progress = (targetCalories + burnedCalories) == 0 ? 0.0 : (eatenCalories / (targetCalories + burnedCalories)).clamp(0.0, 1.0);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: _primaryColor, width: 2)),
                      child: CircleAvatar(radius: 20, backgroundColor: _primaryColor, child: Text(studentName.isNotEmpty ? studentName[0].toUpperCase() : "S", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16))),
                    ),
                    const SizedBox(width: 12),
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text("Hello, $studentName 👋", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: _darkText, letterSpacing: -0.5)), Text(tr.get('todays_plan'), style: TextStyle(color: _greyText, fontSize: 12, fontWeight: FontWeight.w600))]),
                  ],
                ),
                StreamBuilder<QuerySnapshot>(
                  stream: FirestoreService.getUserNotifications(studentId),
                  builder: (context, snapshot) {
                    bool hasUnread = false;
                    if (snapshot.hasData) hasUnread = snapshot.data!.docs.any((doc) => (doc.data() as Map<String, dynamic>)['isRead'] == false);
                    return GestureDetector(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => NotificationPage(studentId: studentId))), child: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: Colors.grey.shade200, blurRadius: 8, offset: const Offset(0, 3))]), child: Stack(children: [Icon(Icons.notifications_none_rounded, color: _darkText, size: 22), if (hasUnread) Positioned(right: 1, top: 1, child: Container(width: 7, height: 7, decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle)))],)));
                  }
                )
              ],
            ),
            const SizedBox(height: 24),

            // 2. Date Strip
            _buildDateStrip(),
            const SizedBox(height: 24),

            // 3. Submit Report Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF00C9A7), Color(0xFF00E6C3)], begin: Alignment.topLeft, end: Alignment.bottomRight), borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: const Color(0xFF00C9A7).withOpacity(0.3), blurRadius: 16, offset: const Offset(0, 8))]),
              child: Row(
                children: [
                  Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle), child: const Icon(Icons.send_rounded, color: Colors.white, size: 24)),
                  const SizedBox(width: 16),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(tr.get('send_report'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)), const SizedBox(height: 4), Text(tr.get('send_desc'), style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 12, fontWeight: FontWeight.w500))])),
                  ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: const Color(0xFF00C9A7), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), elevation: 0, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10)), onPressed: onSubmitReport, child: Text(tr.get('submit'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)))
                ],
              ),
            ),
            const SizedBox(height: 28),

            // 4. Calories & Macros Card
            Stack(
              children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(32), boxShadow: [BoxShadow(color: _primaryColor.withOpacity(0.08), blurRadius: 24, offset: const Offset(0, 12), spreadRadius: -4)]),
                  child: Column(
                    children: [
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text("Calories & Macros", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: _darkText)), GestureDetector(onTap: () => _showEditTargetsDialog(context), child: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: const Color(0xFFF8F9FD), shape: BoxShape.circle), child: Icon(Icons.edit_rounded, size: 16, color: _primaryColor)))]),
                      const SizedBox(height: 32),
                      Stack(alignment: Alignment.center, children: [
                        SizedBox(width: 180, height: 180, child: CircularProgressIndicator(value: 1, strokeWidth: 16, color: const Color(0xFFF8F9FD).withOpacity(0.8))), 
                        SizedBox(width: 180, height: 180, child: CircularProgressIndicator(value: progress, strokeWidth: 16, color: caloriesLeft < 0 ? const Color(0xFFFF4757) : _primaryColor, strokeCap: StrokeCap.round)), 
                        Column(mainAxisSize: MainAxisSize.min, children: [
                          Icon(Icons.local_fire_department_rounded, color: Colors.orange.shade400, size: 32), 
                          const SizedBox(height: 4), 
                          Text("$caloriesLeft", style: TextStyle(fontSize: 42, fontWeight: FontWeight.w900, height: 1, color: _darkText, letterSpacing: -1)), 
                          Text("kcal left", style: TextStyle(fontSize: 14, color: _greyText, fontWeight: FontWeight.w700)),
                          
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(color: _primaryColor.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                            child: Text("Eaten: $eatenCalories kcal", style: TextStyle(color: _primaryColor, fontSize: 12, fontWeight: FontWeight.bold)),
                          ),
                          if(burnedCalories > 0)
                            Container(margin: const EdgeInsets.only(top: 4), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: const Color(0xFFFFF3E0), borderRadius: BorderRadius.circular(16)), child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.whatshot_rounded, size: 12, color: Colors.orange.shade800), const SizedBox(width: 4), Text("Burned $burnedCalories", style: TextStyle(fontSize: 11, color: Colors.orange.shade900, fontWeight: FontWeight.w800))]))
                        ])
                      ]),
                      const SizedBox(height: 36),
                      Row(children: [_buildCapsuleMacroItem("Carbs", eatenCarbs, targetCarbs, _carbColor), const SizedBox(width: 12), _buildCapsuleMacroItem("Protein", eatenProtein, targetProtein, _protColor), const SizedBox(width: 12), _buildCapsuleMacroItem("Fat", eatenFat, targetFat, _fatColor)])
                    ],
                  ),
                ),
                if (isLoading) Positioned.fill(child: Container(decoration: BoxDecoration(color: Colors.white.withOpacity(0.8), borderRadius: BorderRadius.circular(32)), child: const Center(child: CircularProgressIndicator())))
              ],
            ),
            const SizedBox(height: 28),

            // 🔥 Timeline Prediction
            if (!isLoading) ...[
              _buildTimelinePrediction(context),
              const SizedBox(height: 28),
            ],

            // 💧 Premium Water Tracker
            if (!isLoading) ...[
              Builder(builder: (context) {
                  int glassSize = 250; 
                  int currentMl = waterGlasses * glassSize;
                  int targetMl = 3000;
                  double progress = (currentMl / targetMl).clamp(0.0, 1.0);
                  double currentLiters = currentMl / 1000.0;

                  return Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: Colors.blue.withOpacity(0.1), blurRadius: 15, offset: const Offset(0, 5))]),
                    child: Column(children: [
                      Row(children: [Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.lightBlue.shade50, shape: BoxShape.circle), child: const Icon(Icons.water_drop, color: Colors.lightBlue, size: 24)), const SizedBox(width: 14), Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text("Water Intake", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: _darkText)), Text("Daily Goal 2.5 - 3 Liters", style: TextStyle(color: _greyText, fontSize: 12, fontWeight: FontWeight.w600))])]),
                      const SizedBox(height: 24),
                      Row(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [Text(currentLiters.toStringAsFixed(2), style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w900, color: Colors.blueAccent, height: 1)), const SizedBox(width: 8), Text("L", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: _greyText))]),
                      const SizedBox(height: 20),
                      Stack(children: [Container(height: 20, width: double.infinity, decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(10))), FractionallySizedBox(widthFactor: progress, child: Container(height: 20, decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF4FC3F7), Color(0xFF29B6F6)]), borderRadius: BorderRadius.circular(10), boxShadow: [BoxShadow(color: Colors.blue.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4))])))]),
                      const SizedBox(height: 24),
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [InkWell(onTap: () => onUpdateWater(false), borderRadius: BorderRadius.circular(16), child: Container(width: 50, height: 50, decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(16)), child: Icon(Icons.remove_rounded, color: Colors.grey.shade600))), Expanded(child: InkWell(onTap: () => onUpdateWater(true), borderRadius: BorderRadius.circular(16), child: Container(height: 50, margin: const EdgeInsets.symmetric(horizontal: 16), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF29B6F6), Color(0xFF0288D1)]), borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.blue.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5))]), child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.add_rounded, color: Colors.white), SizedBox(width: 8), Text("+ 250 ml", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16))]))))])
                    ]),
                  );
              }),
              const SizedBox(height: 28),
            ],

            // 6. Workouts Section
            if (!isLoading) ...[
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text("Workouts", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: _darkText)), InkWell(onTap: onAddWorkout, borderRadius: BorderRadius.circular(12), child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(color: _primaryColor.withOpacity(0.1), borderRadius: BorderRadius.circular(12)), child: Row(children: [Icon(Icons.add_rounded, size: 16, color: _primaryColor), const SizedBox(width: 4), Text("Log", style: TextStyle(color: _primaryColor, fontWeight: FontWeight.bold, fontSize: 12))])))]),
              const SizedBox(height: 16),
              if (workoutList.isEmpty) Container(width: double.infinity, padding: const EdgeInsets.all(24), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.grey.shade100)), child: Column(children: [Icon(Icons.directions_run_rounded, size: 40, color: Colors.grey.shade200), const SizedBox(height: 12), Text("No workouts yet", style: TextStyle(color: _greyText, fontWeight: FontWeight.bold, fontSize: 13)), const SizedBox(height: 4), Text("Let's get moving!", style: TextStyle(color: _greyText, fontSize: 11))])) 
              else ListView.separated(physics: const NeverScrollableScrollPhysics(), shrinkWrap: true, itemCount: workoutList.length, separatorBuilder: (c, i) => const SizedBox(height: 12), itemBuilder: (context, index) { return _buildPremiumWorkoutCard(workoutList[index]); }),
              const SizedBox(height: 28),
            ],

            // 7. Meals List
            if (isLoading) const Center(child: CircularProgressIndicator()) else ...[
              Text(tr.get('meals'), style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: _darkText)),
              const SizedBox(height: 16),
              _mealCard(context, tr.get('breakfast'), "Breakfast", breakfastList, onAddFood, onRemoveFood),
              _mealCard(context, tr.get('lunch'), "Lunch", lunchList, onAddFood, onRemoveFood),
              _mealCard(context, tr.get('dinner'), "Dinner", dinnerList, onAddFood, onRemoveFood),
              _mealCard(context, tr.get('snack'), "Snack", snackList, onAddFood, onRemoveFood),
            ]
          ],
        ),
      ),
    );
  }

  // ✅ [FIXED] ฟังก์ชัน Helper ย้ายมาอยู่ใน _DashboardPage แล้ว (ไม่แดงแน่นอน)
  
  Widget _buildDateStrip() {
    final now = DateTime.now();
    final dates = List.generate(14, (index) => now.subtract(Duration(days: 6 - index)));
    final daysOfWeek = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: dates.map((date) {
          final isSelected = date.year == selectedDate.year && date.month == selectedDate.month && date.day == selectedDate.day;
          return GestureDetector(
            onTap: () => onDateSelected(date),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isSelected ? _primaryColor : Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: isSelected ? null : Border.all(color: Colors.grey.shade200),
                boxShadow: isSelected ? [BoxShadow(color: _primaryColor.withOpacity(0.4), blurRadius: 10, offset: const Offset(0, 5))] : [],
              ),
              child: Column(
                children: [
                  Text(daysOfWeek[date.weekday - 1], style: TextStyle(fontSize: 11, color: isSelected ? Colors.white70 : _greyText, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text("${date.day}", style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: isSelected ? Colors.white : _darkText)),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _mealCard(BuildContext context, String displayTitle, String dbKey, List<FoodItem> items, Function(String, [FoodItem?]) onAdd, Function(String, FoodItem) onRemove) {
    int totalMealCal = items.fold(0, (sum, item) => sum + item.calories);
    
    List<Color> themeGradient = [Colors.teal.shade300, Colors.teal];
    IconData themeIcon = Icons.cookie_rounded;
    Color shadowColor = Colors.teal.withOpacity(0.3);

    if (dbKey.contains("Breakfast")) {
      themeGradient = [const Color(0xFFFFD54F), const Color(0xFFFFB300)];
      themeIcon = Icons.wb_sunny_rounded;
      shadowColor = const Color(0xFFFFB300).withOpacity(0.3);
    }
    if (dbKey.contains("Lunch")) {
      themeGradient = [const Color(0xFFEF5350), const Color(0xFFC62828)];
      themeIcon = Icons.local_fire_department_rounded;
      shadowColor = const Color(0xFFC62828).withOpacity(0.3);
    }
    if (dbKey.contains("Dinner")) {
      themeGradient = [const Color(0xFF7E57C2), const Color(0xFF512DA8)];
      themeIcon = Icons.nights_stay_rounded;
      shadowColor = const Color(0xFF512DA8).withOpacity(0.3);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(color: Colors.grey.shade200.withOpacity(0.8), blurRadius: 20, offset: const Offset(0, 8), spreadRadius: 2),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: themeGradient, begin: Alignment.topLeft, end: Alignment.bottomRight),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [BoxShadow(color: shadowColor, blurRadius: 12, offset: const Offset(0, 4))],
                  ),
                  child: Icon(themeIcon, color: Colors.white, size: 26),
                ),
                const SizedBox(width: 18),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(displayTitle, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 19, color: _darkText, letterSpacing: -0.5)),
                    const SizedBox(height: 4),
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(text: totalMealCal > 0 ? "$totalMealCal" : "0", style: TextStyle(color: themeGradient[1], fontWeight: FontWeight.w900, fontSize: 16)),
                          TextSpan(text: " kcal", style: TextStyle(color: _greyText, fontWeight: FontWeight.w600, fontSize: 13)),
                        ]
                      ),
                    )
                  ],
                ),
                const Spacer(),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => _showAddFoodModal(context, dbKey),
                    borderRadius: BorderRadius.circular(30),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: _bgColor,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.add_rounded, color: themeGradient[1], size: 20),
                          const SizedBox(width: 4),
                          Text("Add", style: TextStyle(color: themeGradient[1], fontWeight: FontWeight.w800, fontSize: 13)),
                        ],
                      ),
                    ),
                  ),
                )
              ],
            ),
          ),
          
          if (items.isNotEmpty)
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
              itemCount: items.length,
              separatorBuilder: (c, i) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final food = items[index];
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F9FA),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(food.name, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: _darkText)),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Text("${food.calories}", style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: _darkText)),
                                Text(" kcal", style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: _greyText)),
                                Container(height: 12, width: 1, color: Colors.grey.shade300, margin: const EdgeInsets.symmetric(horizontal: 10)),
                                _buildMicroMacroDot(food.protein, _protColor, "P"),
                                const SizedBox(width: 8),
                                _buildMicroMacroDot(food.carbs, _carbColor, "C"),
                                const SizedBox(width: 8),
                                _buildMicroMacroDot(food.fat, _fatColor, "F"),
                              ],
                            )
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => onRemove(dbKey, food),
                        icon: Icon(Icons.remove_circle_outline_rounded, size: 22, color: Colors.red.shade300),
                        splashRadius: 20,
                      )
                    ],
                  ),
                );
              },
            )
          else
            GestureDetector(
              onTap: () => _showAddFoodModal(context, dbKey),
              child: Container(
                margin: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                padding: const EdgeInsets.symmetric(vertical: 30),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F9FA),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey.shade100, width: 2),
                ),
                child: Column(
                  children: [
                    Icon(Icons.format_list_bulleted_add, color: Colors.grey.shade300, size: 36),
                    const SizedBox(height: 12),
                    Text("Empty plate. Tap to add food.", style: TextStyle(color: _greyText, fontWeight: FontWeight.w600, fontSize: 13)),
                  ],
                ),
              ),
            )
        ],
      ),
    );
  }

  void _showAddFoodModal(BuildContext context, String mealType) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.85),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 30, spreadRadius: 5),
              ],
              border: Border(top: BorderSide(color: Colors.white.withOpacity(0.5), width: 1)),
            ),
            padding: EdgeInsets.fromLTRB(24, 16, 24, MediaQuery.of(context).padding.bottom + 24),
            child: Column(
              mainAxisSize: MainAxisSize.min, 
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)))),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Text("Add to $mealType", style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: _darkText)),
                    const Spacer(),
                    IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded), color: _greyText)
                  ],
                ),
                const SizedBox(height: 32),
                _buildPremiumActionBtn(
                  icon: Icons.search_rounded, 
                  label: "Search Food Database", 
                  subLabel: "Find from thousands of items",
                  color: Colors.blueAccent,
                  onTap: () {
                    Navigator.pop(context);
                    onAddFood(mealType);
                  }
                ),
                const SizedBox(height: 16),
                 _buildPremiumActionBtn(
                  icon: Icons.qr_code_scanner_rounded, 
                  label: "Scan Barcode (Coming Soon)", 
                  subLabel: "Quickly add packaged foods",
                  color: Colors.purpleAccent,
                  onTap: () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Feature coming soon!")));
                  },
                  isLocked: true
                ),
                 const SizedBox(height: 16),
                 _buildPremiumActionBtn(
                  icon: Icons.favorite_rounded, 
                  label: "My Favorites (Coming Soon)", 
                  subLabel: "Your frequent meals",
                  color: Colors.pinkAccent,
                   onTap: () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Feature coming soon!")));
                  },
                  isLocked: true
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPremiumActionBtn({required IconData icon, required String label, required String subLabel, required Color color, required VoidCallback onTap, bool isLocked = false}) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isLocked ? Colors.grey.shade100 : Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: isLocked ? Colors.transparent : Colors.grey.shade200),
            boxShadow: isLocked ? [] : [BoxShadow(color: Colors.grey.shade100, blurRadius: 10, offset: const Offset(0, 5))],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isLocked ? Colors.grey.shade300 : color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: isLocked ? Colors.grey : color, size: 24),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: isLocked ? Colors.grey : _darkText)),
                    const SizedBox(height: 4),
                    Text(subLabel, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: _greyText)),
                  ],
                ),
              ),
              if (isLocked) Icon(Icons.lock_rounded, color: Colors.grey.shade300, size: 20)
              else Icon(Icons.arrow_forward_ios_rounded, color: Colors.grey.shade300, size: 18)
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCapsuleMacroItem(String label, int value, int total, Color color) {
    double progress = (total == 0) ? 0 : (value / total).clamp(0.0, 1.0);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: _bgColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white, width: 2),
        ),
        child: Column(
          children: [
            Text(label, style: TextStyle(color: _greyText, fontSize: 11, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(text: "$value", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: _darkText)),
                  TextSpan(text: "g", style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: _greyText)),
                ]
              ),
            ),
            const SizedBox(height: 10),
            Stack(
              children: [
                Container(
                  height: 8,
                  decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(4)),
                ),
                FractionallySizedBox(
                  widthFactor: progress,
                  child: Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(4),
                      boxShadow: [BoxShadow(color: color.withOpacity(0.3), blurRadius: 3, offset: const Offset(0, 1))],
                    ),
                  ),
                )
              ]
            )
          ],
        ),
      ),
    );
  }

  Widget _buildPremiumWorkoutCard(WorkoutItem w) {
    IconData icon;
    List<Color> gradientColors;
    final nameLower = w.name.toLowerCase();
    
    if (nameLower.contains('run') || nameLower.contains('วิ่ง')) {
      icon = Icons.directions_run_rounded;
      gradientColors = [Colors.orange.shade400, Colors.deepOrange];
    } else if (nameLower.contains('walk') || nameLower.contains('เดิน')) {
      icon = Icons.directions_walk_rounded;
      gradientColors = [Colors.green.shade400, Colors.teal];
    } else if (nameLower.contains('cycl') || nameLower.contains('ปั่น') || nameLower.contains('bike')) {
      icon = Icons.directions_bike_rounded;
      gradientColors = [Colors.blue.shade400, Colors.blueAccent];
    } else if (nameLower.contains('swim') || nameLower.contains('ว่าย')) {
      icon = Icons.pool_rounded;
      gradientColors = [Colors.cyan.shade400, Colors.blue];
    } else if (nameLower.contains('weight') || nameLower.contains('เวท') || nameLower.contains('gym')) {
      icon = Icons.fitness_center_rounded;
      gradientColors = [Colors.red.shade400, Colors.redAccent];
    } else if (nameLower.contains('yoga') || nameLower.contains('โยคะ')) {
      icon = Icons.self_improvement_rounded;
      gradientColors = [Colors.purple.shade300, Colors.deepPurple];
    } else {
      icon = Icons.sports_gymnastics_rounded;
      gradientColors = [const Color(0xFF7F7FD5), const Color(0xFF5B4BFF)];
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.grey.shade100, blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: gradientColors, begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: gradientColors[0].withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))],
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(w.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: Color(0xFF2D3436))),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.access_time_rounded, size: 12, color: Color(0xFFA4B0BE)),
                    const SizedBox(width: 4),
                    Text("${w.durationMins} mins", style: const TextStyle(color: Color(0xFFA4B0BE), fontWeight: FontWeight.w600, fontSize: 12)),
                  ],
                )
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(color: Colors.orange.shade50, borderRadius: BorderRadius.circular(12)),
            child: Row(
              children: [
                const Icon(Icons.local_fire_department_rounded, size: 14, color: Colors.orange),
                const SizedBox(width: 4),
                Text("${w.caloriesBurned}", style: const TextStyle(fontWeight: FontWeight.w800, color: Colors.deepOrange, fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: () => onRemoveWorkout(w),
            icon: Icon(Icons.close_rounded, size: 18, color: Colors.grey.shade300),
            splashRadius: 20,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          )
        ],
      ),
    );
  }

  Widget _buildMicroMacroDot(int value, Color color, String label) {
    return Row(
      children: [
        Container(width: 6, height: 6, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text("$value$label", style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: _greyText)),
      ],
    );
  }

  Widget _buildTimelinePrediction(BuildContext context) {
    double diff = targetWeight - currentWeight;
    bool isGaining = diff > 0;
    bool isAchieved = diff.abs() < 0.1;

    String message = "🎉 Goal Achieved!";
    String dateStr = "You did it!";
    String bottomText = "Keep it up!";
    int daysLeft = 0;
    double progressValue = 1.0;

    if (!isAchieved) {
      double weightToChange = diff.abs();
      int totalCalNeeded = (weightToChange * 7700).toInt();
      int dailyCalDifference = 500;
      daysLeft = (totalCalNeeded / dailyCalDifference).ceil();

      DateTime goalDate = DateTime.now().add(Duration(days: daysLeft));
      const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      dateStr = "${goalDate.day} ${months[goalDate.month - 1]} ${goalDate.year}";

      message = isGaining ? "Estimated Goal Date 📈" : "Estimated Goal Date 📉";
      bottomText = isGaining
          ? "Gain ${weightToChange.toStringAsFixed(1)} kg"
          : "Lose ${weightToChange.toStringAsFixed(1)} kg";
      
      double initialDiff = 10.0;
      progressValue = (1.0 - (weightToChange / initialDiff)).clamp(0.05, 0.95);
    }

    final gradientColors = [const Color(0xFF6A11CB), const Color(0xFF2575FC)];
    final glowColor = const Color(0xFF4FACFE);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24), 
        boxShadow: [
          BoxShadow(
            color: gradientColors[0].withOpacity(0.4),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(color: Colors.white.withOpacity(0.1), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle),
                    child: const Icon(Icons.auto_awesome, color: Colors.white, size: 16)
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    "AI Projection",
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15, letterSpacing: 0.5),
                  ),
                ],
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => _showPremiumEditGoalDialog(context),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        Text(
                          "Goal: ${targetWeight.toStringAsFixed(1)}",
                          style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.edit_rounded, color: Colors.white70, size: 12),
                      ],
                    ),
                  ),
                ),
              )
            ],
          ),
          const SizedBox(height: 20),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded( 
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      message.toUpperCase(),
                      style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1),
                    ),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        dateStr,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 26, 
                          fontWeight: FontWeight.w900,
                          height: 1.0,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              if (daysLeft > 0)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, 4))]
                  ),
                  child: Text(
                    "$daysLeft Days", 
                    style: TextStyle(color: gradientColors[0], fontWeight: FontWeight.w800, fontSize: 12),
                  ),
                )
            ],
          ),
          const SizedBox(height: 20),

          Stack(
            children: [
              Container(
                height: 8, 
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              LayoutBuilder(
                builder: (context, constraints) {
                  return Container(
                    height: 8,
                    width: constraints.maxWidth * progressValue,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [glowColor.withOpacity(0.8), glowColor, Colors.white]),
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(color: glowColor.withOpacity(0.6), blurRadius: 10, offset: const Offset(0, 0), spreadRadius: 1)
                      ]
                    ),
                  );
                }
              ),
            ],
          ),
          const SizedBox(height: 10),

          Row(
            children: [
              Icon(isAchieved ? Icons.check_circle_rounded : Icons.info_outline_rounded, color: Colors.white70, size: 14),
              const SizedBox(width: 6),
              Text(
                bottomText,
                style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 11, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showPremiumEditGoalDialog(BuildContext context) {
    double newGoal = targetWeight;
    TextEditingController goalController = TextEditingController(text: targetWeight.toStringAsFixed(1));

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5), 
              child: Dialog(
                backgroundColor: Colors.transparent,
                insetPadding: const EdgeInsets.symmetric(horizontal: 24), 
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24), 
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: Colors.white, width: 1),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 20, spreadRadius: 5),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.track_changes_rounded, color: _primaryColor, size: 28),
                          const SizedBox(width: 10),
                          Text("Set New Goal", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: _darkText)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text("What is your target weight?", style: TextStyle(fontSize: 13, color: _greyText, fontWeight: FontWeight.w500)),
                      
                      const SizedBox(height: 24),
                      
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          SizedBox(
                            width: 100, 
                            child: TextField(
                              controller: goalController,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 36, fontWeight: FontWeight.w900, color: _darkText, height: 1), 
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                hintText: "00.0",
                                hintStyle: TextStyle(color: Colors.black12),
                                contentPadding: EdgeInsets.zero,
                              ),
                              onChanged: (val) => newGoal = double.tryParse(val) ?? targetWeight,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Text("kg", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: _greyText)),
                          ),
                        ],
                      ),
                      Container(height: 4, width: 120, decoration: BoxDecoration(color: _primaryColor.withOpacity(0.2), borderRadius: BorderRadius.circular(2))),
                      
                      const SizedBox(height: 28),

                      Row(
                        children: [
                          Expanded(
                            child: TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                              child: Text("Cancel", style: TextStyle(color: _greyText, fontWeight: FontWeight.w700, fontSize: 14)),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(colors: [_primaryColor, _primaryColor.withOpacity(0.8)]),
                                borderRadius: BorderRadius.circular(14),
                                boxShadow: [BoxShadow(color: _primaryColor.withOpacity(0.4), blurRadius: 10, offset: const Offset(0, 4))]
                              ),
                              child: ElevatedButton(
                                onPressed: () {
                                  onUpdateTargetWeight(newGoal); 
                                  Navigator.pop(ctx);
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                ),
                                child: const Text("Save", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
                              ),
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
        );
      },
    );
  }

  void _showEditTargetsDialog(BuildContext context) {
    int p = targetProtein;
    int c = targetCarbs;
    int f = targetFat;
    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            int totalCal = (p * 4) + (c * 4) + (f * 9);
            return Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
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
                          decoration: BoxDecoration(color: _primaryColor.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                          child: Icon(Icons.calculate, color: _primaryColor),
                        ),
                        const SizedBox(width: 12),
                        Text("Edit Daily Targets", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: _darkText)),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(16)),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text("Total: ", style: TextStyle(color: _greyText, fontWeight: FontWeight.w600)),
                          Text("$totalCal kcal", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: _darkText)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildModernInput("Protein (g)", p, Colors.blue, (val) => setStateDialog(() => p = val)),
                    const SizedBox(height: 12),
                    _buildModernInput("Carbs (g)", c, Colors.orange, (val) => setStateDialog(() => c = val)),
                    const SizedBox(height: 12),
                    _buildModernInput("Fat (g)", f, Colors.purple, (val) => setStateDialog(() => f = val)),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: _primaryColor, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), elevation: 0),
                        onPressed: () {
                          onUpdateMacros(p, c, f);
                          Navigator.pop(context);
                        },
                        child: const Text("Save Changes", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
                      ),
                    )
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildModernInput(String label, int value, Color color, Function(int) onChanged) {
    return TextField(
      controller: TextEditingController(text: value.toString()),
      keyboardType: TextInputType.number,
      style: TextStyle(fontWeight: FontWeight.w800, color: _darkText),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: color, fontWeight: FontWeight.w600),
        filled: true,
        fillColor: _bgColor,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      ),
      onChanged: (val) {
        final newVal = int.tryParse(val);
        if (newVal != null) onChanged(newVal);
      },
    );
  }
}