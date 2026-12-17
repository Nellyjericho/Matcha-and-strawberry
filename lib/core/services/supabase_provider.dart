import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:matcha_and_strawberry/core/config/app_env.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Indicates whether Supabase was initialized at app startup.
///
/// Overridden in `main.dart` after `Supabase.initialize(...)` succeeds, and
/// remains `false` in offline preview mode or widget tests.
final isSupabaseInitializedProvider = Provider<bool>((ref) => false);

/// Exposes the active [SupabaseClient] when configured, or `null` in offline
/// preview / test mode.
final supabaseClientProvider = Provider<SupabaseClient?>((ref) {
  final initialized = ref.watch(isSupabaseInitializedProvider);
  if (!initialized || !AppEnv.isSupabaseConfigured) {
    return null;
  }
  return Supabase.instance.client;
});
