// lib/pages/student_detail_page.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firestore_service.dart';

class StudentDetailPage extends StatelessWidget {
  final Map<String, dynamic> data;
  final String reportId;

  const StudentDetailPage({
    super.key,
    required this.data,
    required this.reportId,
  });

  String _formatDate(Timestamp? ts) {
    if (ts == null) return "Unknown Date";
    DateTime dt = ts.toDate();
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return "${dt.day} ${months[dt.month - 1]} ${dt.year} • ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}";
  }

  // 🎨 คำนวณสีตามปริมาณแคลอรี่
  Color _getStatusColor(int calories) {
    if (calories < 1200) return const Color(0xFFFFAB91); // ส้ม (น้อยไป)
    if (calories > 2500) return const Color(0xFFEF9A9A); // แดง (เยอะไป)
    return const Color(0xFF00E676);                      // เขียว (ปกติ)
  }

  @override
  Widget build(BuildContext context) {
    final List<dynamic> foodLog = data['foodLog'] ?? [];
    final String? existingFeedback = data['feedback'];
    final String studentName = data['name'] ?? 'Student';
    final String studentUid = data['studentId'] ?? ''; 
    
    final int totalCalories = data['calories'] ?? 0;
    final int protein = data['protein'] ?? 0;
    final double weight = (data['weight'] ?? 0).toDouble();
    final Timestamp? timestamp = data['timestamp'];

    // 🧮 คำนวณ Progress (เทียบกับเป้าหมายมาตรฐาน 2000 kcal)
    // ถ้าเกิน 2000 ให้เต็มวง (1.0)
    double progress = (totalCalories / 2000.0).clamp(0.0, 1.0);
    
    // ดึงสีธีมตามแคลอรี่
    Color themeColor = _getStatusColor(totalCalories);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            // ==========================================
            // ✨ 1. Premium Header (Fixed Layout)
            // ==========================================
            Stack(
              clipBehavior: Clip.none,
              children: [
                // 1.1 Background Gradient Container
                Container(
                  width: double.infinity,
                  height: 420,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(50),
                      bottomRight: Radius.circular(50),
                    ),
                    boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 20, offset: Offset(0, 10))],
                  ),
                ),

                // 1.2 Content Column
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        const SizedBox(height: 10),
                        // -- Nav Bar --
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                              child: IconButton(
                                onPressed: () => Navigator.pop(context),
                                icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                              ),
                            ),
                            Text(
                              "Report Detail",
                              style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 16, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(width: 40),
                          ],
                        ),
                        
                        const SizedBox(height: 30),

                        // -- Student Name --
                        Text(
                          studentName,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 32, letterSpacing: 0.5),
                        ),
                        
                        const SizedBox(height: 10),

                        // -- Date Capsule --
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white.withOpacity(0.1))),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.calendar_today_rounded, color: Colors.white70, size: 14),
                              const SizedBox(width: 8),
                              Text(_formatDate(timestamp), style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500)),
                            ],
                          ),
                        ),

                        const SizedBox(height: 40),

                        // -- Big Circular Calories (Dynamic) --
                        Container(
                          width: 200,
                          height: 200,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFF203A43),
                            boxShadow: [
                              // 🔥 แสงเงาสีเดียวกับ Progress
                              BoxShadow(color: themeColor.withOpacity(0.25), blurRadius: 40, spreadRadius: 5),
                              const BoxShadow(color: Colors.black45, blurRadius: 20, offset: Offset(0, 10)),
                            ],
                            border: Border.all(color: Colors.white.withOpacity(0.1), width: 1),
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              // Progress Ring (Dynamic Value & Color)
                              SizedBox(
                                width: 170,
                                height: 170,
                                child: CircularProgressIndicator(
                                  value: progress, // ✅ ค่าจริง (0.0 - 1.0)
                                  strokeWidth: 8,
                                  backgroundColor: Colors.white.withOpacity(0.05),
                                  valueColor: AlwaysStoppedAnimation<Color>(themeColor), // ✅ สีจริง
                                  strokeCap: StrokeCap.round,
                                ),
                              ),
                              // Text Info
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.local_fire_department_rounded, color: themeColor, size: 32),
                                  const SizedBox(height: 4),
                                  Text("$totalCalories", style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w900, color: Colors.white, height: 1)),
                                  Text("kcal Intake", style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 13, fontWeight: FontWeight.w500)),
                                ],
                              )
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // ==========================================
            // ✨ 2. Stats & Content
            // ==========================================
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  // Stats Row
                  Row(
                    children: [
                      _buildInfoCard("Protein", "${protein}g", Icons.fitness_center_rounded, Colors.blueAccent),
                      const SizedBox(width: 16),
                      _buildInfoCard("Weight", "$weight kg", Icons.monitor_weight_rounded, Colors.orangeAccent),
                    ],
                  ),
                  const SizedBox(height: 32),

                  // Food Log Title
                  Row(
                    children: [
                      const Text("Food Log", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF1C1C1E))),
                      const Spacer(),
                      Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(10)), child: Text("${foodLog.length} Items", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey.shade600)))
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Food List
                  if (foodLog.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                      child: const Center(child: Text("- No food recorded -", style: TextStyle(color: Colors.grey))),
                    )
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: foodLog.length,
                      separatorBuilder: (c, i) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final food = foodLog[index];
                        return Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [BoxShadow(color: Colors.grey.shade200, blurRadius: 8, offset: const Offset(0, 4))],
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(color: const Color(0xFFFFF3E0), borderRadius: BorderRadius.circular(14)),
                                child: const Icon(Icons.restaurant_menu_rounded, color: Colors.orange, size: 22),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Text(food['menu'] ?? 'Unknown', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: Color(0xFF1C1C1E))),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade100)),
                                child: Text("${food['kcal']} kcal", style: TextStyle(color: Colors.grey.shade700, fontWeight: FontWeight.bold, fontSize: 12)),
                              ),
                            ],
                          ),
                        );
                      },
                    ),

                  const SizedBox(height: 32),

                  // ==========================================
                  // ✨ 3. Feedback Section
                  // ==========================================
                  if (existingFeedback != null) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [Color(0xFF00BFA6), Color(0xFF00E676)]),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [BoxShadow(color: const Color(0xFF00E676).withOpacity(0.4), blurRadius: 15, offset: const Offset(0, 8))],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(children: [Icon(Icons.check_circle, size: 20, color: Colors.white), SizedBox(width: 8), Text("Feedback Sent", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16))]),
                          const SizedBox(height: 12),
                          Text(existingFeedback, style: const TextStyle(color: Colors.white, fontSize: 16, height: 1.5, fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Action Button
                  SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1C1C1E),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        elevation: 10,
                        shadowColor: Colors.black38,
                      ),
                      onPressed: () => _showFeedbackDialog(context, studentUid),
                      icon: Icon(existingFeedback == null ? Icons.send_rounded : Icons.edit_rounded, color: Colors.white),
                      label: Text(
                        existingFeedback == null ? "Send Feedback" : "Update Feedback", 
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 💎 Helper: Stats Card
  Widget _buildInfoCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [BoxShadow(color: Colors.grey.shade100, blurRadius: 10, offset: const Offset(0, 5))],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 12),
            Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: color)),
            const SizedBox(height: 4),
            Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  // 💬 Dialog Feedback Style
  void _showFeedbackDialog(BuildContext context, String studentUid) {
    final TextEditingController msgController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Write Feedback", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              Text("Send advice or encouragement to the student.", style: TextStyle(color: Colors.grey.shade500, fontSize: 14)),
              const SizedBox(height: 20),
              TextField(
                controller: msgController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: "e.g., Great job on protein! Try to lower carbs tomorrow.",
                  hintStyle: TextStyle(color: Colors.grey.shade400),
                  filled: true,
                  fillColor: const Color(0xFFF4F6F9),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                  contentPadding: const EdgeInsets.all(16),
                ),
              ),
              const SizedBox(height: 24),
              Row(children: [
                Expanded(child: TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)))),
                const SizedBox(width: 12),
                Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14), backgroundColor: const Color(0xFF1C1C1E), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))), onPressed: () async {
                  final msg = msgController.text.trim();
                  if (msg.isNotEmpty && studentUid.isNotEmpty) {
                    await FirestoreService.sendFeedback(reportId, msg, studentUid);
                    if (context.mounted) { Navigator.pop(ctx); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Feedback sent!"), backgroundColor: Colors.green)); Navigator.pop(context); }
                  } else if (studentUid.isEmpty) {
                     if (context.mounted) { Navigator.pop(ctx); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Error: Cannot find student ID"), backgroundColor: Colors.red)); }
                  }
                }, child: const Text("Send Now", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)))),
              ])
            ],
          ),
        ),
      ),
    );
  }
}