// lib/utils/snackbar_helper.dart
import 'package:flutter/material.dart';

class SnackBarHelper {
  static void showSuccess(BuildContext context, String message) {
    _showModernSnackBar(context, "Success!", message, const Color(0xFF00C853), Icons.check_circle_outline);
  }

  static void showError(BuildContext context, String message) {
    _showModernSnackBar(context, "Opps!", message, const Color(0xFFFF5252), Icons.error_outline);
  }

  static void _showModernSnackBar(BuildContext context, String title, String message, Color color, IconData icon) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.transparent, // พื้นหลังโปร่งใสเพื่อให้เราทำ Custom เอง
        elevation: 0,
        behavior: SnackBarBehavior.floating, // ให้ลอยขึ้นมาจากขอบล่าง
        duration: const Duration(seconds: 3),
        content: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(20), // มุมโค้งมนสวยๆ
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.4),
                blurRadius: 20,
                offset: const Offset(0, 8), // เงาฟุ้งๆ ด้านล่าง
              )
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2), // วงกลมพื้นหลังไอคอนจางๆ
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),
                    ),
                    if (message.isNotEmpty)
                      Text(
                        message,
                        style: const TextStyle(fontSize: 12, color: Colors.white),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}