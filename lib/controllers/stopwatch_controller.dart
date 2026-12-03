import 'dart:async';

import 'package:get/get.dart';

import 'fitness_controller.dart';

/// Live stopwatch for timing a workout. Ticks every 100 ms so the
/// display feels alive. Logging saves the elapsed time as a workout
/// of the picked type (at least 1 minute) and resets the timer.
class StopwatchController extends GetxController {
  final elapsed = Duration.zero.obs;
  final isRunning = false.obs;
  final selectedType = FitnessController.workoutTypes.first.obs;

  Timer? _timer;

  void start() {
    if (isRunning.value) return;
    isRunning.value = true;
    _timer = Timer.periodic(
      const Duration(milliseconds: 100),
      (_) => elapsed.value += const Duration(milliseconds: 100),
    );
  }

  void pause() {
    isRunning.value = false;
    _timer?.cancel();
    _timer = null;
  }

  void reset() {
    pause();
    elapsed.value = Duration.zero;
  }

  void logWorkout() {
    if (elapsed.value.inSeconds < 1) return;
    final minutes =
        elapsed.value.inMinutes < 1 ? 1 : elapsed.value.inMinutes;
    Get.find<FitnessController>().addWorkout(selectedType.value, minutes);
    reset();
  }

  /// MM:SS.t (or H:MM:SS.t past an hour).
  String get timeText {
    final e = elapsed.value;
    final m = e.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = e.inSeconds.remainder(60).toString().padLeft(2, '0');
    final t = (e.inMilliseconds.remainder(1000) ~/ 100).toString();
    if (e.inHours > 0) return '${e.inHours}:$m:$s.$t';
    return '$m:$s.$t';
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }
}
