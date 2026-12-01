import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../models/workout.dart';

class FitnessController extends GetxController {
  final _box = GetStorage();
  static const _workoutsKey = 'workouts';
  static const _stepsKey = 'steps';

  static const workoutTypes = [
    'Running',
    'Cycling',
    'Gym',
    'Yoga',
    'Walking',
  ];

  static const caloriesPerMinute = {
    'Running': 11,
    'Cycling': 8,
    'Gym': 7,
    'Yoga': 4,
    'Walking': 5,
  };

  final workouts = <Workout>[].obs;
  final stepsToday = 6500.obs;

  @override
  void onInit() {
    super.onInit();
    final saved = _box.read<List>(_workoutsKey);
    if (saved != null && saved.isNotEmpty) {
      workouts.assignAll(
        saved.map(
          (e) => Workout.fromJson(Map<String, dynamic>.from(e as Map)),
        ),
      );
    } else {
      workouts.assignAll([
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
      ]);
      _saveWorkouts();
    }
    stepsToday.value = _box.read<int>(_stepsKey) ?? 6500;
  }

  int get totalCalories =>
      workouts.fold(0, (sum, w) => sum + w.calories);

  int get totalMinutes =>
      workouts.fold(0, (sum, w) => sum + w.durationMinutes);

  void addWorkout(String type, int durationMinutes) {
    final rate = caloriesPerMinute[type] ?? 5;
    workouts.insert(
      0,
      Workout(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        type: type,
        durationMinutes: durationMinutes,
        calories: durationMinutes * rate,
        date: DateTime.now(),
      ),
    );
    _saveWorkouts();
    Get.snackbar('Workout added', '$type • $durationMinutes min');
  }

  void _saveWorkouts() {
    _box.write(
      _workoutsKey,
      workouts.map((w) => w.toJson()).toList(),
    );
  }
}
