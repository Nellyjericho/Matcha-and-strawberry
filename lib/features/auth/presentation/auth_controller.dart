import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:matcha_and_strawberry/core/widgets/mascot_avatar.dart';
import 'package:matcha_and_strawberry/features/auth/data/auth_repository.dart';
import 'package:matcha_and_strawberry/features/auth/data/profile_repository.dart';
import 'package:matcha_and_strawberry/features/auth/domain/user_profile.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Combined authentication + profile state driving app navigation guards.
@immutable
class SessionState {
  const SessionState({this.account, this.profile});

  final AuthAccount? account;
  final UserProfile? profile;

  bool get isSignedIn => account != null;

  bool get needsOnboarding =>
      account != null && !(profile?.onboardingCompleted ?? false);

  bool get isReady =>
      account != null && (profile?.onboardingCompleted ?? false);
}

/// Manages sign-in, sign-up, preview mode, and profile onboarding updates.
class SessionController extends AsyncNotifier<SessionState> {
  StreamSubscription<AuthAccount?>? _authSubscription;

  @override
  Future<SessionState> build() async {
    final authRepo = ref.watch(authRepositoryProvider);
    final profileRepo = ref.watch(profileRepositoryProvider);

    _authSubscription?.cancel();
    _authSubscription = authRepo.watchAccount().listen((account) {
      unawaited(_syncAccount(account));
    });
    ref.onDispose(() => _authSubscription?.cancel());

    return _loadSessionState(authRepo.currentAccount, profileRepo);
  }

  Future<void> _syncAccount(AuthAccount? account) async {
    final profileRepo = ref.read(profileRepositoryProvider);
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _loadSessionState(account, profileRepo),
    );
  }

  Future<SessionState> _loadSessionState(
    AuthAccount? account,
    ProfileRepository profileRepo,
  ) async {
    if (account == null) {
      return const SessionState();
    }
    final profile =
        await profileRepo.fetchProfile(account.id) ??
        UserProfile(id: account.id, displayName: '');
    return SessionState(account: account, profile: profile);
  }

  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final authRepo = ref.read(authRepositoryProvider);
      final account = await authRepo.signIn(email: email, password: password);
      await _syncAccount(account);
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return 'Unable to sign in right now. Please try again.';
    }
  }

  Future<String?> signUp({
    required String email,
    required String password,
  }) async {
    try {
      final authRepo = ref.read(authRepositoryProvider);
      final account = await authRepo.signUp(email: email, password: password);
      await _syncAccount(account);
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return 'Unable to create your account right now. Please try again.';
    }
  }

  /// Launches an offline preview session when Supabase isn't configured yet.
  Future<void> enterPreviewMode() async {
    final authRepo = ref.read(authRepositoryProvider);
    final account = await authRepo.signIn(
      email: 'preview@matcha.app',
      password: 'preview',
    );
    await _syncAccount(account);
  }

  Future<String?> completeOnboarding({
    required String displayName,
    required MascotKind mascot,
    required String wakeTime,
    required String sleepTime,
    required EnergyChronotype chronotype,
  }) async {
    final current = state.value;
    final account = current?.account;
    if (account == null) {
      return 'Your session expired. Please sign in again.';
    }

    try {
      final profileRepo = ref.read(profileRepositoryProvider);
      final base =
          current?.profile ?? UserProfile(id: account.id, displayName: '');
      final updated = base.copyWith(
        displayName: displayName.trim(),
        companionMascot: mascot,
        preferredWakeTime: wakeTime,
        preferredSleepTime: sleepTime,
        energyChronotype: chronotype,
        onboardingCompleted: true,
      );
      final saved = await profileRepo.upsertProfile(updated);
      state = AsyncData(SessionState(account: account, profile: saved));
      return null;
    } catch (_) {
      return 'Could not save your profile. Please check your connection.';
    }
  }

  Future<void> switchMascot(MascotKind mascot) async {
    final current = state.value;
    final account = current?.account;
    final profile = current?.profile;
    if (account == null || profile == null) return;

    final updated = profile.copyWith(companionMascot: mascot);
    final saved = await ref
        .read(profileRepositoryProvider)
        .upsertProfile(updated);
    state = AsyncData(SessionState(account: account, profile: saved));
  }

  Future<void> setTtsEnabled(bool enabled) async {
    final current = state.value;
    final account = current?.account;
    final profile = current?.profile;
    if (account == null || profile == null) return;

    final updated = profile.copyWith(ttsEnabled: enabled);
    final saved = await ref
        .read(profileRepositoryProvider)
        .upsertProfile(updated);
    state = AsyncData(SessionState(account: account, profile: saved));
  }

  Future<void> signOut() async {
    await ref.read(authRepositoryProvider).signOut();
    state = const AsyncData(SessionState());
  }
}

final sessionControllerProvider =
    AsyncNotifierProvider<SessionController, SessionState>(
      SessionController.new,
    );
