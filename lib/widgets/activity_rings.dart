import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Hero activity rings (Dribbble / Apple Health style): three
/// concentric rings — Steps, Calories, Active minutes — each sweeping
/// toward its daily goal. The hero number (steps) sits in the middle,
/// and a legend row below shows each metric against its goal.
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
      ),
      _Ring(
        progress: _progress(calories, caloriesGoal),
        color: const Color(0xFFF97316),
        label: 'Calories',
        value: '$calories',
        goal: '$caloriesGoal kcal',
      ),
      _Ring(
        progress: _progress(activeMinutes, activeGoal),
        color: const Color(0xFF22C55E),
        label: 'Active',
        value: '$activeMinutes',
        goal: '$activeGoal min',
      ),
    ];
    return Container(
      padding: const EdgeInsets.all(20),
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
          return Column(
            children: [
              SizedBox(
                width: 170,
                height: 170,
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
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const Text(
                          'steps',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: rings.map((r) {
                  return Column(
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 9,
                            height: 9,
                            decoration: BoxDecoration(
                              color: r.color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            r.label,
                            style: const TextStyle(
                              color: AppColors.text,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${r.value} / ${r.goal}',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  );
                }).toList(),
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
  });

  final double progress;
  final Color color;
  final String label;
  final String value;
  final String goal;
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
