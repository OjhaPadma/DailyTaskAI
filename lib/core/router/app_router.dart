// Concept: what GoRouter is
// A map from path → screen:
//
//
// /login              → LoginScreen
// /signup             → SignupScreen
// /                   → TaskListScreen
// /tasks/add          → AddTaskScreen
// /tasks/completed    → TaskCompletedScreen

import 'package:daily_task_ai/core/constants/route_paths.dart';
import 'package:daily_task_ai/presentation/screens/auth/login_screen.dart';
import 'package:daily_task_ai/presentation/screens/auth/signup_screen.dart';
import 'package:daily_task_ai/presentation/screens/tasks/add_task_screen.dart';
import 'package:daily_task_ai/presentation/screens/tasks/task_completed_screen.dart';
import 'package:daily_task_ai/presentation/screens/tasks/task_list_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final goRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: RoutePaths.login,
    routes: [
      GoRoute(
        path: RoutePaths.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: RoutePaths.signup,
        builder: (context, state) => const SignUpScreen(),
      ),
      GoRoute(
        path: RoutePaths.home,
        builder: (context, state) => const TaskListScreen(),
      ),
      GoRoute(
        path: RoutePaths.addTask,
        builder: (context, state) => const AddTaskScreen(),
      ),
      GoRoute(
        path: RoutePaths.completedTasks,
        builder: (context, state) => const TaskCompletedScreen(),
      ),
    ],
  );
});