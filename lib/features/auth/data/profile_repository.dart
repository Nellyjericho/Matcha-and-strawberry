import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:matcha_and_strawberry/core/services/supabase_provider.dart';
import 'package:matcha_and_strawberry/features/auth/domain/user_profile.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Contract for reading and saving the user's [UserProfile].
///
/// Using an abstract repository lets us swap between live Supabase queries,
/// offline preview mode, and unit-test fakes without changing any UI code.
abstract interface class ProfileRepository {
  Future<UserProfile?> fetchProfile(String userId);
  Future<UserProfile> upsertProfile(UserProfile profile);
}

/// Live PostgreSQL-backed profile repository using Supabase PostgREST.
class SupabaseProfileRepository implements ProfileRepository {
  const SupabaseProfileRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<UserProfile?> fetchProfile(String userId) async {
    final row = await _client
        .from('profiles')
        .select()
        .eq('id', userId)
        .maybeSingle();

    if (row == null) return null;
    return UserProfile.fromJson(row);
  }

  @override
  Future<UserProfile> upsertProfile(UserProfile profile) async {
    final row = await _client
        .from('profiles')
        .upsert(profile.toJson())
        .select()
        .single();

    return UserProfile.fromJson(row);
  }
}

/// In-memory profile repository used when Supabase credentials are omitted
/// (offline preview mode) or in unit tests.
class InMemoryProfileRepository implements ProfileRepository {
  final Map<String, UserProfile> _store = {};

  @override
  Future<UserProfile?> fetchProfile(String userId) async => _store[userId];

  @override
  Future<UserProfile> upsertProfile(UserProfile profile) async {
    _store[profile.id] = profile;
    return profile;
  }
}

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  if (client == null) {
    return InMemoryProfileRepository();
  }
  return SupabaseProfileRepository(client);
});
