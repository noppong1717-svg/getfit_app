import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firestore_service.dart';

class NotificationPage extends StatelessWidget {
  final String studentId;

  const NotificationPage({super.key, required this.studentId});

  // 🎨 Premium Color Palette
  final Color _primaryColor = const Color(0xFF5B4BFF);
  final Color _bgColor = const Color(0xFFF8F9FD);
  final Color _darkText = const Color(0xFF1E293B);
  final Color _greyText = const Color(0xFF94A3B8);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: _darkText, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Notifications",
          style: TextStyle(color: _darkText, fontWeight: FontWeight.w800, fontSize: 18),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.done_all_rounded, color: _primaryColor),
            tooltip: "Mark all as read",
            onPressed: () {
              // TODO: Implement mark all as read if needed
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirestoreService.getUserNotifications(studentId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator(color: _primaryColor));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return _buildEmptyState();
          }

          final notifications = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            physics: const BouncingScrollPhysics(),
            itemCount: notifications.length,
            itemBuilder: (context, index) {
              final noti = notifications[index];
              final data = noti.data() as Map<String, dynamic>;
              final String notiId = noti.id;
              final bool isRead = data['isRead'] ?? false;
              final Timestamp? timestamp = data['timestamp'];

              return Dismissible(
                key: Key(notiId),
                direction: DismissDirection.endToStart,
                background: Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  decoration: BoxDecoration(
                    color: Colors.redAccent.shade100,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(Icons.delete_outline_rounded, color: Colors.white, size: 28),
                ),
                onDismissed: (direction) {
                  // ลบแจ้งเตือน (ใน FirestoreService อาจต้องเพิ่มฟังก์ชัน delete ถ้าต้องการ)
                  // ตอนนี้แค่ซ่อนจากหน้าจอ UI ไปก่อน
                },
                child: GestureDetector(
                  onTap: () {
                    if (!isRead) {
                      FirestoreService.markNotificationAsRead(studentId, notiId);
                    }
                    // ถ้าเป็น Feedback ให้เด้งไปดูรายละเอียดได้ (อนาคต)
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isRead ? Colors.white : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: isRead ? Border.all(color: Colors.transparent) : Border.all(color: _primaryColor.withOpacity(0.2), width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.shade100,
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        )
                      ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Icon Box
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            gradient: isRead
                                ? LinearGradient(colors: [Colors.grey.shade100, Colors.grey.shade200])
                                : LinearGradient(colors: [_primaryColor.withOpacity(0.1), _primaryColor.withOpacity(0.2)]),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            data['type'] == 'feedback' ? Icons.chat_bubble_outline_rounded : Icons.notifications_none_rounded,
                            color: isRead ? _greyText : _primaryColor,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 16),
                        
                        // Text Content
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    data['title'] ?? 'Notification',
                                    style: TextStyle(
                                      fontWeight: isRead ? FontWeight.w600 : FontWeight.w800,
                                      fontSize: 16,
                                      color: _darkText,
                                    ),
                                  ),
                                  if (!isRead)
                                    Container(
                                      width: 8, height: 8,
                                      decoration: BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                data['message'] ?? '',
                                style: TextStyle(color: _greyText, fontSize: 13, height: 1.4),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                _timeAgo(timestamp?.toDate() ?? DateTime.now()),
                                style: TextStyle(color: Colors.grey.shade400, fontSize: 11, fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  // ✨ Empty State ที่ดูดี
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.grey.shade100, blurRadius: 20, offset: const Offset(0, 10))]),
            child: Icon(Icons.notifications_off_rounded, size: 48, color: Colors.grey.shade300),
          ),
          const SizedBox(height: 24),
          Text("No notifications yet", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: _darkText)),
          const SizedBox(height: 8),
          Text("We'll let you know when updates arrive!", style: TextStyle(color: _greyText, fontSize: 14)),
        ],
      ),
    );
  }

  // 🕒 Helper: แปลงเวลาให้เป็นภาษาพูด (ไม่ต้องลง lib เพิ่ม)
  String _timeAgo(DateTime date) {
    final Duration diff = DateTime.now().difference(date);
    if (diff.inDays > 7) {
      return "${date.day}/${date.month}/${date.year}";
    } else if (diff.inDays >= 1) {
      return "${diff.inDays} day${diff.inDays > 1 ? 's' : ''} ago";
    } else if (diff.inHours >= 1) {
      return "${diff.inHours} hr${diff.inHours > 1 ? 's' : ''} ago";
    } else if (diff.inMinutes >= 1) {
      return "${diff.inMinutes} min${diff.inMinutes > 1 ? 's' : ''} ago";
    } else {
      return "Just now";
    }
  }
}