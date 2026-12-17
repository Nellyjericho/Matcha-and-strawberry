import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:matcha_and_strawberry/app.dart';
import 'package:matcha_and_strawberry/core/config/app_env.dart';
import 'package:matcha_and_strawberry/core/services/supabase_provider.dart';
import 'package:matcha_and_strawberry/core/services/notification_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService().initialize();

  var supabaseInitialized = false;
  if (AppEnv.isSupabaseConfigured) {
    await Supabase.initialize(
      url: AppEnv.supabaseUrl,
      publishableKey: AppEnv.supabasePublishableKey,
    );
    supabaseInitialized = true;
  }

  runApp(
    ProviderScope(
      overrides: [
        isSupabaseInitializedProvider.overrideWithValue(supabaseInitialized),
      ],
      child: const MatchaAndStrawberryApp(),
    ),
  );

  WidgetsBinding.instance.addPostFrameCallback((_) {
    unawaited(NotificationService().requestPermissions());
  });
}
