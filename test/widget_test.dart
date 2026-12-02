import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:flutter_fitness_tracker/controllers/fitness_controller.dart';
import 'package:flutter_fitness_tracker/main.dart';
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
