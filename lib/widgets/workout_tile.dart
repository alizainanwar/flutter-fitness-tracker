import 'package:flutter/material.dart';
import '../models/workout.dart';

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

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF202B3D)),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xFF22C55E).withValues(alpha: 0.15),
          child: Icon(_icon, color: const Color(0xFF22C55E)),
        ),
        title: Text(
          workout.type,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          '${workout.durationMinutes} min',
          style: const TextStyle(color: Colors.grey),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${workout.calories} kcal',
              style: const TextStyle(
                color: Color(0xFF22C55E),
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
