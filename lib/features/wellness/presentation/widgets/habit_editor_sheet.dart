import 'package:flutter/material.dart';
import 'package:matcha_and_strawberry/core/theme/app_palette.dart';
import 'package:matcha_and_strawberry/core/theme/app_theme.dart';
import 'package:matcha_and_strawberry/core/widgets/pixel_button.dart';
import 'package:matcha_and_strawberry/features/wellness/domain/habit_item.dart';

/// Draft returned when saving a new habit ritual.
class HabitDraft {
  const HabitDraft({
    required this.title,
    required this.iconKey,
    required this.timeOfDay,
  });

  final String title;
  final HabitIconKey iconKey;
  final HabitTimeOfDay timeOfDay;
}

/// Modal stationery sheet for creating a gentle daily ritual.
class HabitEditorSheet extends StatefulWidget {
  const HabitEditorSheet({super.key});

  static Future<HabitDraft?> show(BuildContext context) {
    return showModalBottomSheet<HabitDraft>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const HabitEditorSheet(),
    );
  }

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();

  HabitIconKey _iconKey = HabitIconKey.matchaCup;
  HabitTimeOfDay _timeOfDay = HabitTimeOfDay.morning;

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      HabitDraft(
        title: _titleController.text.trim(),
        iconKey: _iconKey,
        timeOfDay: _timeOfDay,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.85;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Container(
        decoration: BoxDecoration(
          color: palette.paperBackground,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
          border: Border(
            top: BorderSide(color: palette.ink, width: AppTheme.borderWidth),
            left: BorderSide(color: palette.ink, width: AppTheme.borderWidth),
            right: BorderSide(color: palette.ink, width: AppTheme.borderWidth),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.only(bottom: bottomInset),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 12, 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'New Daily Ritual',
                          style: textTheme.headlineSmall,
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: Icon(Icons.close, color: palette.ink),
                        ),
                      ],
                    ),
                  ),
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextFormField(
                            controller: _titleController,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: const InputDecoration(
                              labelText: 'Ritual Name',
                              hintText: 'e.g. Evening Tea',
                            ),
                            validator: (value) {
                              if ((value ?? '').trim().isEmpty) {
                                return 'Please enter a ritual name.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          Text('Sticker Icon', style: textTheme.labelLarge),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final icon in HabitIconKey.values)
                                GestureDetector(
                                  onTap: () => setState(() => _iconKey = icon),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 7,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _iconKey == icon
                                          ? palette.accentStrawberry
                                          : palette.surfaceMist,
                                      borderRadius: BorderRadius.circular(
                                        AppTheme.pixelRadius,
                                      ),
                                      border: Border.all(
                                        color: palette.ink,
                                        width: _iconKey == icon ? 2.0 : 1.5,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          icon.icon,
                                          size: 16,
                                          color: palette.ink,
                                        ),
                                        const SizedBox(width: 5),
                                        Text(
                                          icon.label,
                                          style: textTheme.labelSmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text('Time of Day', style: textTheme.labelLarge),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final slot in HabitTimeOfDay.values)
                                GestureDetector(
                                  onTap: () =>
                                      setState(() => _timeOfDay = slot),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 7,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _timeOfDay == slot
                                          ? palette.cardMatcha
                                          : palette.surfaceMist,
                                      borderRadius: BorderRadius.circular(
                                        AppTheme.pixelRadius,
                                      ),
                                      border: Border.all(
                                        color: palette.ink,
                                        width: _timeOfDay == slot ? 2.0 : 1.5,
                                      ),
                                    ),
                                    child: Text(
                                      slot.label,
                                      style: textTheme.labelSmall,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                    decoration: BoxDecoration(
                      color: palette.paperBackground,
                      border: Border(
                        top: BorderSide(
                          color: palette.ink,
                          width: AppTheme.borderWidth,
                        ),
                      ),
                    ),
                    child: PixelButton(
                      label: 'Save Ritual',
                      icon: Icons.check_rounded,
                      variant: PixelButtonVariant.primary,
                      expanded: true,
                      onPressed: _save,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
