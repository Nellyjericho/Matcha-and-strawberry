import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:matcha_and_strawberry/core/services/supabase_provider.dart';
import 'package:matcha_and_strawberry/core/services/voice_service.dart';
import 'package:matcha_and_strawberry/core/theme/app_palette.dart';
import 'package:matcha_and_strawberry/core/widgets/companion_dialogue_box.dart';
import 'package:matcha_and_strawberry/core/widgets/mascot_avatar.dart';
import 'package:matcha_and_strawberry/core/widgets/pixel_button.dart';
import 'package:matcha_and_strawberry/core/widgets/pixel_frame_card.dart';
import 'package:matcha_and_strawberry/features/ai_companion/presentation/ai_companion_controller.dart';
import 'package:matcha_and_strawberry/features/auth/presentation/auth_controller.dart';
import 'package:matcha_and_strawberry/features/planner/domain/task_item.dart';
import 'package:matcha_and_strawberry/features/planner/presentation/planner_controller.dart';

class CompanionPlaceholderScreen extends ConsumerStatefulWidget {
  const CompanionPlaceholderScreen({super.key});

  @override
  ConsumerState<CompanionPlaceholderScreen> createState() =>
      _CompanionPlaceholderScreenState();
}

class _CompanionPlaceholderScreenState
    extends ConsumerState<CompanionPlaceholderScreen> {
  final _requestController = TextEditingController();
  final _voice = VoiceService();
  bool _isListening = false;
  bool _isSpeaking = false;

  @override
  void dispose() {
    _voice.cancelListening();
    _voice.stopSpeaking();
    _requestController.dispose();
    super.dispose();
  }

  Future<void> _toggleListening() async {
    if (_isListening) {
      await _voice.stopListening();
      if (mounted) setState(() => _isListening = false);
      return;
    }

    final started = await _voice.startListening(
      onResult: (text) {
        if (!mounted) return;
        setState(() {
          _requestController.text = text;
          _requestController.selection = TextSelection.fromPosition(
            TextPosition(offset: text.length),
          );
        });
      },
    );
    if (mounted) setState(() => _isListening = started);
  }

  Future<void> _speak(String text) async {
    final preferences = await SharedPreferences.getInstance();
    final enabled =
        preferences.getBool('tts_enabled') ??
        ref.read(sessionControllerProvider).value?.profile?.ttsEnabled ??
        true;
    if (!enabled) return;
    final rate = preferences.getDouble('tts_rate') ?? 0.47;
    await _voice.setSpeechRate(rate);
    if (mounted) setState(() => _isSpeaking = true);
    await _voice.speak(text);
    if (mounted) setState(() => _isSpeaking = false);
  }

  Future<void> _requestPlan() async {
    final request = _requestController.text.trim();
    if (request.isEmpty) return;
    try {
      await ref
          .read(aiCompanionControllerProvider.notifier)
          .createProposal(
            request: request,
            date: ref.read(selectedDateProvider),
          );
      final proposal = ref.read(aiCompanionControllerProvider).value;
      if (proposal != null) {
        await _speak(proposal.summary);
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }

  Future<void> _applyPlan() async {
    try {
      await ref.read(aiCompanionControllerProvider.notifier).applyProposal();
      if (mounted) {
        _requestController.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Your schedule has been updated.')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not apply the plan: $error')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final mascot =
        ref.watch(sessionControllerProvider).value?.profile?.companionMascot ??
        MascotKind.matcha;
    final isSupabaseReady = ref.watch(isSupabaseInitializedProvider);
    final proposalAsync = ref.watch(aiCompanionControllerProvider);
    final List<TaskItem> tasks =
        ref.watch(plannerControllerProvider).value ?? const [];

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('AI Companion')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(40, 20, 20, 24),
        children: [
          CompanionDialogueBox(
            mascot: mascot,
            statusLabel: isSupabaseReady ? 'Ready to plan' : 'Setup needed',
            message: isSupabaseReady
                ? 'Tell me what you need today. I will prepare a plan for you to review before anything changes.'
                : 'Connect Supabase and deploy the planning function to start using me.',
            onSpeakTap: _isSpeaking
                ? () => _voice.stopSpeaking()
                : () => _speak(
                    isSupabaseReady
                        ? 'Tell me what you need today. I will prepare a plan for you to review before anything changes.'
                        : 'Connect Supabase and deploy the planning function to start using me.',
                  ),
          ),
          const SizedBox(height: 20),
          PixelFrameCard(
            backgroundColor: palette.surfaceMist,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Plan with Matcha', style: textTheme.titleMedium),
                const SizedBox(height: 8),
                TextField(
                  controller: _requestController,
                  enabled: isSupabaseReady && !proposalAsync.isLoading,
                  minLines: 2,
                  maxLines: 4,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: 'What would you like help with?',
                    hintText:
                        'Plan my study blocks around low energy this afternoon.',
                    suffixIcon: IconButton(
                      tooltip: _isListening
                          ? 'Stop listening'
                          : 'Speak request',
                      onPressed: isSupabaseReady && !proposalAsync.isLoading
                          ? _toggleListening
                          : null,
                      icon: Icon(
                        _isListening
                            ? Icons.stop_circle_rounded
                            : Icons.mic_rounded,
                        color: _isListening
                            ? palette.primaryBerry
                            : palette.ink,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                PixelButton(
                  label: proposalAsync.isLoading ? 'Planning…' : 'Create Plan',
                  icon: Icons.auto_awesome_rounded,
                  expanded: true,
                  onPressed: isSupabaseReady && !proposalAsync.isLoading
                      ? _requestPlan
                      : null,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          proposalAsync.when(
            loading: () => Center(
              child: CircularProgressIndicator(color: palette.primaryBerry),
            ),
            error: (error, _) => PixelFrameCard(
              backgroundColor: palette.accentStrawberry,
              child: Text('Could not create a plan: $error'),
            ),
            data: (proposal) {
              if (proposal == null) return const SizedBox.shrink();
              return PixelFrameCard(
                backgroundColor: palette.cardMatcha,
                washiTapeColor: palette.accentStrawberry,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Preview your plan', style: textTheme.titleMedium),
                    const SizedBox(height: 6),
                    Text(proposal.summary, style: textTheme.bodySmall),
                    const SizedBox(height: 14),
                    for (final change in proposal.changes) ...[
                      _ScheduleChangeCard(
                        title: _taskTitle(tasks, change.taskId),
                        start: change.scheduledStart,
                        end: change.scheduledEnd,
                        reason: change.reason,
                      ),
                      const SizedBox(height: 10),
                    ],
                    if (proposal.changes.isEmpty)
                      Text(
                        'No task changes are needed for this request.',
                        style: textTheme.bodySmall,
                      ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: PixelButton(
                            label: 'Discard',
                            variant: PixelButtonVariant.paper,
                            expanded: true,
                            onPressed: () => ref
                                .read(aiCompanionControllerProvider.notifier)
                                .discardProposal(),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: PixelButton(
                            label: 'Apply Plan',
                            icon: Icons.check_rounded,
                            expanded: true,
                            onPressed: _applyPlan,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  String _taskTitle(List<TaskItem> tasks, String taskId) {
    for (final task in tasks) {
      if (task.id == taskId) return task.title;
    }
    return 'Task';
  }
}

class _ScheduleChangeCard extends StatelessWidget {
  const _ScheduleChangeCard({
    required this.title,
    required this.start,
    required this.end,
    required this.reason,
  });

  final String title;
  final DateTime start;
  final DateTime end;
  final String reason;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final time = DateFormat('EEE, MMM d · h:mm a').format(start.toLocal());
    final endTime = DateFormat('h:mm a').format(end.toLocal());
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border.all(color: context.palette.ink, width: 1.5),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: textTheme.labelLarge),
          const SizedBox(height: 3),
          Text('$time – $endTime', style: textTheme.bodySmall),
          const SizedBox(height: 3),
          Text(reason, style: textTheme.bodySmall),
        ],
      ),
    );
  }
}
