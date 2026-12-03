import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/fitness_controller.dart';
import '../screens/history_screen.dart';
import '../screens/monthly_screen.dart';
import '../theme/app_colors.dart';
import '../widgets/activity_rings.dart';
import '../widgets/month_summary_card.dart';
import '../widgets/add_workout_sheet.dart';
import '../widgets/stat_card.dart';
import '../widgets/stopwatch_card.dart';
import '../widgets/weekly_chart.dart';
import '../widgets/workout_tile.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  String _today() {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final now = DateTime.now();
    return '${days[now.weekday - 1]}, ${now.day} ${months[now.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    final c = Get.find<FitnessController>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fitness Tracker'),
        actions: [
          IconButton(
            onPressed: () => Get.to(() => const MonthlyScreen()),
            icon: const Icon(Icons.calendar_month_outlined),
            tooltip: 'Monthly records',
          ),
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
            Text(
              _greeting(),
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _today(),
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 18),
            Obx(
              () => ActivityRings(
                steps: c.stepsToday.value,
                stepsGoal: FitnessController.stepsGoal,
                calories: c.todayCalories,
                caloriesGoal: FitnessController.caloriesGoal,
                activeMinutes: c.todayMinutes,
                activeGoal: FitnessController.activeGoal,
              ),
            ),
            const SizedBox(height: 16),
            // Stat cards fade and slide up when the screen appears.
            // The animation wraps the Obx (not the other way round):
            // reading observables inside the animation builder would
            // be an improper GetX use — the Obx must read them directly.
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOutCubic,
              builder: (context, anim, child) {
                return Opacity(
                  opacity: anim,
                  child: Transform.translate(
                    offset: Offset(0, 12 * (1 - anim)),
                    child: Obx(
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
                  ),
                );
              },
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
            Obx(() {
              final month = c.currentMonthSummary;
              if (month == null) return const SizedBox.shrink();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'This month',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 10),
                  MonthSummaryCard(
                    summary: month,
                    onTap: () => Get.to(() => const MonthlyScreen()),
                  ),
                  const SizedBox(height: 20),
                ],
              );
            }),
            const Text(
              "Today's Workouts",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.text,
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
                      style: TextStyle(color: AppColors.textSecondary),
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
