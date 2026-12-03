import 'package:flutter/material.dart';

import '../controllers/fitness_controller.dart';
import '../theme/app_colors.dart';

/// Simple bar chart of the last 7 days — minutes per day.
class WeeklyChart extends StatelessWidget {
  final List<DaySummary> days;
  final int weekMinutes;
  final int weekCalories;

  const WeeklyChart({
    super.key,
    required this.days,
    required this.weekMinutes,
    required this.weekCalories,
  });

  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    final maxMinutes = days.fold<int>(
      0,
      (max, d) => d.minutes > max ? d.minutes : max,
    );
    return Container(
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
              const Text(
                'Weekly progress',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.text,
                ),
              ),
              Text(
                '$weekMinutes min • $weekCalories kcal',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Bars grow from the baseline and the minute labels fade in
          // when the screen appears.
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeOutCubic,
            builder: (context, anim, child) {
              return SizedBox(
                height: 140,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: days.map((d) {
                    final height = maxMinutes == 0
                        ? 4.0
                        : ((d.minutes / maxMinutes) * 88 + 4) * anim;
                    final isToday = d.date.day == DateTime.now().day &&
                        d.date.month == DateTime.now().month &&
                        d.date.year == DateTime.now().year;
                    return Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (d.minutes > 0)
                            Opacity(
                              opacity: anim,
                              child: Text(
                                '${d.minutes}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          const SizedBox(height: 4),
                          Container(
                            height: height,
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            decoration: BoxDecoration(
                              color: isToday
                                  ? AppColors.primary
                                  : AppColors.ringTrack,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _weekdays[d.date.weekday - 1],
                            style: TextStyle(
                              fontSize: 11,
                              color: isToday
                                  ? AppColors.text
                                  : AppColors.textSecondary,
                              fontWeight: isToday
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
