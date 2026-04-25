import 'package:flutter/material.dart';
import '../models/workout_item.dart';

class AddWorkoutPage extends StatefulWidget {
  const AddWorkoutPage({super.key});

  @override
  State<AddWorkoutPage> createState() => _AddWorkoutPageState();
}

class _AddWorkoutPageState extends State<AddWorkoutPage> {
  // Activity Data
  final List<Map<String, dynamic>> _activities = [
    {'name': 'Running', 'icon': Icons.directions_run_rounded, 'met': 10.0, 'color': Colors.orange},
    {'name': 'Walking', 'icon': Icons.directions_walk_rounded, 'met': 4.0, 'color': Colors.green},
    {'name': 'Cycling', 'icon': Icons.directions_bike_rounded, 'met': 8.0, 'color': Colors.blue},
    {'name': 'Swimming', 'icon': Icons.pool_rounded, 'met': 9.0, 'color': Colors.cyan},
    {'name': 'Weights', 'icon': Icons.fitness_center_rounded, 'met': 6.0, 'color': Colors.redAccent},
    {'name': 'Yoga', 'icon': Icons.self_improvement_rounded, 'met': 3.0, 'color': Colors.purple},
    {'name': 'HIIT', 'icon': Icons.flash_on_rounded, 'met': 12.0, 'color': Colors.amber},
    {'name': 'Other', 'icon': Icons.sports_handball_rounded, 'met': 5.0, 'color': Colors.grey},
  ];

  int _selectedIndex = 0;
  double _duration = 30.0; // นาที
  double _intensity = 1.0; // ความหนัก (0.8 - 1.2)

  // คำนวณแคลอรี่ (สูตร: MET * Duration * Intensity)
  int get _burnedCalories {
    double baseMet = _activities[_selectedIndex]['met'];
    return (baseMet * _duration * _intensity).round();
  }

  @override
  Widget build(BuildContext context) {
    final currentActivity = _activities[_selectedIndex];
    final Color themeColor = currentActivity['color'];

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FA),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // 1. Header ส่วนบน (แสดงแคลอรี่)
            Container(
              padding: const EdgeInsets.fromLTRB(24, 60, 24, 40),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(40)),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 10))],
              ),
              child: Column(
                children: [
                  // Navbar
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close_rounded, size: 28),
                      ),
                      const Text("Log Workout", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(width: 48), // Balance space
                    ],
                  ),
                  const SizedBox(height: 30),
                  
                  // Big Calorie Number
                  Column(
                    children: [
                      const Text("ESTIMATED BURN", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1)),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Icon(Icons.local_fire_department_rounded, color: themeColor, size: 40),
                          const SizedBox(width: 8),
                          Text(
                            "$_burnedCalories",
                            style: TextStyle(fontSize: 72, fontWeight: FontWeight.w900, color: themeColor, height: 1),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12, left: 8),
                            child: Text("kcal", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.grey.shade400)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // 2. Activity Selector (Horizontal Scroll)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Select Activity", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 110,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _activities.length,
                      separatorBuilder: (c, i) => const SizedBox(width: 16),
                      itemBuilder: (context, index) {
                        final item = _activities[index];
                        final isSelected = _selectedIndex == index;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedIndex = index),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 80,
                            decoration: BoxDecoration(
                              color: isSelected ? item['color'] : Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: isSelected 
                                ? [BoxShadow(color: (item['color'] as Color).withOpacity(0.4), blurRadius: 12, offset: const Offset(0, 6))]
                                : [BoxShadow(color: Colors.grey.shade100, blurRadius: 6, offset: const Offset(0, 2))],
                              border: Border.all(color: isSelected ? Colors.transparent : Colors.grey.shade200),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(item['icon'], size: 32, color: isSelected ? Colors.white : Colors.grey.shade400),
                                const SizedBox(height: 8),
                                Text(item['name'], style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: isSelected ? Colors.white : Colors.grey.shade600), maxLines: 1, overflow: TextOverflow.ellipsis),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // 3. Duration Slider & Input
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15, offset: const Offset(0, 5))],
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Duration", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(color: const Color(0xFFF5F6FA), borderRadius: BorderRadius.circular(12)),
                          child: Text("${_duration.toInt()} min", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: themeColor,
                        inactiveTrackColor: themeColor.withOpacity(0.1),
                        thumbColor: Colors.white,
                        overlayColor: themeColor.withOpacity(0.2),
                        trackHeight: 6,
                        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 14, elevation: 4),
                      ),
                      child: Slider(
                        value: _duration,
                        min: 5,
                        max: 180,
                        divisions: 35, // ขยับทีละ 5 นาที
                        onChanged: (val) => setState(() => _duration = val),
                      ),
                    ),
                    
                    const SizedBox(height: 24),
                    const Divider(height: 1),
                    const SizedBox(height: 24),

                    // Intensity Selector
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Intensity", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        Text(_intensity == 0.8 ? "Light" : _intensity == 1.0 ? "Moderate" : "Vigorous", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey.shade500)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        _buildIntensityBtn("Light", 0.8, Colors.green),
                        const SizedBox(width: 12),
                        _buildIntensityBtn("Moderate", 1.0, Colors.orange),
                        const SizedBox(width: 12),
                        _buildIntensityBtn("Heavy", 1.4, Colors.red),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 40),

            // 4. Save Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: themeColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    elevation: 10,
                    shadowColor: themeColor.withOpacity(0.4),
                  ),
                  onPressed: () {
                    final workout = WorkoutItem(
                      name: currentActivity['name'],
                      durationMins: _duration.toInt(),
                      caloriesBurned: _burnedCalories,
                    );
                    Navigator.pop(context, workout);
                  },
                  child: const Text("Save Workout", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildIntensityBtn(String label, double value, Color color) {
    bool isSelected = _intensity == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _intensity = value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? color : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isSelected ? Colors.transparent : Colors.grey.shade200),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isSelected ? Colors.white : Colors.grey.shade400,
            ),
          ),
        ),
      ),
    );
  }
}