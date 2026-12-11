import 'package:flutter/material.dart';
import '../../services/ai_assistant_service.dart';

const Color aiGreen = Color(0xFF087F5B);
const Color aiDark = Color(0xFF064E3B);
const Color aiBackground = Color(0xFFF7FAF7);

class AiAssistantScreen extends StatefulWidget {
  final String role;

  const AiAssistantScreen({
    super.key,
    required this.role,
  });

  @override
  State<AiAssistantScreen> createState() =>
      _AiAssistantScreenState();
}

class _AiAssistantScreenState extends State<AiAssistantScreen> {
  late final AiAssistantService _aiService;

  final TextEditingController _controller =
  TextEditingController();

  final ScrollController _scrollController =
  ScrollController();

  final List<Map<String, String>> _messages = [];

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _aiService = AiAssistantService(role: widget.role);

    _messages.add({
      'type': 'ai',
      'text': 'Сәлеметсіз бе! Мен Qamqorlyq AI көмекшісімін. Сізге қалай көмектесе аламын?',
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final message = _controller.text.trim();

    if (message.isEmpty || _isLoading) return;

    setState(() {
      _messages.add({
        'type': 'user',
        'text': message,
      });
      _controller.clear();
      _isLoading = true;
    });

    _scrollToBottom();

    try {
      final answer = await _aiService.sendMessage(message);

      if (!mounted) return;

      setState(() {
        _messages.add({
          'type': 'ai',
          'text': answer,
        });
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _messages.add({
          'type': 'ai',
          'text': 'Кешіріңіз, AI көмекшімен байланысу мүмкін болмады. Интернет пен Firebase баптауларын тексеріңіз.',
        });
        _isLoading = false;
      });
    }

    _scrollToBottom();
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
    return Scaffold(
      backgroundColor: aiBackground,
      appBar: AppBar(
        backgroundColor: aiDark,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Row(
          children: [
            CircleAvatar(
              backgroundColor: Colors.white24,
              child: Icon(
                Icons.smart_toy_rounded,
                color: Colors.white,
              ),
            ),
            SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Qamqorlyq AI',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  'Сіздің жеке көмекшіңіз',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(18),
              itemCount: _messages.length + (_isLoading ? 1 : 0),
              itemBuilder: (context, index) {
                if (_isLoading && index == _messages.length) {
                  return const Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: EdgeInsets.all(12),
                      child: CircularProgressIndicator(
                        color: aiGreen,
                      ),
                    ),
                  );
                }

                final item = _messages[index];
                final isUser = item['type'] == 'user';

                return Align(
                  alignment: isUser
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    constraints: BoxConstraints(
                      maxWidth:
                      MediaQuery.of(context).size.width * 0.78,
                    ),
                    margin: const EdgeInsets.only(bottom: 13),
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: isUser ? aiGreen : Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(19),
                        topRight: const Radius.circular(19),
                        bottomLeft: Radius.circular(isUser ? 19 : 5),
                        bottomRight: Radius.circular(isUser ? 5 : 19),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: aiDark.withValues(alpha: 0.05),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: Text(
                      item['text'] ?? '',
                      style: TextStyle(
                        color: isUser ? Colors.white : aiDark,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(15, 12, 15, 18),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(24),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendMessage(),
                      decoration: InputDecoration(
                        hintText: 'Хабарлама жазыңыз...',
                        filled: true,
                        fillColor: aiBackground,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(17),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 13,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    height: 52,
                    width: 52,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _sendMessage,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: aiGreen,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Icon(Icons.send_rounded),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}