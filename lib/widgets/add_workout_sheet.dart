import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/fitness_controller.dart';
import '../theme/app_colors.dart';

/// Bottom sheet to log a workout. The picked type and duration are small
/// Rx values, so no StatefulWidget is needed.
class AddWorkoutSheet extends StatelessWidget {
  AddWorkoutSheet({super.key});

  final _type = 'Running'.obs;
  final _duration = 30.obs;

  @override
  Widget build(BuildContext context) {
    final c = Get.find<FitnessController>();
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Log a workout',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 16),
          Obx(
            () => Wrap(
              spacing: 8,
              children: FitnessController.workoutTypes.map((t) {
                final selected = t == _type.value;
                return ChoiceChip(
                  label: Text(t),
                  selected: selected,
                  onSelected: (_) => _type.value = t,
                  selectedColor: AppColors.primary,
                  backgroundColor: const Color(0xFFF0F1F3),
                  labelStyle: TextStyle(
                    color: selected
                        ? Colors.white
                        : AppColors.textSecondary,
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Duration',
                style: TextStyle(color: AppColors.text),
              ),
              Obx(
                () => Row(
                  children: [
                    IconButton(
                      onPressed: _duration.value > 5
                          ? () => _duration.value -= 5
                          : null,
                      icon: const Icon(
                        Icons.remove,
                        color: AppColors.text,
                      ),
                    ),
                    Text(
                      '${_duration.value} min',
                      style: const TextStyle(
                        color: AppColors.text,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      onPressed: () => _duration.value += 5,
                      icon: const Icon(Icons.add, color: AppColors.text),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                // Close the sheet first, then save — Get.back() would
                // dismiss the snackbar if it was already showing.
                Get.back();
                c.addWorkout(_type.value, _duration.value);
              },
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF22C55E),
                foregroundColor: Colors.white,
              ),
              child: const Text('Save workout'),
            ),
          ),
        ],
      ),
    );
  }
}
