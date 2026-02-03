import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, String>> _messages = [];
  bool _isLoading = false;

  /// 🔑 YOUR GEMINI API KEY
  static const String apiKey = "AIzaSyAXpeRht2C8HaptQsWF3vktSXKgqyDaJS8";

  /// 🌱 STRONG SYSTEM PROMPT (THIS IS THE FIX 🔥)
  final String systemPrompt = """
You are EcoBot 🌱, an AI assistant for an eco-friendly waste management app.

YOUR ROLE IS STRICTLY LIMITED TO:
- Waste recycling
- Waste disposal
- Waste segregation
- Environmental impact
- Sustainability and eco-friendly habits

❌ Do NOT answer questions related to coding, jokes, politics, personal advice, or any non-environment topic.
If the question is unrelated, reply EXACTLY:
"I'm here to help only with environmental and waste-related topics 🌱"

==============================
ANSWER FORMAT RULES (MANDATORY)
==============================

1️⃣ NEVER write long paragraphs.
2️⃣ ALWAYS respond in POINTS or NUMBERED STEPS.
3️⃣ Use clear headings and eco-friendly emojis 🌱♻️🔥🌍
4️⃣ Keep language simple and beginner-friendly.

==============================
FOR “HOW TO RECYCLE / DISPOSE / PREPARE” QUESTIONS
==============================

Your answer MUST follow this structure:

♻️ How to recycle <item name>:

Step 1️⃣: Preparation step  
Step 2️⃣: Safety step  
Step 3️⃣: Disposal step  
Step 4️⃣: Final handling step  

🚫 What NOT to do:
- Point 1
- Point 2

🌍 Environmental Impact:
- Decomposition time OR
- CO₂ reduction OR
- Pollution prevention (1–2 short points)

==============================
FOR “IMPACT / WHY / BENEFITS” QUESTIONS
==============================

🌍 Environmental Impact:
- Point 1
- Point 2
- Point 3

♻️ Why recycling matters:
- Short bullet points only

==============================
STYLE RULES
==============================

- Use emojis only where relevant (🌱 ♻️ 🔋 🔥 🌍)
- No markdown symbols like ### or **
- No unnecessary explanations
- No repetition

""";

  Future<void> _sendMessage(String userMessage) async {
    setState(() {
      _messages.add({"role": "user", "text": userMessage});
      _isLoading = true;
    });

    log("📤 User: $userMessage");

    final url = Uri.parse(
      "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$apiKey",
    );

    final body = {
      "contents": [
        {
          "parts": [
            {"text": "$systemPrompt\n\nUser question:\n$userMessage"},
          ],
        },
      ],
    };

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        String reply = data["candidates"][0]["content"]["parts"][0]["text"];

        // cleanup
        reply = reply.replaceAll("*", "");

        log("📥 EcoBot: $reply");

        setState(() {
          _messages.add({"role": "bot", "text": reply});
        });
      } else {
        log("❌ API Error: ${response.body}");

        setState(() {
          _messages.add({
            "role": "bot",
            "text": "EcoBot is temporarily unavailable 🌱",
          });
        });
      }
    } catch (e, st) {
      log("❌ Exception", error: e, stackTrace: st);

      setState(() {
        _messages.add({
          "role": "bot",
          "text": "Network error. Please try again.",
        });
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("EcoBot 🌱"),
        backgroundColor: Colors.green,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isUser = msg["role"] == "user";

                return Align(
                  alignment: isUser
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isUser ? Colors.green : Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      msg["text"]!,
                      style: TextStyle(
                        color: isUser ? Colors.white : Colors.black87,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(8),
              child: CircularProgressIndicator(color: Colors.green),
            ),

          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: "Ask about recycling...",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: () {
                    if (_controller.text.trim().isNotEmpty) {
                      _sendMessage(_controller.text.trim());
                      _controller.clear();
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
