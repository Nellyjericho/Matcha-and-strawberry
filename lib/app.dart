import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:matcha_and_strawberry/core/router/app_router.dart';
import 'package:matcha_and_strawberry/core/theme/app_theme.dart';

/// Root widget configuring routing and the Matcha & Strawberry theme.
class MatchaAndStrawberryApp extends ConsumerWidget {
  const MatchaAndStrawberryApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'Matcha & Strawberry',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      routerConfig: router,
    );
  }
}
