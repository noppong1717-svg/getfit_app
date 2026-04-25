class FoodItem {
  final String name;
  final int calories;
  final int protein;
  final int carbs;
  final int fat;
  final String? imagePath; // ✅ เพิ่มตัวนี้เพื่อเก็บลิงก์รูปภาพ

  FoodItem({
    required this.name,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    this.imagePath, // ✅ และเพิ่มตรงนี้
  });
}
// ข้อมูลจำลอง (Mock Data) เมนูอาหารไทยยอดฮิต
final List<FoodItem> thaiFoodMenu = [
  FoodItem(name: 'ข้าวกะเพราหมูสับไข่ดาว', calories: 630, protein: 25, carbs: 70, fat: 30),
  FoodItem(name: 'ข้าวมันไก่', calories: 590, protein: 20, carbs: 65, fat: 28),
  FoodItem(name: 'ส้มตำไทย', calories: 120, protein: 3, carbs: 15, fat: 1),
  FoodItem(name: 'ไก่ย่าง (1 น่อง)', calories: 165, protein: 19, carbs: 0, fat: 10),
  FoodItem(name: 'ข้าวเหนียว (1 ห่อ)', calories: 180, protein: 4, carbs: 40, fat: 1),
  FoodItem(name: 'ต้มยำกุ้ง (น้ำใส)', calories: 80, protein: 15, carbs: 6, fat: 2),
  FoodItem(name: 'ผัดไทยกุ้งสด', calories: 550, protein: 18, carbs: 60, fat: 25),
  FoodItem(name: 'ไข่เจียวหมูสับ', calories: 450, protein: 16, carbs: 5, fat: 40),
  FoodItem(name: 'สุกี้น้ำไก่', calories: 350, protein: 25, carbs: 40, fat: 8),
  FoodItem(name: 'อกไก่ปั่น', calories: 180, protein: 35, carbs: 5, fat: 2),
];