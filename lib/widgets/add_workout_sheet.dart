import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/fitness_controller.dart';

class AddWorkoutSheet extends StatefulWidget {
  const AddWorkoutSheet({super.key});

  @override
  State<AddWorkoutSheet> createState() => _AddWorkoutSheetState();
}

class _AddWorkoutSheetState extends State<AddWorkoutSheet> {
  String _type = 'Running';
  int _duration = 30;

  @override
  Widget build(BuildContext context) {
    final c = Get.find<FitnessController>();
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Color(0xFF111827),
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
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            children: FitnessController.workoutTypes.map((t) {
              final selected = t == _type;
              return ChoiceChip(
                label: Text(t),
                selected: selected,
                onSelected: (_) => setState(() => _type = t),
                selectedColor: const Color(0xFF22C55E),
                backgroundColor: const Color(0xFF0B0F19),
                labelStyle: TextStyle(
                  color: selected ? Colors.white : Colors.grey,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Duration',
                style: TextStyle(color: Colors.white),
              ),
              Row(
                children: [
                  IconButton(
                    onPressed: _duration > 5
                        ? () => setState(() => _duration -= 5)
                        : null,
                    icon: const Icon(Icons.remove, color: Colors.white),
                  ),
                  Text(
                    '$_duration min',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    onPressed: () => setState(() => _duration += 5),
                    icon: const Icon(Icons.add, color: Colors.white),
                  ),
                ],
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
                c.addWorkout(_type, _duration);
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
