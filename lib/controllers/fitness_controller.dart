import 'package:get/get.dart';
import '../models/workout.dart';

class FitnessController extends GetxController {
  final workouts = <Workout>[
    Workout(
      id: '1',
      type: 'Running',
      durationMinutes: 30,
      calories: 320,
      date: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    Workout(
      id: '2',
      type: 'Yoga',
      durationMinutes: 45,
      calories: 180,
      date: DateTime.now().subtract(const Duration(hours: 5)),
    ),
    Workout(
      id: '3',
      type: 'Walking',
      durationMinutes: 20,
      calories: 90,
      date: DateTime.now().subtract(const Duration(hours: 8)),
    ),
  ].obs;

  final stepsToday = 6500.obs;

  int get totalCalories =>
      workouts.fold(0, (sum, w) => sum + w.calories);

  int get totalMinutes =>
      workouts.fold(0, (sum, w) => sum + w.durationMinutes);

  void addQuickWalk() {
    workouts.insert(
      0,
      Workout(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        type: 'Walking',
        durationMinutes: 20,
        calories: 90,
        date: DateTime.now(),
      ),
    );
    Get.snackbar('Walk added', '20 min walk add ho gayi');
  }
}
