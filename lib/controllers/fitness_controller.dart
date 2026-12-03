import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../models/workout.dart';

/// Minutes and calories for one day, used by the weekly chart.
class DaySummary {
  final DateTime date;
  final int minutes;
  final int calories;

  const DaySummary({
    required this.date,
    required this.minutes,
    required this.calories,
  });
}

/// Totals for one month, used by the monthly records screens.
class MonthSummary {
  final int year;
  final int month;
  final int workoutCount;
  final int totalMinutes;
  final int totalCalories;

  const MonthSummary({
    required this.year,
    required this.month,
    required this.workoutCount,
    required this.totalMinutes,
    required this.totalCalories,
  });

  String get label {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[month - 1]} $year';
  }
}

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

  /// Daily goals shown by the activity rings.
  static const stepsGoal = 10000;
  static const caloriesGoal = 500;
  static const activeGoal = 30;

  final workouts = <Workout>[].obs;
  final stepsToday = 6500.obs;

  @override
  void onInit() {
    super.onInit();
    final saved = _box.read<List>(_workoutsKey);
    if (saved != null) {
      // Saved list may be empty — that means the user deleted every
      // workout, so don't seed the demo data again.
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

  /// Today's workouts, newest first — used by the home stats and list.
  List<Workout> get todayWorkouts {
    final now = DateTime.now();
    return workouts
        .where(
          (w) =>
              w.date.year == now.year &&
              w.date.month == now.month &&
              w.date.day == now.day,
        )
        .toList();
  }

  int get todayCalories =>
      todayWorkouts.fold(0, (sum, w) => sum + w.calories);

  int get todayMinutes =>
      todayWorkouts.fold(0, (sum, w) => sum + w.durationMinutes);

  /// Last 7 days, oldest first, for the weekly chart.
  List<DaySummary> get last7Days {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return List.generate(7, (i) {
      final day = today.subtract(Duration(days: 6 - i));
      final dayWorkouts = workouts.where(
        (w) =>
            w.date.year == day.year &&
            w.date.month == day.month &&
            w.date.day == day.day,
      );
      return DaySummary(
        date: day,
        minutes: dayWorkouts.fold(0, (s, w) => s + w.durationMinutes),
        calories: dayWorkouts.fold(0, (s, w) => s + w.calories),
      );
    });
  }

  int get weekMinutes => last7Days.fold(0, (s, d) => s + d.minutes);

  int get weekCalories => last7Days.fold(0, (s, d) => s + d.calories);

  /// Workouts grouped by day, newest day first.
  Map<DateTime, List<Workout>> get workoutsByDate {
    final map = <DateTime, List<Workout>>{};
    for (final w in workouts) {
      final day = DateTime(w.date.year, w.date.month, w.date.day);
      map.putIfAbsent(day, () => []).add(w);
    }
    return map;
  }

  /// Monthly records, newest month first. Built from the workouts
  /// saved in GetStorage, so any month can be looked back at.
  List<MonthSummary> get monthlySummaries {
    final byMonth = <String, List<Workout>>{};
    for (final w in workouts) {
      byMonth
          .putIfAbsent('${w.date.year}-${w.date.month}', () => [])
          .add(w);
    }
    final summaries = byMonth.entries.map((e) {
      final parts = e.key.split('-');
      final ws = e.value;
      return MonthSummary(
        year: int.parse(parts[0]),
        month: int.parse(parts[1]),
        workoutCount: ws.length,
        totalMinutes: ws.fold(0, (s, w) => s + w.durationMinutes),
        totalCalories: ws.fold(0, (s, w) => s + w.calories),
      );
    }).toList();
    summaries.sort((a, b) {
      if (a.year != b.year) return b.year.compareTo(a.year);
      return b.month.compareTo(a.month);
    });
    return summaries;
  }

  /// This month's totals, for the home "This month" card.
  MonthSummary? get currentMonthSummary {
    final now = DateTime.now();
    final match = monthlySummaries.where(
      (m) => m.year == now.year && m.month == now.month,
    );
    return match.isEmpty ? null : match.first;
  }

  /// All workouts of one month, newest first.
  List<Workout> workoutsForMonth(int year, int month) {
    return workouts
        .where((w) => w.date.year == year && w.date.month == month)
        .toList();
  }

  /// One month's workouts grouped by day, newest day first.
  Map<DateTime, List<Workout>> workoutsByDateForMonth(int year, int month) {
    final map = <DateTime, List<Workout>>{};
    for (final w in workoutsForMonth(year, month)) {
      final day = DateTime(w.date.year, w.date.month, w.date.day);
      map.putIfAbsent(day, () => []).add(w);
    }
    return map;
  }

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

  void deleteWorkout(String id) {
    workouts.removeWhere((w) => w.id == id);
    _saveWorkouts();
  }

  void _saveWorkouts() {
    _box.write(
      _workoutsKey,
      workouts.map((w) => w.toJson()).toList(),
    );
  }
}
