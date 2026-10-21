import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wiggle/data/active_breaks.dart';
import 'package:wiggle/data/exercises.dart';
import 'package:wiggle/generated_localizations/app_localizations.dart';
import 'package:wiggle/models/exercise.dart';
import 'package:wiggle/screens/exercise_screen.dart';
import 'package:wiggle/screens/exercises_list_screen.dart';
import 'package:wiggle/services/reminder_policy.dart';
import 'package:wiggle/services/storage_service.dart';
import 'package:wiggle/widgets/habit_card.dart';

Widget host(Widget child) => MaterialApp(
  locale: const Locale('fr'),
  supportedLocales: const [Locale('fr')],
  localizationsDelegates: const [AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate],
  home: child,
);

void main() {
  final storage = StorageService.instance;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await storage.init();
  });

  test('catalogue keeps historical IDs and qualifies every new claim', () {
    expect(kExercises.length, 54);
    expect(kExercises.map((e) => e.id).toSet().length, kExercises.length);
    expect(kActiveBreaks.where((e) => e.discreet), isNotEmpty);
    expect(kActiveBreaks.where((e) => !e.discreet), isNotEmpty);
    for (final ex in kActiveBreaks) {
      expect(ex.durationSeconds, inInclusiveRange(60, 180));
      expect(ex.source, contains('https://'));
      expect(ex.benefit, isNotEmpty);
      expect(ex.englishInstruction, isNotEmpty);
      if (ex.evidence == ExerciseEvidence.studied) expect(ex.breaksSitting, isTrue);
    }
  });

  test('same-day repeats, expired streak, best streak and persistence', () async {
    final day = DateTime(2026, 10, 20);
    await storage.incrementBreaks(at: day, seconds: 120, active: true);
    await storage.incrementBreaks(at: day, seconds: 60);
    expect(storage.streakAt(day), 1);
    await storage.incrementBreaks(at: DateTime(2026, 10, 21));
    expect(storage.streakAt(DateTime(2026, 10, 21)), 2);
    expect(storage.streakAt(DateTime(2026, 10, 23)), 0);
    await storage.incrementBreaks(at: DateTime(2026, 10, 24));
    expect(storage.bestStreak, 2);
    await storage.init();
    expect(storage.totalBreaks, 4);
    expect(storage.activeDaysThisWeek(DateTime(2026, 10, 24)), 3);
    expect(storage.breaksOn(day), 2);
  });

  test('week boundary resets challenge and empty working days are valid', () async {
    await storage.incrementBreaks(at: DateTime(2026, 10, 18));
    expect(storage.activeDaysThisWeek(DateTime(2026, 10, 19)), 0);
    await storage.setActiveDays({});
    expect(storage.activeDays, isEmpty);
    await storage.setDailyGoal(100);
    expect(storage.dailyGoal, 6);
  });

  test('legacy totals survive; cosmetic reward never adds activity', () async {
    SharedPreferences.setMockInitialValues({'total_breaks': 77, 'streak': 8, 'last_active_day': '2026-10-20'});
    await storage.init();
    expect(storage.todayBreaks, 0);
    await storage.unlockGarden();
    await storage.unlockGarden();
    await storage.selectGarden(true);
    await storage.init();
    expect(storage.totalBreaks, 77);
    expect(storage.gardenSelected, isTrue);
    expect(storage.bestStreak, 8);
  });

  test('reminders stop after two unanswered and four daily prompts', () {
    final policy = ReminderPolicy();
    final day = DateTime(2026, 10, 21);
    policy.record(day); policy.record(day);
    expect(policy.canNotify(day), isFalse);
    policy.acknowledge();
    expect(policy.canNotify(day), isTrue);
    policy.record(day); policy.record(day); policy.acknowledge();
    expect(policy.canNotify(day), isFalse);
    final restored = ReminderPolicy(day: policy.day, sent: policy.sent, unanswered: policy.unanswered);
    expect(restored.canNotify(day), isFalse);
    expect(restored.canNotify(DateTime(2026, 10, 22)), isTrue);
  });

  testWidgets('library filters discreet and dynamic breaks on a small display', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(host(const ExercisesListScreen()));
    expect(find.textContaining('Marche dans le couloir'), findsOneWidget);
    await tester.tap(find.text('Discrets au bureau'));
    await tester.pump();
    expect(find.textContaining('Marche dans le couloir'), findsNothing);
    expect(find.textContaining('Élévations de talons'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('timer does not count an exercise without confirmation', (tester) async {
    const ex = Exercise(id: 'test', name: 'Test', emoji: '🌱', durationSeconds: 2,
      instruction: 'Test', category: ExerciseCategory.discret);
    await tester.pumpWidget(host(const ExerciseScreen(exercise: ex)));
    await tester.ensureVisible(find.text('C’EST PARTI 🔥').evaluate().isNotEmpty
      ? find.text('C’EST PARTI 🔥') : find.byIcon(Icons.play_arrow_rounded));
    await tester.tap(find.byIcon(Icons.play_arrow_rounded));
    await tester.pump(const Duration(seconds: 3));
    expect(storage.totalBreaks, 0);
    expect(find.text('J’ai réalisé cette pause'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('goal card supports large text', (tester) async {
    await tester.pumpWidget(host(const Scaffold(body: MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(1.6)),
      child: SingleChildScrollView(child: HabitCard()),
    ))));
    expect(tester.takeException(), isNull);
  });
}
