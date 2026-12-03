import 'package:flutter/material.dart';

import '../controllers/fitness_controller.dart';
import '../theme/app_colors.dart';

/// One month's totals — workouts, minutes, calories — as a card.
/// Tapping it (when onTap is given) opens that month's detail.
class MonthSummaryCard extends StatelessWidget {
  const MonthSummaryCard({super.key, required this.summary, this.onTap});

  final MonthSummary summary;
  final VoidCallback? onTap;

  Widget _stat(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.text,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
          boxShadow: const [AppColors.cardShadow],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  summary.label,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.text,
                  ),
                ),
                if (onTap != null)
                  const Icon(
                    Icons.chevron_right,
                    color: AppColors.textSecondary,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _stat('${summary.workoutCount}', 'Workouts'),
                _stat('${summary.totalMinutes}', 'Minutes'),
                _stat('${summary.totalCalories}', 'Calories'),
                _stat('${summary.totalSteps}', 'Steps'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
