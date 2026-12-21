import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/route_paths.dart';

class TaskCompletedScreen extends StatelessWidget {
  const TaskCompletedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Completed')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Completed tasks placeholder'),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => context.go(RoutePaths.home),
              child: const Text('Back to tasks'),
            ),
          ],
        ),
      ),
    );
  }
}
