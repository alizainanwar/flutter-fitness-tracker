import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Hero activity rings (Dribbble / Apple Health style): three
/// concentric rings — Steps, Calories, Active minutes — each sweeping
/// toward its daily goal. The rings sit on the left and the three
/// stat rows on the right, in one row. The hero number (steps) sits
/// in the middle of the rings.
class ActivityRings extends StatelessWidget {
  const ActivityRings({
    super.key,
    required this.steps,
    required this.stepsGoal,
    required this.calories,
    required this.caloriesGoal,
    required this.activeMinutes,
    required this.activeGoal,
  });

  final int steps;
  final int stepsGoal;
  final int calories;
  final int caloriesGoal;
  final int activeMinutes;
  final int activeGoal;

  double _progress(int value, int goal) =>
      goal <= 0 ? 0 : (value / goal).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    final rings = [
      _Ring(
        progress: _progress(steps, stepsGoal),
        color: const Color(0xFF3B82F6),
        label: 'Steps',
        value: '$steps',
        goal: '$stepsGoal',
        icon: Icons.directions_walk,
      ),
      _Ring(
        progress: _progress(calories, caloriesGoal),
        color: const Color(0xFFF97316),
        label: 'Calories',
        value: '$calories',
        goal: '$caloriesGoal kcal',
        icon: Icons.local_fire_department,
      ),
      _Ring(
        progress: _progress(activeMinutes, activeGoal),
        color: const Color(0xFF22C55E),
        label: 'Active',
        value: '$activeMinutes',
        goal: '$activeGoal min',
        icon: Icons.timer,
      ),
    ];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
        boxShadow: const [AppColors.cardShadow],
      ),
      // The rings sweep in from empty and the steps number counts up
      // when the screen appears (Dribbble / Apple Health style).
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 1200),
        curve: Curves.easeOutCubic,
        builder: (context, anim, child) {
          return Row(
            children: [
              SizedBox(
                width: 140,
                height: 140,
                child: CustomPaint(
                  painter: _RingsPainter(rings, anim),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${(steps * anim).round()}',
                          style: const TextStyle(
                            color: AppColors.text,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const Text(
                          'steps',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: rings.map((r) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(7),
                            decoration: BoxDecoration(
                              color: r.color.withValues(alpha: 0.12),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(r.icon, color: r.color, size: 18),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  r.label,
                                  style: const TextStyle(
                                    color: AppColors.text,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 1),
                                Text(
                                  '${r.value} / ${r.goal}',
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Ring {
  const _Ring({
    required this.progress,
    required this.color,
    required this.label,
    required this.value,
    required this.goal,
    required this.icon,
  });

  final double progress;
  final Color color;
  final String label;
  final String value;
  final String goal;
  final IconData icon;
}

class _RingsPainter extends CustomPainter {
  _RingsPainter(this.rings, this.anim);

  final List<_Ring> rings;

  /// Entrance progress 0 → 1: the rings sweep in from empty.
  final double anim;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const stroke = 11.0;
    // Radii from the outside in, one ring per metric.
    final radii = [
      size.width / 2 - stroke / 2,
      size.width / 2 - stroke * 1.5 - 6,
      size.width / 2 - stroke * 2.5 - 12,
    ];
    for (var i = 0; i < rings.length; i++) {
      final r = rings[i];
      final radius = radii[i];
      // Track.
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = AppColors.ringTrack
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.round,
      );
      // Progress arc, starting at the top, scaled by the entrance
      // animation so the rings sweep in from empty.
      final sweep = r.progress * anim;
      if (sweep > 0) {
        canvas.drawArc(
          Rect.fromCircle(center: center, radius: radius),
          -math.pi / 2,
          sweep * 2 * math.pi,
          false,
          Paint()
            ..color = r.color
            ..style = PaintingStyle.stroke
            ..strokeWidth = stroke
            ..strokeCap = StrokeCap.round,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _RingsPainter old) => old.rings != rings;
}
