// lib/models/workout_item.dart
class WorkoutItem {
  final String name;       // ชื่อกิจกรรม เช่น วิ่ง, โยคะ
  final int durationMins;  // ระยะเวลา (นาที)
  final int caloriesBurned;// แคลที่เผาผลาญ

  WorkoutItem({
    required this.name,
    required this.durationMins,
    required this.caloriesBurned,
  });
}