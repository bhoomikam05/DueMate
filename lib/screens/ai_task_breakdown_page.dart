import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';

import '../constants.dart';

class AITaskBreakdownPage extends StatefulWidget {
  const AITaskBreakdownPage({super.key});

  @override
  State<AITaskBreakdownPage> createState() => _AITaskBreakdownPageState();
}

class _AITaskBreakdownPageState extends State<AITaskBreakdownPage> {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  String breakdownResponse = "";
  bool isBreakdownLoading = false;

  String? selectedTask;

  Future<void> generateBreakdown() async {
    if (selectedTask == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select a task."),
        ),
      );
      return;
    }

    setState(() {
      isBreakdownLoading = true;
      breakdownResponse = "";
    });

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
            {"role": "system", "content": "You are an expert productivity coach."},
            {
              "role": "user",
              "content": """
Break this task into simple actionable steps.

Task:

$selectedTask

Return exactly like this:

🧩 Task Breakdown

1.
2.
3.
4.
5.

⏱ Estimated Time:

🎯 Difficulty:

💡 Productivity Tip:
"""
            }
          ]
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          breakdownResponse = data["choices"][0]["message"]["content"];
        });
      } else {
        setState(() {
          breakdownResponse = response.body;
        });
      }
    } catch (e) {
      setState(() {
        breakdownResponse = e.toString();
      });
    }

    setState(() {
      isBreakdownLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('🧩 AI Task Breakdown')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 4),
            const Text(
              'Break any task into simple actionable steps using AI.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 12),
            StreamBuilder<QuerySnapshot>(
              stream: firestore.collection('tasks').snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                final tasks = snapshot.data!.docs;
                return DropdownButtonFormField<String>(
                  value: selectedTask,
                  decoration: InputDecoration(
                    labelText: 'Select Task',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  items: tasks.map((task) {
                    return DropdownMenuItem<String>(
                      value: task['taskName'],
                      child: Text(task['taskName']),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedTask = value;
                    });
                  },
                );
              },
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton(
                onPressed: generateBreakdown,
                child: const Text('Generate Breakdown'),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 230,
              child: Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: isBreakdownLoading
                      ? const Center(child: CircularProgressIndicator())
                      : SingleChildScrollView(child: Text(breakdownResponse.isEmpty ? 'Select a task and tap Generate Breakdown.' : breakdownResponse)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
