import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'welcome_screen.dart';
import 'add_task_screen.dart';
import 'ai_assist_screen.dart';
import 'panic_mode_screen.dart';
import 'my_tasks_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String greeting = "";
  String checkInMessage = "";
  String nextTask = "";
  String nextReason = "";
  String motivationMessage = "";

  int productivityScore = 0;
  int completedTasks = 0;
  int pendingTasks = 0;

  late Stream<QuerySnapshot<Map<String, dynamic>>> taskStream;

  @override
  void initState() {
    super.initState();

    taskStream = FirebaseFirestore.instance.collection("tasks").snapshots();

    taskStream.listen((event) {
      generateCheckIn();
    });

    generateCheckIn();
  }

  Future<void> generateCheckIn() async {
    final snapshot = await FirebaseFirestore.instance.collection("tasks").get();

    final tasks = snapshot.docs;

    var pendingList = tasks.where((t) => !(t["completed"] ?? false)).toList();

    if (pendingList.isNotEmpty) {
      pendingList.sort((a, b) {
        int priorityValue(String p) {
          if (p == "High") return 3;
          if (p == "Medium") return 2;
          return 1;
        }

        return priorityValue(b["priority"]).compareTo(priorityValue(a["priority"]));
      });

      nextTask = pendingList.first["taskName"];

      nextReason = "${pendingList.first["priority"]} Priority • ${pendingList.first["deadline"]}";
    } else {
      nextTask = "";
      nextReason = "";
    }

    int pending = 0;
    int high = 0;

    String firstTask = nextTask;

    for (var doc in tasks) {
      final data = doc.data();

      if (!(data["completed"] ?? false)) {
        pending++;

        if (data["priority"] == "High") {
          high++;
        }
      }
    }

    int total = tasks.length;
    int completed = total - pending;

    if (total == 0) {
      productivityScore = 100;
    } else {
      productivityScore = ((completed / total) * 100).round();
    }

    completedTasks = completed;
    pendingTasks = pending;

    if (pendingTasks == 0) {
      motivationMessage = "🎉 Amazing! All your tasks are completed.";
    } else if (productivityScore >= 80) {
      motivationMessage = "🚀 Excellent! You're almost done. Keep the momentum!";
    } else if (productivityScore >= 50) {
      motivationMessage = "💪 Great progress! Only $pendingTasks task${pendingTasks > 1 ? "s" : ""} left.";
    } else {
      motivationMessage = "🎯 Start with '$nextTask' and build momentum!";
    }

    final hour = DateTime.now().hour;

    if (hour < 12) {
      greeting = "Good Morning ☀️";
    } else if (hour < 17) {
      greeting = "Good Afternoon 🌤";
    } else {
      greeting = "Good Evening 🌙";
    }

    setState(() {
      checkInMessage =
          "$greeting\n\n"
          "📌 Pending Tasks : $pending\n"
          "🔥 High Priority : $high\n"
          "⚠️ Start with : ${firstTask.isEmpty ? "No pending tasks 🎉" : firstTask}";
    });
  }

  Widget _buildStatChip(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(8), blurRadius: 6)],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Flexible(
            child: Text(
              label,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (value.isNotEmpty) ...[
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                value,
                style: const TextStyle(color: Colors.black54, fontWeight: FontWeight.bold),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildActionCard(BuildContext context, IconData icon, String title, String subtitle, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        constraints: const BoxConstraints(minHeight: 150),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withAlpha(8), blurRadius: 8)],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: const Color(0xFFEDE7FF), borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, size: 32, color: const Color(0xFF6C63FF)),
            ),
            const SizedBox(height: 18),
            Text(title, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(subtitle, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: taskStream,
      builder: (context, snapshot) {
        return Scaffold(
          backgroundColor: const Color(0xFFF7F5FF),

          appBar: AppBar(
            automaticallyImplyLeading: false,
            backgroundColor: const Color(0xFFF7F5FF),
            elevation: 0,
            title: const Padding(
              padding: EdgeInsets.only(top: 4.0, bottom: 4.0),
              child: Text(
                "DueMate",
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: TextButton.icon(
                  onPressed: () async {
                    if (!mounted) return;
                    final navigator = Navigator.of(context);
                    await FirebaseAuth.instance.signOut();

                    if (!mounted) return;
                    navigator.pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (_) => const WelcomeScreen(),
                      ),
                      (route) => false,
                    );
                  },
                  icon: const Icon(
                    Icons.logout,
                    color: Colors.red,
                  ),
                  label: const Text(
                    "Logout",
                    style: TextStyle(color: Colors.red),
                  ),
                ),
              ),
            ],
          ),

          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Welcome / Greeting
                Text(
                  greeting.isEmpty ? '👋 Welcome Back!' : greeting,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Plan smarter. Finish on time.',
                  style: TextStyle(color: Colors.grey, fontSize: 16),
                ),

                const SizedBox(height: 20),

                // HERO: AI Daily Check-in
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: const LinearGradient(
                      colors: [Color(0xFFDDE7FF), Color(0xFFF0E8FF)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(15),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Icon
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(230),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.smart_toy,
                            size: 36,
                            color: Color(0xFF6C63FF),
                          ),
                        ),
                        const SizedBox(width: 18),

                        // Content
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                '🤖 AI Daily Check-in',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 10),

                              // Next task box
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('⭐ Next Best Task', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                                    const SizedBox(height: 6),
                                    Text(
                                      nextTask.isEmpty ? 'All tasks completed 🎉' : nextTask,
                                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 6),
                                    Text(nextReason, style: const TextStyle(color: Colors.grey)),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 14),

                              // Small stats chips row
                              Wrap(
                                spacing: 12,
                                runSpacing: 12,
                                children: [
                                  _buildStatChip('📌 Pending', '$pendingTasks'),
                                  _buildStatChip('🔥 High Priority', ''),
                                  _buildStatChip('🚩 Start With', ''),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Productivity Score (full width)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [BoxShadow(color: Colors.black.withAlpha(10), blurRadius: 12, offset: const Offset(0, 4))],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('🏆 Productivity Score', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 18),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 100,
                            height: 100,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                CircularProgressIndicator(
                                  value: productivityScore / 100,
                                  strokeWidth: 10,
                                  color: productivityScore >= 80
                                      ? Colors.green
                                      : productivityScore >= 50
                                          ? const Color(0xFF6C63FF)
                                          : Colors.orange,
                                  backgroundColor: Colors.grey.shade200,
                                ),
                                Text(
                                  '$productivityScore%',
                                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 18),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Text('✅ Completed', style: TextStyle(fontWeight: FontWeight.w600)),
                                          const SizedBox(height: 6),
                                          Text('$completedTasks', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 18)),
                                        ],
                                      ),
                                    ),
                                    Container(width: 1, height: 48, color: Colors.grey.shade200),
                                    Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.only(left: 16),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            const Text('🕒 Pending', style: TextStyle(fontWeight: FontWeight.w600)),
                                            const SizedBox(height: 6),
                                            Text('$pendingTasks', style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 18)),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                const Text('💪 Great progress!', style: TextStyle(fontWeight: FontWeight.w600)),
                                const SizedBox(height: 4),
                                Text('Only $pendingTasks task${pendingTasks == 1 ? '' : 's'} left.', style: const TextStyle(color: Colors.grey)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Panic Mode (full width)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: const LinearGradient(colors: [Color(0xFF7C4DFF), Color(0xFF6C63FF)]),
                    boxShadow: [BoxShadow(color: Colors.black.withAlpha(15), blurRadius: 10, offset: const Offset(0,6))],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),
                      const Text('🔥 Panic Mode', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      const Text('Running out of time? Let AI build a rescue plan for your deadlines.', style: TextStyle(color: Colors.white70)),
                      const SizedBox(height: 18),
                      Center(
                        child: FractionallySizedBox(
                          widthFactor: 0.7,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const PanicModeScreen(),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: const Color(0xFF6C63FF),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              minimumSize: const Size.fromHeight(50),
                            ),
                            child: const Text('Start Rescue Plan'),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Quick Actions
                const Text('⚡ Quick Actions', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _buildActionCard(context, Icons.smart_toy, '🤖 AI Assist', 'AI-powered productivity help', () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const AIAssistScreen()));
                      }),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildActionCard(context, Icons.add_task, '✅ Add Task', 'Create a new task', () async {
                        await Navigator.push(context, MaterialPageRoute(builder: (_) => const AddTaskScreen()));
                        await generateCheckIn();
                        if (mounted) setState(() {});
                      }),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildActionCard(context, Icons.list_alt, '📋 My Tasks', 'Manage all tasks', () async {
                        await Navigator.push(context, MaterialPageRoute(builder: (_) => const MyTasksScreen()));
                        await generateCheckIn();
                        if (mounted) setState(() {});
                      }),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Your Stats
                const Text('📊 Your Stats', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance.collection('tasks').snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                    final docs = snapshot.data!.docs;
                    int completed = 0;
                    int pending = 0;
                    for (var doc in docs) {
                      final data = doc.data() as Map<String, dynamic>;
                      if ((data['completed'] ?? false) == true) {
                      completed++;
                    } else {
                      pending++;
                    }
                    }
                    double percentage = docs.isEmpty ? 0 : (completed / docs.length) * 100;

                    return Container(
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withAlpha(8), blurRadius: 8)]),
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                            child: Row(
                              children: [
                                const Icon(Icons.check_circle, color: Colors.green),
                                const SizedBox(width: 12),
                                const Expanded(child: Text('✅ Completed Tasks', style: TextStyle(fontWeight: FontWeight.w600))),
                                Text('$completed', style: const TextStyle(fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                          const Divider(height: 1, thickness: 1, color: Color(0xFFE9E9E9)),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                            child: Row(
                              children: [
                                const Icon(Icons.pending_actions, color: Colors.orange),
                                const SizedBox(width: 12),
                                const Expanded(child: Text('🕒 Pending Tasks', style: TextStyle(fontWeight: FontWeight.w600))),
                                Text('$pending', style: const TextStyle(fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                          const Divider(height: 1, thickness: 1, color: Color(0xFFE9E9E9)),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                            child: Row(
                              children: [
                                const Icon(Icons.bar_chart, color: Color(0xFF6C63FF)),
                                const SizedBox(width: 12),
                                const Expanded(child: Text('📊 Completion Rate', style: TextStyle(fontWeight: FontWeight.w600))),
                                Text('${percentage.toStringAsFixed(0)}%', style: const TextStyle(fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
