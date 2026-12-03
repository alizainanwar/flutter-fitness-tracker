import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:flutter_fitness_tracker/controllers/fitness_controller.dart';
import 'package:flutter_fitness_tracker/controllers/stopwatch_controller.dart';
import 'package:flutter_fitness_tracker/main.dart';
import 'package:flutter_fitness_tracker/widgets/activity_rings.dart';
import 'package:flutter_fitness_tracker/widgets/weekly_chart.dart';
import 'package:flutter_fitness_tracker/widgets/workout_tile.dart';

void main() {
  setUpAll(() async {
    // GetStorage needs path_provider, which has no implementation in
    // flutter test — point it at a temp dir.
    final tempDir = await Directory.systemTemp.createTemp('fitness_test');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (MethodCall call) async {
        if (call.method == 'getApplicationDocumentsDirectory') {
          return tempDir.path;
        }
        return null;
      },
    );
    await GetStorage.init();
  });

  tearDown(() {
    Get.reset();
  });

  // The home screen now has a StopwatchCard, which does
  // Get.find<StopwatchController>() — register it for every test.
  setUp(() {
    Get.put(StopwatchController());
  });

  testWidgets('home shows title, stats and workouts', (tester) async {
    Get.put(FitnessController());
    await tester.pumpWidget(const FitnessApp());
    await tester.pump();
    expect(find.text('Fitness Tracker'), findsOneWidget);
    expect(find.text("Today's Workouts"), findsOneWidget);
    expect(find.text('Running'), findsOneWidget);
  });

  testWidgets('log a workout from the sheet', (tester) async {
    Get.put(FitnessController());
    await tester.pumpWidget(const FitnessApp());
    await tester.pump();
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    expect(find.text('Log a workout'), findsOneWidget);
    await tester.tap(find.text('Save workout'));
    await tester.pumpAndSettle();
    // The new Running workout is added on top — the demo list has one.
    expect(find.byType(WorkoutTile), findsNWidgets(4));
    expect(find.text('Workout added'), findsOneWidget);
    // Let the snackbar's dismiss timer finish, or the test fails on a
    // pending Timer after the tree is disposed.
    await tester.pump(const Duration(seconds: 5));
    // And let the dismiss animation finish, or its ticker leaks.
    await tester.pumpAndSettle();
  });

  testWidgets('weekly chart shows on home', (tester) async {
    Get.put(FitnessController());
    await tester.pumpWidget(const FitnessApp());
    await tester.pump();
    expect(find.text('Weekly progress'), findsOneWidget);
    expect(find.byType(WeeklyChart), findsOneWidget);
  });

  testWidgets('activity rings show on home', (tester) async {
    Get.put(FitnessController());
    await tester.pumpWidget(const FitnessApp());
    await tester.pump();
    expect(find.byType(ActivityRings), findsOneWidget);
    // Rings legend: each metric against its daily goal.
    expect(find.text('Steps'), findsWidgets);
    expect(find.text('Calories'), findsWidgets);
    expect(find.text('Active'), findsWidgets);
    expect(find.text('6500 / 10000'), findsOneWidget);
  });

  testWidgets('monthly records show this month totals', (tester) async {
    final c = Get.put(FitnessController());
    await tester.pumpWidget(const FitnessApp());
    await tester.pump();
    // Expected totals are computed from the saved workouts and the
    // per-day steps, not hardcoded — earlier tests may have added or
    // deleted workouts in the same GetStorage, so the count varies
    // by run order.
    final now = DateTime.now();
    final month = c.currentMonthSummary;
    expect(month, isNotNull);
    expect(month!.year, now.year);
    expect(month.month, now.month);
    final monthWorkouts = c.workoutsForMonth(now.year, now.month);
    expect(month.workoutCount, monthWorkouts.length);
    expect(
      month.totalMinutes,
      monthWorkouts.fold(0, (s, w) => s + w.durationMinutes),
    );
    expect(
      month.totalCalories,
      monthWorkouts.fold(0, (s, w) => s + w.calories),
    );
    expect(month.totalSteps, c.stepsForMonth(now.year, now.month));
    // Daily steps are stored per day.
    expect(c.stepsForDay(now), greaterThan(0));
    expect(find.text('This month'), findsOneWidget);
  });

  testWidgets('calendar icon opens monthly records', (tester) async {
    Get.put(FitnessController());
    await tester.pumpWidget(const FitnessApp());
    await tester.pump();
    await tester.ensureVisible(find.byIcon(Icons.calendar_month_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.calendar_month_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Monthly records'), findsOneWidget);
  });

  testWidgets('stopwatch starts and shows live time', (tester) async {
    Get.put(FitnessController());
    await tester.pumpWidget(const FitnessApp());
    await tester.pump();
    expect(find.text('Stopwatch'), findsOneWidget);
    expect(find.text('00:00.0'), findsOneWidget);
    // The rings hero pushed the stopwatch below the fold — scroll it
    // into view before tapping.
    await tester.ensureVisible(find.text('Start'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start'));
    await tester.pump(const Duration(milliseconds: 500));
    // The timer ticked — the display moved past 00:00.0.
    expect(find.text('00:00.0'), findsNothing);
    expect(find.text('Pause'), findsOneWidget);
    // Stop the timer or the test fails on a pending Timer.
    await tester.tap(find.text('Pause'));
    await tester.pump();
  });

  testWidgets('stopwatch log adds a workout', (tester) async {
    final c = Get.put(FitnessController());
    await tester.pumpWidget(const FitnessApp());
    await tester.pump();
    final before = c.workouts.length;
    await tester.ensureVisible(find.text('Start'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start'));
    await tester.pump(const Duration(seconds: 2));
    await tester.tap(find.text('Log it'));
    await tester.pumpAndSettle();
    expect(c.workouts.length, before + 1);
    // Timer reset after logging.
    expect(find.text('00:00.0'), findsOneWidget);
    expect(find.text('Workout added'), findsOneWidget);
    // Let the snackbar's dismiss timer finish, or the test fails on a
    // pending Timer after the tree is disposed.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('delete a workout from history', (tester) async {
    final c = Get.put(FitnessController());
    await tester.pumpWidget(const FitnessApp());
    await tester.pump();
    await tester.tap(find.byIcon(Icons.history));
    await tester.pumpAndSettle();
    expect(find.text('Workout history'), findsOneWidget);
    final before = c.workouts.length;
    expect(before, greaterThan(0));
    await tester.tap(find.byIcon(Icons.delete_outline).first);
    await tester.pumpAndSettle();
    expect(c.workouts.length, before - 1);
  });
}
