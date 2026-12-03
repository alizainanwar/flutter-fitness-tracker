import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/fitness_controller.dart';
import '../theme/app_colors.dart';
import '../widgets/month_summary_card.dart';
import '../widgets/workout_tile.dart';

/// One month's detail: its totals on top, then its workouts grouped
/// by day, newest first.
class MonthDetailScreen extends StatelessWidget {
  const MonthDetailScreen({super.key, required this.summary});

  final MonthSummary summary;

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
      appBar: AppBar(title: Text(summary.label)),
      body: Obx(() {
        final days = c.daysInMonth(summary.year, summary.month);
        final grouped = c.workoutsByDateForMonth(summary.year, summary.month);
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: days.length + 1,
          itemBuilder: (context, i) {
            if (i == 0) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: MonthSummaryCard(summary: summary),
              );
            }
            final day = days[i - 1];
            final dayWorkouts = grouped[day] ?? [];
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
                  (w) => WorkoutTile(
                    workout: w,
                    onDelete: () => c.deleteWorkout(w.id),
                  ),
                ),
                // Daily steps for this day, from the per-day record.
                Padding(
                  padding: const EdgeInsets.only(top: 2, bottom: 8, left: 4),
                  child: Text(
                    '${c.stepsForDay(day)} steps',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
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
