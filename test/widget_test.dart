import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:flutter_fitness_tracker/controllers/fitness_controller.dart';
import 'package:flutter_fitness_tracker/main.dart';

void main() {
  testWidgets('home shows title, stats and workouts', (tester) async {
    Get.put(FitnessController());
    await tester.pumpWidget(const FitnessApp());
    await tester.pump();
    expect(find.text('Fitness Tracker'), findsOneWidget);
    expect(find.text("Today's Workouts"), findsOneWidget);
    expect(find.text('Running'), findsOneWidget);
  });
}
