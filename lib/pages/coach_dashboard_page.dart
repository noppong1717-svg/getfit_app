// lib/pages/coach_dashboard_page.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firestore_service.dart';
import '../services/auth_service.dart';
import 'student_detail_page.dart';
import 'landing_page.dart';

class CoachDashboardPage extends StatefulWidget {
  const CoachDashboardPage({super.key});

  @override
  State<CoachDashboardPage> createState() => _CoachDashboardPageState();
}

class _CoachDashboardPageState extends State<CoachDashboardPage> {
  
  // ฟอร์แมตวันที่แบบสั้นและดูดี (เช่น 25 Dec • 14:30)
  String _formatDateTime(DateTime dt) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return "${dt.day} ${months[dt.month - 1]} • ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}";
  }

  // สีสถานะตามแคลอรี่ (Pastel Modern Colors)
  Color _getStatusColor(int calories) {
    if (calories < 1200) return const Color(0xFFFFAB91); // ส้มอ่อน (น้อยไป)
    if (calories > 2500) return const Color(0xFFEF9A9A); // แดงอ่อน (เยอะไป)
    return const Color(0xFFA5D6A7);                      // เขียวอ่อน (กำลังดี)
  }
  
  Color _getStatusText(int calories) {
    if (calories < 1200) return const Color(0xFFD84315);
    if (calories > 2500) return const Color(0xFFC62828);
    return const Color(0xFF2E7D32);
  }

  void _handleLogout() {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.red.withOpacity(0.1), shape: BoxShape.circle),
                child: const Icon(Icons.logout_rounded, color: Colors.redAccent, size: 32),
              ),
              const SizedBox(height: 20),
              const Text("Sign Out", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.black87)),
              const SizedBox(height: 8),
              const Text("Are you sure you want to log out?", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text("Cancel", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14), 
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), 
                        backgroundColor: const Color(0xFF1C1C1E), 
                        elevation: 0
                      ),
                      onPressed: () async {
                        await AuthService.signOut();
                        if (mounted) {
                          Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LandingPage()), (route) => false);
                        }
                      },
                      child: const Text("Log Out", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9), // พื้นหลังสีเทาอ่อน สบายตา
      body: StreamBuilder<QuerySnapshot>(
        stream: FirestoreService.getReportsStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.black));
          }

          if (!snapshot.hasData) {
            return const Center(child: Text("No Data Available"));
          }

          final allReports = snapshot.data!.docs;
          // โชว์ทั้งหมด (ถ้าอยากกรองค่อยเพิ่ม Logic)
          final todayReports = allReports; 

          int totalStudents = todayReports.length;
          int warningCount = todayReports.where((doc) {
             final data = doc.data() as Map<String, dynamic>;
             int cal = data['calories'] ?? 0;
             return cal < 1200 || cal > 2500; 
          }).length;
          
          double avgCalories = totalStudents > 0 
              ? todayReports.fold(0, (sum, doc) => sum + ((doc.data() as Map<String, dynamic>)['calories'] as int)) / totalStudents 
              : 0;

          return Column(
            children: [
              // ==========================================
              // ✨ 1. Premium Header (Curved & Gradient)
              // ==========================================
              Container(
                padding: const EdgeInsets.fromLTRB(24, 60, 24, 30),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)], // Dark Ocean Gradient
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(40),
                    bottomRight: Radius.circular(40),
                  ),
                  boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 20, offset: Offset(0, 10))],
                ),
                child: Column(
                  children: [
                    // Top Bar
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Text("Coach Dashboard", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 22, letterSpacing: 0.5)),
                                const SizedBox(width: 8),
                                Container(width: 8, height: 8, decoration: const BoxDecoration(color: Color(0xFF00E676), shape: BoxShape.circle, boxShadow: [BoxShadow(color: Color(0xFF00E676), blurRadius: 8)]))
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text("Overview of student progress", style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 13)),
                          ],
                        ),
                        Container(
                          decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                          child: IconButton(
                            onPressed: _handleLogout,
                            icon: const Icon(Icons.logout_rounded, color: Colors.white, size: 22),
                          ),
                        )
                      ],
                    ),
                    const SizedBox(height: 32),
                    
                    // Stats Row (Floating Glass Style)
                    Row(
                      children: [
                        _statCardPremium("Submitted", "$totalStudents", Icons.assignment_turned_in_rounded, Colors.blueAccent),
                        const SizedBox(width: 12),
                        _statCardPremium("Attention", "$warningCount", Icons.warning_amber_rounded, Colors.orangeAccent),
                        const SizedBox(width: 12),
                        _statCardPremium("Avg Kcal", "${avgCalories.toInt()}", Icons.local_fire_department_rounded, Colors.redAccent),
                      ],
                    )
                  ],
                ),
              ),

              // ==========================================
              // ✨ 2. List Body
              // ==========================================
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 4, bottom: 16),
                        child: Text("Latest Updates", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.blueGrey.shade800)),
                      ),

                      if (todayReports.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 80),
                          child: Center(
                            child: Column(
                              children: [
                                Icon(Icons.mark_email_unread_outlined, size: 70, color: Colors.grey.shade300),
                                const SizedBox(height: 16),
                                Text("No reports yet today", style: TextStyle(color: Colors.grey.shade400, fontSize: 16, fontWeight: FontWeight.w500))
                              ],
                            ),
                          ),
                        )
                      else
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: todayReports.length,
                          separatorBuilder: (context, index) => const SizedBox(height: 14),
                          itemBuilder: (context, index) {
                            final doc = todayReports[index];
                            final data = doc.data() as Map<String, dynamic>;
                            return _buildStudentCardPremium(doc.id, data);
                          },
                        ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // 💎 Widget: Stats Card แบบ Premium (โปร่งแสงนิดๆ)
  Widget _statCardPremium(String title, String value, IconData icon, Color accentColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1), // Glass effect
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withOpacity(0.15)),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: accentColor.withOpacity(0.2), shape: BoxShape.circle),
              child: Icon(icon, color: accentColor, size: 20),
            ),
            const SizedBox(height: 10),
            Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white)),
            const SizedBox(height: 2),
            Text(title, style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 10, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  // 💎 Widget: Student Card แบบหรู (Modern List Item)
  Widget _buildStudentCardPremium(String docId, Map<String, dynamic> data) {
    String name = data['name'] ?? 'Unknown';
    int calories = data['calories'] ?? 0;
    double weight = (data['weight'] ?? 0).toDouble();
    Timestamp time = data['timestamp'] ?? Timestamp.now();
    bool hasFeedback = data['has_feedback'] ?? false;
    
    Color bgStatus = _getStatusColor(calories);
    Color textStatus = _getStatusText(calories);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.grey.withOpacity(0.08), blurRadius: 15, offset: const Offset(0, 5)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => StudentDetailPage(data: data, reportId: docId)));
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // 1. Avatar (Gradient Ring)
                Container(
                  padding: const EdgeInsets.all(2), // ขอบวงกลม
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(colors: [Colors.blue.shade300, Colors.purple.shade300], begin: Alignment.topLeft, end: Alignment.bottomRight),
                  ),
                  child: CircleAvatar(
                    radius: 24,
                    backgroundColor: Colors.white,
                    child: Text(
                      name.isNotEmpty ? name[0].toUpperCase() : '?',
                      style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.black87, fontSize: 18),
                    ),
                  ),
                ),
                
                const SizedBox(width: 16),
                
                // 2. Info Section
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Colors.black87)),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(Icons.access_time_filled_rounded, size: 12, color: Colors.grey.shade400),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              _formatDateTime(time.toDate()),
                              style: TextStyle(color: Colors.grey.shade500, fontSize: 12, fontWeight: FontWeight.w600),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.monitor_weight_rounded, size: 12, color: Colors.grey.shade400),
                          const SizedBox(width: 4),
                          Text("$weight kg", style: TextStyle(color: Colors.grey.shade500, fontSize: 12, fontWeight: FontWeight.w600)),
                        ],
                      )
                    ],
                  ),
                ),

                // 3. Status Pill & Arrow
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: bgStatus.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.local_fire_department_rounded, size: 14, color: textStatus),
                          const SizedBox(width: 4),
                          Text(
                            "$calories", 
                            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: textStatus)
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (hasFeedback)
                      const Row(
                        children: [
                          Icon(Icons.check_circle, size: 14, color: Colors.green),
                          SizedBox(width: 4),
                          Text("Replied", style: TextStyle(fontSize: 10, color: Colors.green, fontWeight: FontWeight.bold))
                        ],
                      )
                  ],
                ),
                
                const SizedBox(width: 8),
                Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Colors.grey.shade300),
              ],
            ),
          ),
        ),
      ),
    );
  }
}