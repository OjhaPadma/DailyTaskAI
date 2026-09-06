import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../presentation/providers/auth_providers.dart';
import '../../presentation/screens/auth/login_screen.dart';
import '../../presentation/screens/auth/signup_screen.dart';
import '../../presentation/screens/tasks/add_task_screen.dart';
import '../../presentation/screens/tasks/task_completed_screen.dart';
import '../../presentation/screens/tasks/task_list_screen.dart';
import '../constants/route_paths.dart';

final goRouterProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(authNotifierProvider, (previous, next) {
    refresh.value++;
  });
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: RoutePaths.login,
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authNotifierProvider);
      if (auth.isLoading) {
        return null;
      }

      final loggedIn = auth.valueOrNull != null;
      final location = state.matchedLocation;
      final onAuthRoute =
          location == RoutePaths.login || location == RoutePaths.signup;

      if (!loggedIn && !onAuthRoute) {
        return RoutePaths.login;
      }
      if (loggedIn && onAuthRoute) {
        return RoutePaths.home;
      }
      return null;
    },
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
