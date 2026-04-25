import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

class AiChatPage extends StatefulWidget {
  const AiChatPage({super.key});

  @override
  State<AiChatPage> createState() => _AiChatPageState();
}

class _AiChatPageState extends State<AiChatPage> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  
  // ✅ แก้ไข 1: ใส่ API Key ของคุณตรงนี้ (เอาภาษาไทยออก)
  static const String _apiKey = "AIzaSyAX15wBNN8bNKSnti13Xs7BjZczJ7X4khQ"; 

  late final GenerativeModel _model;
  late final ChatSession _chat;
  
  final List<Map<String, String>> _messages = [
    {
      'role': 'ai',
      'text': 'สวัสดีครับ! ผมคือโค้ช AI ส่วนตัวของคุณ 💪\nถามเรื่องสุขภาพ โภชนาการ หรือการออกกำลังกายได้เลยครับ!',
    },
  ];

  bool _isTyping = false;

  @override
  void initState() {
    super.initState();
    try {
      _model = GenerativeModel(
        model: 'gemini-2.5-flash',
        apiKey: _apiKey,
        generationConfig: GenerationConfig(temperature: 0.7),
        systemInstruction: Content.system('คุณคือโค้ชฟิตเนสผู้เชี่ยวชาญ ชื่อ GetFit AI มีหน้าที่แนะนำเรื่องการออกกำลังกาย โภชนาการ และสุขภาพ ตอบด้วยน้ำเสียงสุภาพ เป็นกันเอง ให้กำลังใจ และใช้ emoji ประกอบ'),
      );
      _chat = _model.startChat();
    } catch (e) {
      print("Error initializing AI: $e");
    }
  }

  Future<void> _sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    setState(() {
      _messages.add({'role': 'user', 'text': text});
      _isTyping = true;
    });
    _controller.clear();
    _scrollToBottom();

    try {
      final response = await _chat.sendMessage(Content.text(text));
      final aiReply = response.text;

      if (mounted) {
        setState(() {
          _isTyping = false;
          if (aiReply != null) {
            _messages.add({'role': 'ai', 'text': aiReply});
          } else {
            _messages.add({'role': 'ai', 'text': 'ขออภัยครับ AI ไม่ตอบกลับ'});
          }
        });
        _scrollToBottom();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isTyping = false;
          _messages.add({'role': 'ai', 'text': 'เกิดข้อผิดพลาด: $e\n(ลองเช็คเน็ต หรือ API Key ดูนะครับ)'});
        });
        _scrollToBottom();
      }
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // ✅ แก้ไข 2: เช็คว่า Key ยังเป็นค่าว่างหรือไม่ (ถ้าเป็นค่าว่างหรือภาษาไทย ให้แจ้งเตือน)
    if (_apiKey.contains("วาง_API_KEY")) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Text("⚠️ กรุณาใส่ API Key ที่บรรทัดบนสุดของไฟล์ ai_chat_page.dart ก่อนครับ", textAlign: TextAlign.center, style: TextStyle(fontSize: 18, color: Colors.red)),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFF5B4BFF).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.auto_awesome, color: Color(0xFF5B4BFF), size: 20),
            ),
            const SizedBox(width: 8),
            const Text(
              'AI Coach GetFit',
              style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ],
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              itemCount: _messages.length + (_isTyping ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _messages.length && _isTyping) {
                  return _buildTypingIndicator();
                }
                final msg = _messages[index];
                final isUser = msg['role'] == 'user';
                return _buildChatBubble(msg['text']!, isUser);
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 120), 
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 20,
                  offset: const Offset(0, -5),
                ),
              ],
              borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: 'ถามเรื่องสุขภาพ...',
                      hintStyle: TextStyle(color: Colors.grey.shade400),
                      filled: true,
                      fillColor: const Color(0xFFF6F8FA),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onSubmitted: _sendMessage,
                  ),
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: () => _sendMessage(_controller.text),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: const BoxDecoration(
                      color: Color(0xFF5B4BFF),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.send_rounded, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatBubble(String text, bool isUser) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        decoration: BoxDecoration(
          color: isUser ? const Color(0xFF5B4BFF) : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: isUser ? const Radius.circular(20) : const Radius.circular(4),
            bottomRight: isUser ? const Radius.circular(4) : const Radius.circular(20),
          ),
          boxShadow: isUser 
              ? [BoxShadow(color: const Color(0xFF5B4BFF).withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))]
              : [BoxShadow(color: Colors.grey.shade100, blurRadius: 4, offset: const Offset(0, 2))],
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isUser ? Colors.white : Colors.black87,
            fontSize: 15,
            height: 1.4,
          ),
        ),
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _dot(), const SizedBox(width: 4), _dot(), const SizedBox(width: 4), _dot(),
          ],
        ),
      ),
    );
  }

  Widget _dot() {
    return Container(
      width: 8, height: 8,
      decoration: BoxDecoration(color: Colors.grey.shade300, shape: BoxShape.circle),
    );
  }
}