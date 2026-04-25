import 'package:flutter/material.dart';
import 'body_analysis_stepper_page.dart'; // ✅ 1. Import หน้าถัดไป

class QuestionFlowPage extends StatefulWidget {
  const QuestionFlowPage({super.key});

  @override
  State<QuestionFlowPage> createState() => _QuestionFlowPageState();
}

class _QuestionFlowPageState extends State<QuestionFlowPage> {
  int selectedIndex = 0;
  bool isLoading = false;

  final List<String> goals = ['ลดน้ำหนัก', 'รักษาน้ำหนัก', 'เพิ่มน้ำหนัก'];

  @override
  Widget build(BuildContext context) {
    // ใช้สีม่วงตามธีม
    final lifekeysGreen = const Color(0xFF5B4BFF);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        // ปุ่มย้อนกลับ (ถ้าเป็นหน้าแรกสุด มันจะไม่แสดงผล แต่ใส่ไว้ได้)
        leading: const BackButton(color: Colors.black),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Progress Bar ด้านบน
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: 0.2, // เริ่มต้นที่ 20%
                minHeight: 6,
                backgroundColor: Colors.grey.shade200,
                valueColor: AlwaysStoppedAnimation(lifekeysGreen),
              ),
            ),
            const SizedBox(height: 32),
            
            const Text(
              'เป้าหมายของคุณคืออะไร?',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'ช่วยให้เราสร้างแผนสุขภาพที่เหมาะกับคุณ',
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 24),
            
            // รายการตัวเลือก (Goals)
            ...List.generate(goals.length, (index) {
              final isSelected = selectedIndex == index;
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: GestureDetector(
                  onTap: () => setState(() => selectedIndex = index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    height: 64,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSelected ? lifekeysGreen : Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected ? lifekeysGreen : Colors.transparent,
                        width: 2
                      )
                    ),
                    child: Text(
                      goals[index],
                      style: TextStyle(
                        fontSize: 18,
                        color: isSelected ? Colors.white : Colors.black87,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              );
            }),
            
            const Spacer(),
            
            // ปุ่มถัดไป
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: lifekeysGreen,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                onPressed: () async {
                  setState(() => isLoading = true);
                  
                  // จำลองโหลดนิดนึง (0.5วิ) แล้วไปต่อ
                  await Future.delayed(const Duration(milliseconds: 500));
                  
                  if (mounted) {
                    setState(() => isLoading = false);
                    
                    // ✅ 2. สั่งเปลี่ยนหน้าตรงนี้!
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const BodyAnalysisStepperPage(),
                      ),
                    );
                  }
                },
                child: isLoading
                    ? const SizedBox(
                        width: 24, 
                        height: 24, 
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                      )
                    : const Text(
                        'ถัดไป', 
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}