import 'dart:math';

import 'package:jeev_pulse/models/health_data.dart';

class HealthSimulationService {
  static final Random _random = Random();

  static HealthData generateFallback(HealthData previous) {
    final heartRateTarget = _pickTarget(previous.heartRate, 68, 95);
    final spo2Target = _pickTarget(previous.spo2, 94, 99);
    final stepsDelta = _random.nextInt(4);

    return previous.copyWith(
      heartRate: _stepTowards(previous.heartRate, heartRateTarget, 1.2),
      spo2: _stepTowards(previous.spo2, spo2Target, 0.6),
      steps: previous.steps + stepsDelta,
      timestamp: DateTime.now(),
    );
  }

  static double _pickTarget(double current, double min, double max) {
    final target = current + (_random.nextDouble() * 4 - 2);
    return target.clamp(min, max);
  }

  static double _stepTowards(double current, double target, double maxDelta) {
    if ((target - current).abs() <= maxDelta) {
      return target;
    }
    return current + (target > current ? maxDelta : -maxDelta);
  }
}
