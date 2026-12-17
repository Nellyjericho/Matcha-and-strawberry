import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:matcha_and_strawberry/core/services/supabase_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Lightweight auth user identity decoupled from Supabase's SDK types.
class AuthAccount {
  const AuthAccount({
    required this.id,
    required this.email,
    this.isPreview = false,
  });

  final String id;
  final String email;
  final bool isPreview;
}

/// Contract for authentication actions and session observation.
abstract interface class AuthRepository {
  AuthAccount? get currentAccount;
  Stream<AuthAccount?> watchAccount();

  Future<AuthAccount> signIn({required String email, required String password});

  Future<AuthAccount> signUp({required String email, required String password});

  Future<void> signOut();
}

/// Live Supabase Auth repository.
class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client);

  final SupabaseClient _client;

  @override
  AuthAccount? get currentAccount => _toAccount(_client.auth.currentUser);

  @override
  Stream<AuthAccount?> watchAccount() {
    return _client.auth.onAuthStateChange.map(
      (event) => _toAccount(event.session?.user),
    );
  }

  @override
  Future<AuthAccount> signIn({
    required String email,
    required String password,
  }) async {
    final response = await _client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
    final user = response.user;
    if (user == null) {
      throw const AuthException('No user returned from sign in.');
    }
    return _toAccount(user)!;
  }

  @override
  Future<AuthAccount> signUp({
    required String email,
    required String password,
  }) async {
    final response = await _client.auth.signUp(
      email: email.trim(),
      password: password,
    );
    final user = response.user;
    if (user == null || response.session == null) {
      throw const AuthException(
        'Check your email to confirm your account, then sign in.',
      );
    }
    return _toAccount(user)!;
  }

  @override
  Future<void> signOut() => _client.auth.signOut();

  AuthAccount? _toAccount(User? user) {
    if (user == null) return null;
    return AuthAccount(id: user.id, email: user.email ?? '');
  }
}

/// Offline preview auth repository used when Supabase credentials aren't set
/// or inside tests.
class InMemoryAuthRepository implements AuthRepository {
  final _controller = StreamController<AuthAccount?>.broadcast();
  AuthAccount? _current;

  @override
  AuthAccount? get currentAccount => _current;

  @override
  Stream<AuthAccount?> watchAccount() => _controller.stream;

  @override
  Future<AuthAccount> signIn({
    required String email,
    required String password,
  }) async {
    _current = AuthAccount(
      id: 'preview-user',
      email: email.trim().isEmpty ? 'preview@matcha.app' : email.trim(),
      isPreview: true,
    );
    _controller.add(_current);
    return _current!;
  }

  @override
  Future<AuthAccount> signUp({
    required String email,
    required String password,
  }) => signIn(email: email, password: password);

  @override
  Future<void> signOut() async {
    _current = null;
    _controller.add(null);
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  if (client == null) {
    return InMemoryAuthRepository();
  }
  return SupabaseAuthRepository(client);
});
