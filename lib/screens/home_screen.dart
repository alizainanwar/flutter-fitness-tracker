import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/fitness_controller.dart';
import '../screens/history_screen.dart';
import '../widgets/add_workout_sheet.dart';
import '../widgets/stat_card.dart';
import '../widgets/stopwatch_card.dart';
import '../widgets/weekly_chart.dart';
import '../widgets/workout_tile.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<FitnessController>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fitness Tracker'),
        actions: [
          IconButton(
            onPressed: () => Get.to(() => const HistoryScreen()),
            icon: const Icon(Icons.history),
            tooltip: 'Workout history',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Aaj ki activity',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 14),
            Obx(
              () => Row(
                children: [
                  Expanded(
                    child: StatCard(
                      label: 'Steps',
                      value: '${c.stepsToday.value}',
                      unit: 'steps',
                      icon: Icons.directions_walk,
                      color: const Color(0xFF3B82F6),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: StatCard(
                      label: 'Calories',
                      value: '${c.todayCalories}',
                      unit: 'kcal',
                      icon: Icons.local_fire_department,
                      color: const Color(0xFFF97316),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: StatCard(
                      label: 'Active',
                      value: '${c.todayMinutes}',
                      unit: 'min',
                      icon: Icons.timer,
                      color: const Color(0xFF22C55E),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const StopwatchCard(),
            const SizedBox(height: 20),
            Obx(
              () => WeeklyChart(
                days: c.last7Days,
                weekMinutes: c.weekMinutes,
                weekCalories: c.weekCalories,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              "Today's Workouts",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 10),
            Obx(
              () {
                final today = c.todayWorkouts;
                if (today.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Text(
                      'No workouts yet today — tap + to log one.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  );
                }
                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: today.length,
                  itemBuilder: (context, i) =>
                      WorkoutTile(workout: today[i]),
                );
              },
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Get.bottomSheet(AddWorkoutSheet()),
        backgroundColor: const Color(0xFF22C55E),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
