class Workout {
  final String id;
  final String type;
  final int durationMinutes;
  final int calories;
  final DateTime date;

  const Workout({
    required this.id,
    required this.type,
    required this.durationMinutes,
    required this.calories,
    required this.date,
  });
}
