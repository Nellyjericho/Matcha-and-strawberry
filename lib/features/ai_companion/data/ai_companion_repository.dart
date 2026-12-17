import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:matcha_and_strawberry/core/services/supabase_provider.dart';
import 'package:matcha_and_strawberry/features/ai_companion/domain/schedule_proposal.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract interface class AiCompanionRepository {
  Future<ScheduleProposal> requestSchedule({
    required String request,
    required DateTime date,
  });

  Future<void> applyProposal(String messageId);
}

class SupabaseAiCompanionRepository implements AiCompanionRepository {
  const SupabaseAiCompanionRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<ScheduleProposal> requestSchedule({
    required String request,
    required DateTime date,
  }) async {
    late final FunctionResponse response;
    try {
      response = await _client.functions.invoke(
        'plan-schedule',
        body: {
          'request': request,
          'date': date.toIso8601String().split('T').first,
        },
      );
    } on FunctionsHttpException catch (error) {
      final details = error.details;
      final message = details is Map && details['code'] == 'ai_provider_unavailable'
          ? 'Matcha is taking a little breather. Please wait a moment and try again.'
          : details is Map && details['error'] is String
          ? details['error'] as String
          : 'Could not create a plan right now. Please try again.';
      throw AiCompanionException(message);
    } on FunctionsFetchException {
      throw const AiCompanionException(
        'Could not reach the planning service. Check your connection and try again.',
      );
    }

    final data = response.data;
    if (data is! Map<String, dynamic>) {
      throw const FormatException(
        'The scheduling service returned no proposal.',
      );
    }
    return ScheduleProposal.fromJson(data);
  }

  @override
  Future<void> applyProposal(String messageId) {
    return _client.rpc(
      'apply_ai_schedule_proposal',
      params: {'p_message_id': messageId},
    );
  }
}

class AiCompanionException implements Exception {
  const AiCompanionException(this.message);

  final String message;

  @override
  String toString() => message;
}

final aiCompanionRepositoryProvider = Provider<AiCompanionRepository?>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return client == null ? null : SupabaseAiCompanionRepository(client);
});
