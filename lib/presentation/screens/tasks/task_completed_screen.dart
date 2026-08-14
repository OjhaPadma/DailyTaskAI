import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class TaskCompletedScreen extends StatelessWidget {
  const TaskCompletedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('TaskCompletedScreen')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('TaskCompletedScreen placeholder'),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.go('/'),
              child: const Text('Continue (stub)'),
            ),
            TextButton(
              onPressed: () => context.go('/signup'),
              child: const Text('TaskCompleted'),
            ),
          ],
        ),
      ),
    );
  }
}