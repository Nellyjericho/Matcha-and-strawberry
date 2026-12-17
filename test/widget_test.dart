import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:matcha_and_strawberry/app.dart';
import 'package:matcha_and_strawberry/core/theme/app_colors.dart';
import 'package:matcha_and_strawberry/core/theme/app_palette.dart';
import 'package:matcha_and_strawberry/core/theme/app_theme.dart';
import 'package:matcha_and_strawberry/core/widgets/mascot_avatar.dart';
import 'package:matcha_and_strawberry/core/widgets/pixel_button.dart';
import 'package:matcha_and_strawberry/features/auth/domain/user_profile.dart';
import 'package:matcha_and_strawberry/features/design_system/presentation/design_system_gallery_screen.dart';
import 'package:matcha_and_strawberry/features/planner/domain/task_item.dart';
import 'package:matcha_and_strawberry/features/settings/presentation/settings_screen.dart';
import 'package:matcha_and_strawberry/features/wellness/domain/habit_item.dart';
import 'package:matcha_and_strawberry/features/wellness/domain/wellness_checkin.dart';
import 'package:matcha_and_strawberry/features/wellness/presentation/wellness_screen.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  test('AppColors matches the exact Matcha & Strawberry hex palette', () {
    expect(AppColors.pressedBerry, const Color(0xFFC66F80));
    expect(AppColors.strawberryMilk, const Color(0xFFF4C7D0));
    expect(AppColors.cloudMist, const Color(0xFFECEBF1));
    expect(AppColors.deepMatchaInk, const Color(0xFF4A6644));
    expect(AppColors.matchaSage, const Color(0xFF9FAA74));
    expect(AppColors.matchaCream, const Color(0xFFD7DAB3));
    expect(AppColors.washiCream, const Color(0xFFECE3D2));
  });

  test('WellnessCheckin and HabitItem round-trip snake_case Supabase JSON', () {
    final checkin = WellnessCheckin(
      id: 'chk-1',
      userId: 'user-1',
      checkinDate: DateTime(2026, 12, 16),
      moodLevel: 4,
      moodTag: MoodTag.calm,
      energyLevel: 3,
      hydrationCups: 5,
      sleepHours: 7.5,
      journalNote: 'Slow matcha morning',
    );
    final checkinJson = checkin.toJson();
    expect(checkinJson['checkin_date'], '2026-12-16');
    expect(checkinJson['mood_tag'], 'calm');
    expect(WellnessCheckin.fromJson(checkinJson), checkin);

    const habit = HabitItem(
      id: 'hab-1',
      userId: 'user-1',
      title: 'Evening Stretch',
      iconKey: HabitIconKey.stretch,
      targetTimeOfDay: HabitTimeOfDay.evening,
    );
    final habitJson = habit.toJson();
    expect(habitJson['icon_key'], 'stretch');
    expect(habitJson['target_time_of_day'], 'evening');
    expect(HabitItem.fromJson(habitJson), habit);
  });

  test(
    'Expanded positive and difficult mood tags round-trip through storage',
    () {
      final base = WellnessCheckin(
        id: 'checkin-2',
        userId: 'user-1',
        checkinDate: DateTime(2026, 12, 17),
      );

      for (final mood in [MoodTag.grateful, MoodTag.overwhelmed]) {
        final json = base.copyWith(moodTag: mood).toJson();
        expect(json['mood_tag'], mood.name);
        expect(WellnessCheckin.fromJson(json).moodTag, mood);
      }
    },
  );

  test('UserProfile round-trips snake_case Supabase JSON', () {
    const profile = UserProfile(
      id: 'user-123',
      displayName: 'Nelly',
      companionMascot: MascotKind.strawberry,
      preferredWakeTime: '08:00',
      preferredSleepTime: '23:30',
      energyChronotype: EnergyChronotype.night,
      ttsEnabled: false,
      onboardingCompleted: true,
      timezone: 'Africa/Nairobi',
    );

    final json = profile.toJson();
    expect(json['companion_mascot'], 'strawberry');
    expect(json['energy_chronotype'], 'night');
    expect(json['onboarding_completed'], isTrue);

    final decoded = UserProfile.fromJson(json);
    expect(decoded, profile);
  });

  test('TaskItem round-trips snake_case Supabase JSON', () {
    final start = DateTime.utc(2026, 12, 16, 9, 30);
    final end = DateTime.utc(2026, 12, 16, 10, 15);
    final task = TaskItem(
      id: 'task-1',
      userId: 'user-123',
      title: 'Evening journaling',
      notes: 'Tea + gratitude',
      category: TaskCategory.selfCare,
      priority: 3,
      energyRequired: TaskEnergy.low,
      estimatedMinutes: 45,
      scheduledStart: start,
      scheduledEnd: end,
      status: TaskStatus.scheduled,
      isAiSuggested: true,
    );

    final json = task.toJson();
    expect(json['category'], 'self_care');
    expect(json['energy_required'], 'low');
    expect(json['estimated_minutes'], 45);
    expect(json['is_ai_suggested'], isTrue);

    final decoded = TaskItem.fromJson(json);
    expect(decoded, task);
  });

  testWidgets('PixelButton invokes onPressed when tapped', (tester) async {
    var tapped = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: PixelButton(
            label: 'Test Action',
            onPressed: () => tapped = true,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Test Action'));
    await tester.pumpAndSettle();

    expect(tapped, isTrue);
  });

  testWidgets(
    'SettingsScreen renders cleanly at 360px width without overflow',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const SettingsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('Matcha'), findsOneWidget);
      expect(find.text('Strawberry'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('DesignSystemGalleryScreen renders and switches bottom tabs', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const DesignSystemGalleryScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Matcha & Strawberry'), findsOneWidget);
    expect(find.text('Palette Tokens'), findsNothing);
    expect(find.text('MATCHA'), findsOneWidget);

    final context = tester.element(find.text('Matcha & Strawberry'));
    expect(context.palette.paperBackground, AppColors.washiCream);

    await tester.tap(find.text('Strawberry'));
    await tester.pumpAndSettle();

    expect(find.text('STRAWBERRY'), findsOneWidget);

    await tester.tap(find.text('Wellness'));
    await tester.pumpAndSettle();

    expect(find.text('Wellness Tab'), findsOneWidget);
  });

  testWidgets(
    'Phase 1 & 2 flow: Auth preview -> Onboarding -> Create & complete task -> Sign out',
    (tester) async {
      await tester.pumpWidget(
        const ProviderScope(child: MatchaAndStrawberryApp()),
      );
      await tester.pumpAndSettle();

      // Starts on AuthScreen with Offline Preview option
      expect(find.text('Preview Without Account'), findsOneWidget);
      await tester.ensureVisible(find.text('Preview Without Account'));
      await tester.tap(find.text('Preview Without Account'));
      await tester.pumpAndSettle();

      // Step 1: Display Name
      expect(find.text('STEP 1 / 3'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Nelly');
      await tester.tap(find.text('Next Step'));
      await tester.pumpAndSettle();

      // Step 2: Mascot selection
      expect(find.text('STEP 2 / 3'), findsOneWidget);
      await tester.tap(find.text('Strawberry'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next Step'));
      await tester.pumpAndSettle();

      // Step 3: Daily rhythm
      expect(find.text('STEP 3 / 3'), findsOneWidget);
      await tester.tap(find.text('Start Planning'));
      await tester.pumpAndSettle();

      // Arrives at TodayPlannerScreen with seeded timeline & inbox tasks
      expect(find.text('Timeline'), findsOneWidget);
      expect(find.text('Task Inbox'), findsOneWidget);
      expect(find.text('Brew matcha & plan gentle priorities'), findsOneWidget);

      // Create a new task via TaskEditorSheet
      await tester.tap(find.text('Add Task or Time Block'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Task Title'),
        'Buy fresh strawberries',
      );
      await tester.tap(find.text('Add to Inbox'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Buy fresh strawberries'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Buy fresh strawberries'), findsOneWidget);

      // Toggle completion on first task
      await tester.tap(
        find.byIcon(Icons.check_box_outline_blank_rounded).first,
      );
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.check_box_rounded), findsOneWidget);

      // Navigate to Wellness tab: mood, hydration, and custom ritual
      await tester.tap(find.text('Wellness'));
      await tester.pumpAndSettle();

      expect(find.text('Mood & Energy Check-In'), findsOneWidget);
      await tester.tap(find.text('Energized'));
      await tester.pumpAndSettle();

      final wellnessScroll = find.descendant(
        of: find.byType(WellnessScreen),
        matching: find.byType(Scrollable),
      );
      await tester.ensureVisible(find.text('Sleep & Reflection Note'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sleep & Reflection Note'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, 'Gentle Note'),
        'Cozy matcha day',
      );
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Cozy matcha day'), findsOneWidget);

      await tester.ensureVisible(find.text('+1 Cup Water'));
      await tester.pumpAndSettle();
      expect(find.text('3 / 8 CUPS'), findsOneWidget);
      await tester.tap(find.text('+1 Cup Water'));
      await tester.pumpAndSettle();
      expect(find.text('4 / 8 CUPS'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Add Daily Ritual'),
        200,
        scrollable: wellnessScroll,
      );
      await tester.tap(find.text('Add Daily Ritual'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Ritual Name'),
        'Bedtime Chamomile',
      );
      await tester.tap(find.text('Save Ritual'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Bedtime Chamomile'),
        200,
        scrollable: wellnessScroll,
      );
      expect(find.text('Bedtime Chamomile'), findsOneWidget);

      // Navigate to Settings and Sign Out
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();

      expect(find.text('Nelly'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byIcon(Icons.logout_rounded),
        200,
        scrollable: find.descendant(
          of: find.byType(SettingsScreen),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.tap(find.text('Sign Out'));
      await tester.pumpAndSettle();

      expect(find.text('Preview Without Account'), findsOneWidget);
    },
  );
}
