import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  // Replace these placeholders with your own details before submission.
  static const String studentName = 'TAMANG NISCHALA';
  static const String studentId = '2024891095';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircleAvatar(
                radius: 60,
                backgroundColor: Color(0xFFDCEDE2),
                child: Icon(Icons.person, size: 64, color: Color(0xFF2E7D5B)),
              ),
              const SizedBox(height: 20),
              Text(studentName, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              const Text('Student ID: $studentId'),
              const SizedBox(height: 20),
              const Text(
                'Recipe Explorer is a Flutter application that helps users discover meals, explore recipes, search for food, and save favorite recipes.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
