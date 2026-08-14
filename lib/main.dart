import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
void main() {
  runApp(const ProviderScope(child: MyApp()));
}
//goRouterProvider lives in Riverpod. To read it you need a Consumer widget
class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context,WidgetRef ref) {
    final router = ref.watch(goRouterProvider);
    return MaterialApp.router(
      title: 'DailyTaskAI',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6366F1)),
      ),
      //hands navigation to GoRouter (routes, back button, deep links).
      routerConfig: router,
    );
  }
}


