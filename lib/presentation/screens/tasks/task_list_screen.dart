import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/route_paths.dart';
import '../../providers/auth_providers.dart';

class TaskListScreen extends ConsumerWidget {
  const TaskListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authNotifierProvider).valueOrNull;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasks'),
        actions: [
          TextButton(
            onPressed: () => ref.read(authNotifierProvider.notifier).signOut(),
            child: const Text('Sign out'),
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(user?.email ?? 'Signed in'),
            const SizedBox(height: 8),
            const Text('Task list placeholder'),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.go(RoutePaths.addTask),
              child: const Text('Add task'),
            ),
            TextButton(
              onPressed: () => context.go(RoutePaths.completedTasks),
              child: const Text('Completed tasks'),
            ),
          ],
        ),
      ),
    );
  }
}
