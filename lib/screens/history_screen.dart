import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/fitness_controller.dart';
import '../theme/app_colors.dart';
import '../widgets/workout_tile.dart';

/// Full workout history, grouped by date, with delete on each workout.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  static const _months = [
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

  String _dateLabel(DateTime day) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final diff = today.difference(day).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return '${day.day} ${_months[day.month - 1]} ${day.year}';
  }

  @override
  Widget build(BuildContext context) {
    final c = Get.find<FitnessController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Workout history')),
      body: Obx(() {
        final grouped = c.workoutsByDate;
        final days = grouped.keys.toList()
          ..sort((a, b) => b.compareTo(a));
        if (days.isEmpty) {
          return const Center(
            child: Text(
              'No workouts yet',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: days.length,
          itemBuilder: (context, i) {
            final day = days[i];
            final dayWorkouts = grouped[day]!;
            final minutes = dayWorkouts.fold(
              0,
              (s, w) => s + w.durationMinutes,
            );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 10, top: 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _dateLabel(day),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.text,
                        ),
                      ),
                      Text(
                        '$minutes min • ${dayWorkouts.length} workouts',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                ...dayWorkouts.map(
                  (w) => Dismissible(
                    key: ValueKey(w.id),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      child: const Icon(Icons.delete, color: Colors.white),
                    ),
                    onDismissed: (_) => c.deleteWorkout(w.id),
                    child: WorkoutTile(
                      workout: w,
                      onDelete: () => c.deleteWorkout(w.id),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      }),
    );
  }
}
