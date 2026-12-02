import 'package:flutter/material.dart';
import '../controllers/fitness_controller.dart';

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
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF202B3D)),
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
                  color: Colors.white,
                ),
              ),
              Text(
                '$weekMinutes min • $weekCalories kcal',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 140,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: days.map((d) {
                final height = maxMinutes == 0
                    ? 4.0
                    : (d.minutes / maxMinutes) * 88 + 4;
                final isToday = d.date.day == DateTime.now().day &&
                    d.date.month == DateTime.now().month &&
                    d.date.year == DateTime.now().year;
                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (d.minutes > 0)
                        Text(
                          '${d.minutes}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                          ),
                        ),
                      const SizedBox(height: 4),
                      Container(
                        height: height,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          color: isToday
                              ? const Color(0xFF22C55E)
                              : const Color(0xFF22C55E).withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _weekdays[d.date.weekday - 1],
                        style: TextStyle(
                          fontSize: 11,
                          color: isToday ? Colors.white : Colors.grey,
                          fontWeight:
                              isToday ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
