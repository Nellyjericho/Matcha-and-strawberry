import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:matcha_and_strawberry/features/ai_companion/data/ai_companion_repository.dart';
import 'package:matcha_and_strawberry/features/ai_companion/domain/schedule_proposal.dart';
import 'package:matcha_and_strawberry/features/planner/presentation/planner_controller.dart';

class AiCompanionController extends AsyncNotifier<ScheduleProposal?> {
  @override
  Future<ScheduleProposal?> build() async => null;

  Future<void> createProposal({
    required String request,
    required DateTime date,
  }) async {
    final repository = ref.read(aiCompanionRepositoryProvider);
    if (repository == null) {
      throw StateError('Connect Supabase to use the scheduling assistant.');
    }

    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => repository.requestSchedule(request: request, date: date),
    );
  }

  Future<void> applyProposal() async {
    final proposal = state.value;
    if (proposal == null) return;

    final messageId = proposal.messageId;
    final repository = ref.read(aiCompanionRepositoryProvider);
    if (messageId == null || repository == null) return;

    await repository.applyProposal(messageId);
    await ref.read(plannerControllerProvider.notifier).refresh();
    state = const AsyncData(null);
  }

  void discardProposal() => state = const AsyncData(null);
}

final aiCompanionControllerProvider =
    AsyncNotifierProvider<AiCompanionController, ScheduleProposal?>(
      AiCompanionController.new,
    );
