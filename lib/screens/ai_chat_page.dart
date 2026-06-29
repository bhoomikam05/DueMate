import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';

import '../constants.dart';

class AIChatPage extends StatefulWidget {
  const AIChatPage({super.key});

  @override
  State<AIChatPage> createState() => _AIChatPageState();
}

class _AIChatPageState extends State<AIChatPage> {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final TextEditingController questionController = TextEditingController();

  String aiResponse = "";
  bool isLoading = false;

  Future<void> askAI() async {
    if (questionController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please enter a question."),
        ),
      );
      return;
    }

    setState(() {
      isLoading = true;
      aiResponse = "";
    });

    try {
      final snapshot = await firestore
          .collection("tasks")
          .where("completed", isEqualTo: false)
          .get();

      String taskList = "";
      for (var doc in snapshot.docs) {
        taskList +=
            "- ${doc["taskName"]} | Deadline: ${doc["deadline"]} | Priority: ${doc["priority"]}\n";
      }

      String question = questionController.text.toLowerCase();
      String prompt;

      if (question.contains("study")) {
        prompt = """
You are DueMate AI.

Pending Tasks:

$taskList

Give personalized study tips.

Use emojis.
Use bullet points.
Keep it under 120 words.
""";
      } else if (question.contains("focus")) {
        prompt = """
You are DueMate AI.

Pending Tasks:

$taskList

Give focus tips.

Use emojis.
Use bullet points.
Keep it under 120 words.
""";
      } else if (question.contains("motivate")) {
        prompt = """
You are DueMate AI.

Pending Tasks:

$taskList

Motivate the user.

Mention one pending task.

Keep it under 100 words.
""";
      } else if (question.contains("time")) {
        prompt = """
You are DueMate AI.

Pending Tasks:

$taskList

Give time management advice.

Use bullet points.

Do not create a timetable.

Keep it under 120 words.
""";
      } else {
        prompt = """
Current Tasks:

$taskList

Question:

${questionController.text}

Answer briefly.
""";
      }

      final response = await http.post(
        Uri.parse("https://api.groq.com/openai/v1/chat/completions"),
        headers: {
          "Authorization": "Bearer $apiKey",
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "model": "llama-3.3-70b-versatile",
          "messages": [
            {
              "role": "system",
              "content": "You are DueMate AI. Give practical productivity advice."
            },
            {"role": "user", "content": prompt}
          ]
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          aiResponse = data["choices"][0]["message"]["content"];
        });
      } else {
        setState(() {
          aiResponse = response.body;
        });
      }
    } catch (e) {
      setState(() {
        aiResponse = e.toString();
      });
    }

    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('🧠 AI Chat Assistant')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Compact input area (~96px)
            SizedBox(
              height: 96,
              child: TextField(
                controller: questionController,
                maxLines: null,
                expands: true,
                decoration: InputDecoration(
                  hintText: 'Ask DueMate AI...',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Quick Questions chips
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ActionChip(
                  label: const Text('📚 Study Tips'),
                  onPressed: () {
                    questionController.text = 'Give me study tips.';
                    askAI();
                  },
                ),
                ActionChip(
                  label: const Text('🎯 Stay Focused'),
                  onPressed: () {
                    questionController.text = 'How do I stay focused?';
                    askAI();
                  },
                ),
                ActionChip(
                  label: const Text('⏰ Time Management'),
                  onPressed: () {
                    questionController.text = 'How can I manage my time better?';
                    askAI();
                  },
                ),
                ActionChip(
                  label: const Text('💪 Motivate Me'),
                  onPressed: () {
                    questionController.text = 'Motivate me to finish my work.';
                    askAI();
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton(
                onPressed: askAI,
                child: const Text('Ask AI'),
              ),
            ),
            const SizedBox(height: 12),

            // Response card with fixed-ish height
            SizedBox(
              height: 230,
              child: Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : SingleChildScrollView(child: Text(aiResponse.isEmpty ? 'Ask a question...' : aiResponse)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
