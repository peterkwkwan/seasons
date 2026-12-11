import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seasons_app/models/diary.dart';
import 'package:seasons_app/screens/history_screen.dart';
import 'package:seasons_app/screens/today_screen.dart';
import 'package:seasons_app/screens/welcome_screen.dart';
import 'package:seasons_app/theme/seasons_colors.dart';
import 'package:seasons_app/theme/seasons_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pump(WidgetTester tester, Widget home) async {
    tester.view.physicalSize = const Size(412, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final wrapped = home is WelcomeScreen ? home : Scaffold(body: home);
    await tester.pumpWidget(
      MaterialApp(theme: seasonsTheme(), home: wrapped),
    );
  }

  testWidgets('welcome keeps the plum frame and the enrollment footer', (tester) async {
    await pump(
      tester,
      WelcomeScreen(busy: false, error: null, onGoogle: () {}),
    );
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.textContaining('Find your'), findsOneWidget);
    expect(
      find.textContaining('Enrollment shares your name and recent check-ins'),
      findsOneWidget,
    );
    expect(find.text('Privacy policy'), findsOneWidget);
    expect(find.text('Terms of use'), findsOneWidget);
    expect(find.textContaining('isn’t shared automatically'), findsNothing);
    expect(
      tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
      SeasonsColors.plum,
    );
  });

  testWidgets('save stays off until all six scores are set', (tester) async {
    await pump(
      tester,
      TodayScreen(
        today: DateTime.utc(2026, 12, 9),
        saved: null,
        onSave: (_) async => null,
      ),
    );
    FilledButton saveButton() {
      return tester.widget<FilledButton>(
        find.descendant(
          of: find.byKey(const Key('save-check-in')),
          matching: find.byType(FilledButton),
        ),
      );
    }

    expect(saveButton().onPressed, isNull);
    expect(find.text('Set all six to save.'), findsOneWidget);
    for (final symptom in Symptom.values) {
      await tester.tap(find.byKey(ValueKey('score-${symptom.name}-mild')));
      await tester.pump();
    }
    expect(saveButton().onPressed, isNotNull);
    expect(find.text('Set all six to save.'), findsNothing);
    expect(find.text(sampleSleep), findsOneWidget);
    expect(find.text(sampleSteps), findsOneWidget);
    expect(find.text('Symptom tracking, not a diagnosis.'), findsOneWidget);
    expect(find.text('How are you feeling today?'), findsOneWidget);
    expect(find.text('Overall feeling'), findsOneWidget);
  });

  testWidgets('overall feeling is optional and uses the plum selected face', (tester) async {
    CheckIn? saved;
    await pump(
      tester,
      TodayScreen(
        today: DateTime.utc(2026, 12, 9),
        saved: null,
        onSave: (draft) async {
          saved = draft;
          return null;
        },
      ),
    );

    FilledButton saveButton() {
      return tester.widget<FilledButton>(
        find.descendant(
          of: find.byKey(const Key('save-check-in')),
          matching: find.byType(FilledButton),
        ),
      );
    }

    expect(find.text('Rough'), findsOneWidget);
    expect(find.text('Low'), findsOneWidget);
    expect(find.text('Okay'), findsOneWidget);
    expect(find.text('Good'), findsOneWidget);
    expect(find.text('Great'), findsOneWidget);
    expect(tester.widget<Text>(find.text('Okay')).style?.color, SeasonsColors.plum);
    expect(saveButton().onPressed, isNull);

    for (final symptom in Symptom.values) {
      await tester.tap(find.byKey(ValueKey('score-${symptom.name}-none')));
      await tester.pump();
    }
    await tester.tap(find.byKey(const Key('save-check-in')));
    await tester.pump();
    await tester.pump();
    expect(saved?.overallFeeling, isNull);

    await tester.tap(find.byKey(const ValueKey('feeling-okay')));
    await tester.pump();
    expect(tester.widget<Text>(find.text('Okay')).style?.color, SeasonsColors.creamButton);
    expect(tester.widget<Text>(find.text('Rough')).style?.color, SeasonsColors.plum);
    await tester.tap(find.byKey(const Key('save-check-in')));
    await tester.pump();
    await tester.pump();
    expect(saved?.overallFeeling, OverallFeeling.okay);

    await tester.tap(find.byKey(const ValueKey('feeling-rough')));
    await tester.pump();
    expect(tester.widget<Text>(find.text('Rough')).style?.color, SeasonsColors.creamButton);
    expect(tester.widget<Text>(find.text('Okay')).style?.color, SeasonsColors.plum);
  });

  testWidgets('today opens the editor and an earlier empty day does not', (tester) async {
    final today = DateTime.utc(2026, 12, 9);
    var opened = false;
    await pump(
      tester,
      HistoryScreen(
        today: today,
        checkIns: {
          '2026-12-09': CheckIn(
            logDate: today,
            scores: {
              for (final symptom in Symptom.values) symptom: Score.mild,
            },
            overallFeeling: OverallFeeling.low,
            note: 'Warm at 2.',
          ),
        },
        onOpenToday: () => opened = true,
      ),
    );
    expect(find.text("Edit today's check-in"), findsOneWidget);
    expect(find.text('Overall feeling'), findsOneWidget);
    expect(find.text('Low'), findsOneWidget);
    expect(find.textContaining('Warm at 2.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('open-today')));
    expect(opened, isTrue);

    await tester.tap(find.text('8'));
    await tester.pump();
    expect(find.text("Edit today's check-in"), findsNothing);
    expect(find.text('Log today'), findsNothing);
    expect(find.text('No check-in for this day.'), findsOneWidget);
  });
}
