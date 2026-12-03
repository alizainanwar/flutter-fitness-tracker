import 'package:flutter/material.dart';

import '../models/workout.dart';
import '../theme/app_colors.dart';

class WorkoutTile extends StatelessWidget {
  final Workout workout;
  final VoidCallback? onDelete;

  const WorkoutTile({super.key, required this.workout, this.onDelete});

  IconData get _icon {
    switch (workout.type) {
      case 'Running':
        return Icons.directions_run;
      case 'Yoga':
        return Icons.self_improvement;
      case 'Cycling':
        return Icons.directions_bike;
      case 'Gym':
        return Icons.fitness_center;
      default:
        return Icons.directions_walk;
    }
  }

  /// Each workout type gets its own tint, Dribbble style — the icon
  /// chip is coloured by the activity, not all green.
  Color get _tint {
    switch (workout.type) {
      case 'Running':
        return const Color(0xFF3B82F6);
      case 'Cycling':
        return const Color(0xFF8B5CF6);
      case 'Gym':
        return const Color(0xFFF97316);
      case 'Yoga':
        return const Color(0xFFEC4899);
      default:
        return const Color(0xFF22C55E);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: const [AppColors.cardShadow],
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _tint.withValues(alpha: 0.12),
          child: Icon(_icon, color: _tint),
        ),
        title: Text(
          workout.type,
          style: const TextStyle(
            color: AppColors.text,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          '${workout.durationMinutes} min',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${workout.calories} kcal',
              style: TextStyle(
                color: _tint,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (onDelete != null)
              IconButton(
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline),
                color: Colors.grey,
                tooltip: 'Delete workout',
              ),
          ],
        ),
      ),
    );
  }
}
