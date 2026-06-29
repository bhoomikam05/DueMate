import 'package:flutter/material.dart';

import 'ai_chat_page.dart';
import 'ai_task_breakdown_page.dart';
import 'procrastination_detector_page.dart';

class AIAssistScreen extends StatelessWidget {
  const AIAssistScreen({super.key});

  void _openPage(BuildContext context, Widget page) {
    Navigator.of(context).push(PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final tween = Tween(begin: const Offset(0, 0.05), end: Offset.zero)
            .chain(CurveTween(curve: Curves.easeOut));
        return SlideTransition(
          position: animation.drive(tween),
          child: FadeTransition(opacity: animation, child: child),
        );
      },
    ));
  }

  Widget _buildCard(BuildContext context,
      {required IconData icon,
      required Color color,
      required String title,
      required String subtitle,
      required VoidCallback onTap}) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 4,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: color.withOpacity(0.12),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600, color: Colors.black87),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: Colors.black54),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 18, color: Colors.black45),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🧠 AI Assist'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Text(
              'AI Assist',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Choose an AI tool to get started.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView(
                children: [
                  _buildCard(
                    context,
                    icon: Icons.chat_bubble_outline,
                    color: Colors.deepPurple,
                    title: '🧠 AI Chat Assistant',
                    subtitle: 'Ask questions about your tasks, study, focus and productivity.',
                    onTap: () => _openPage(context, const AIChatPage()),
                  ),
                  const SizedBox(height: 12),
                  _buildCard(
                    context,
                    icon: Icons.rule_folder,
                    color: Colors.indigo,
                    title: '🧩 AI Task Breakdown',
                    subtitle: 'Break any task into simple actionable steps using AI.',
                    onTap: () => _openPage(context, const AITaskBreakdownPage()),
                  ),
                  const SizedBox(height: 12),
                  _buildCard(
                    context,
                    icon: Icons.warning_amber_outlined,
                    color: Colors.orange,
                    title: '🚨 Procrastination Detector',
                    subtitle: 'Detect the task you\'re avoiding and get a 5-minute action plan.',
                    onTap: () => _openPage(context, const ProcrastinationDetectorPage()),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}