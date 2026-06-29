import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;

import '../constants.dart';

class PanicModeScreen extends StatefulWidget {
  const PanicModeScreen({super.key});

  @override
  State<PanicModeScreen> createState() => _PanicModeScreenState();
}

class _PanicModeScreenState extends State<PanicModeScreen> {
  List<Map<String, dynamic>> tasks = [];

  String rescuePlan = "";
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadTasks();
  }

  Future<void> loadTasks() async {
    final snapshot = await FirebaseFirestore.instance
    .collection("tasks")
    .where("completed", isEqualTo: false)
    
    .get();

    tasks = snapshot.docs.map((doc) => doc.data()).toList();

    await generateRescuePlan();
  }

  Future<void> generateRescuePlan() async {

    String prompt = """
You are DueMate AI, an intelligent productivity coach.

These are my pending tasks:

""";

for (var task in tasks) {
  prompt += """
Task: ${task["taskName"]}
Deadline: ${task["deadline"]}
Priority: ${task["priority"]}

""";
}

prompt += """
Analyze all tasks and create an AI Rescue Plan.

Rules:

1. Divide tasks into these sections:

🚨 Do First
(Highest priority or nearest deadline)

⚡ Do Next
(Important but not urgent)

🌱 Can Wait
(Low priority tasks)

2. For each task include:
• Task name
• Reason for its priority
• Estimated time required

3. Do NOT create a timetable.

4. Give 3 quick productivity tips.

5. End with one motivational message.

Keep the response clean, concise and easy to read.
""";

    try {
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
              "content":
                  "You are an expert productivity coach."
            },
            {
              "role": "user",
              "content": prompt
            }
          ]
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        rescuePlan =
            data["choices"][0]["message"]["content"].toString();
      } else {
        rescuePlan = "Failed to generate rescue plan.";
      }
    } catch (e) {
      rescuePlan = e.toString();
    }

    setState(() {
      isLoading = false;
    });
  }

    @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F5FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F5FF),
        elevation: 0,
        title: const Text("🔥 Panic Mode"),
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "🚨 AI Rescue Plan",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    "AI prioritized your work so you know exactly what to tackle first.",
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 15,
                    ),
                  ),

                  const SizedBox(height: 20),

                  Expanded(
                    child: Card(
                      color: Colors.white,
                      elevation: 8,
                      shadowColor: Colors.deepPurple,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 22,
                        ),
                        child: SingleChildScrollView(
                          child: SelectableText(
                            rescuePlan
                                .replaceAll("**", "")
                                .replaceAll("###", "")
                                .replaceAll("- ", "• "),
                            style: const TextStyle(
                              fontSize: 17,
                              height: 1.8,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.refresh),
                      label: const Text(
                        "Generate New Rescue Plan",
                        style: TextStyle(fontSize: 17),
                      ),
                      onPressed: () async {
                        setState(() {
                          isLoading = true;
                        });

                        await loadTasks();
                      },
                    ),
                  ),
                ],
              ),
            ),
    );
  }
  }