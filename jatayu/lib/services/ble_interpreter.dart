import 'package:jeev_pulse/models/health_data.dart';

class BleInterpreter {
  static HealthData interpret(List<int> rawData, HealthData previous) {
    if (rawData.isEmpty) {
      return previous;
    }

    final heartRateRaw = rawData.length > 1 ? rawData[1].toDouble() : previous.heartRate;
    final spo2Raw = rawData.length > 2 ? rawData[2].toDouble() : previous.spo2;
    final rawStepDelta = rawData.length > 3 ? rawData[3] % 4 : 0;

    final heartRate = _smoothValue(previous.heartRate, _normalize(heartRateRaw, 60, 110), 1.5);
    final spo2 = _smoothValue(previous.spo2, _normalize(spo2Raw, 92, 100), 0.75);
    final steps = previous.steps + rawStepDelta;

    return HealthData(
      heartRate: heartRate,
      spo2: spo2,
      steps: steps,
      timestamp: DateTime.now(),
    );
  }

  static double _normalize(double value, double min, double max) {
    return value.clamp(min, max);
  }

  static double _smoothValue(double previous, double next, double maxDelta) {
    if ((next - previous).abs() <= maxDelta) {
      return next;
    }

    return previous + (next > previous ? maxDelta : -maxDelta);
  }
}
