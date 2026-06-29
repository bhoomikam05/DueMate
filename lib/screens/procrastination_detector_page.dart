import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';

import '../constants.dart';

class ProcrastinationDetectorPage extends StatefulWidget {
  const ProcrastinationDetectorPage({super.key});

  @override
  State<ProcrastinationDetectorPage> createState() => _ProcrastinationDetectorPageState();
}

class _ProcrastinationDetectorPageState extends State<ProcrastinationDetectorPage> {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  String procrastinationResponse = "";
  bool isProcrastinationLoading = false;

  Future<void> detectProcrastination() async {
    setState(() {
      isProcrastinationLoading = true;
      procrastinationResponse = "";
    });

    try {
      final snapshot = await firestore
          .collection("tasks")
          .where("completed", isEqualTo: false)
          .get();

      String taskList = "";
      for (var doc in snapshot.docs) {
        taskList +=
            "- ${doc["taskName"]} | Priority: ${doc["priority"]} | Deadline: ${doc["deadline"]}\n";
      }

      String prompt = """
You are DueMate AI.

Here are the user's pending tasks:

$taskList

Identify ONE task the user is most likely procrastinating on.

Respond in this format:

🚨 Task:
🤔 Why:
💡 Suggestion:
🎯 5-Minute Challenge:

Keep it under 120 words.
""";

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
              "content": "You are an AI productivity coach helping users overcome procrastination."
            },
            {"role": "user", "content": prompt}
          ]
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          procrastinationResponse = data["choices"][0]["message"]["content"];
        });
      } else {
        setState(() {
          procrastinationResponse = response.body;
        });
      }
    } catch (e) {
      setState(() {
        procrastinationResponse = e.toString();
      });
    }

    setState(() {
      isProcrastinationLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('🚨 Procrastination Detector')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 4),
            const Text(
              'Detect the task you\'re avoiding and receive motivation with a 5-minute action plan.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton(
                onPressed: detectProcrastination,
                child: const Text('Detect Procrastination'),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 230,
              child: Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: isProcrastinationLoading
                      ? const Center(child: CircularProgressIndicator())
                      : SingleChildScrollView(child: Text(procrastinationResponse.isEmpty ? 'Tap "Detect Procrastination" to analyze your tasks.' : procrastinationResponse)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
